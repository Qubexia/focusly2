import {
  BadRequestException,
  Injectable,
  Logger,
  OnModuleInit,
  ServiceUnavailableException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { PlatformSettingsService } from '../platform-settings/platform-settings.service';
import { UsersRepository } from '../users/users.repository';

import { PaymobCardPayDto } from './dto/paymob-card-pay.dto';
import { PaymobCheckoutAttemptsRepository } from './paymob-checkout-attempts.repository';
import { PaymobCheckoutSessionStore } from './paymob-checkout.sessions';
import { buildPaymobSpecialReference, parseUserIdFromSpecialReference } from './paymob-hmac.util';
import {
  renderPaymobHostedCheckoutPage,
  renderPaymobHostedCheckoutScript,
} from './paymob-hosted-checkout';

export type PaymobPlan = 'monthly' | 'yearly';

/** Provider ids arrive untyped; keep only ones that stringify meaningfully. */
function toIdString(value: unknown): string | null {
  return typeof value === 'string' || typeof value === 'number' ? String(value) : null;
}

export interface PaymobCheckoutResult {
  checkoutUrl: string;
  clientSecret: string;
  publicKey: string;
  canUseNativeSdk: boolean;
  specialReference: string;
  amountCents: number;
  currency: string;
}

/** Checkout plus the provider-side ids we keep for later reconciliation. */
interface PaymobCheckoutCreation extends PaymobCheckoutResult {
  intentionId: string | null;
  paymobOrderId: string | null;
}

interface PaymobBillingData {
  apartment: string;
  first_name: string;
  last_name: string;
  street: string;
  building: string;
  phone_number: string;
  country: string;
  email: string;
  floor: string;
  state: string;
  city: string;
}

@Injectable()
export class PaymobService implements OnModuleInit {
  private readonly logger = new Logger(PaymobService.name);
  private readonly baseUrl = 'https://accept.paymob.com';
  private readonly checkoutSessions = new PaymobCheckoutSessionStore();

  constructor(
    private readonly config: ConfigService,
    private readonly usersRepo: UsersRepository,
    private readonly platformSettings: PlatformSettingsService,
    private readonly attemptsRepo: PaymobCheckoutAttemptsRepository,
  ) {}

  onModuleInit(): void {
    this.warnIfApiKeyProfileMismatch();
  }

  private get apiKey(): string {
    return (this.config.get<string>('paymob.apiKey') ?? '').trim();
  }

  private get secretKey(): string {
    return (this.config.get<string>('paymob.secretKey') ?? '').trim();
  }

  private get publicKey(): string {
    return (this.config.get<string>('paymob.publicKey') ?? '').trim();
  }

  private get hmacSecret(): string {
    return (this.config.get<string>('paymob.hmacSecret') ?? '').trim();
  }

  private get integrationId(): number {
    return this.config.get<number>('paymob.integrationId') ?? 0;
  }

  private get iframeId(): number {
    return this.config.get<number>('paymob.iframeId') ?? 0;
  }

  get webhookUrl(): string {
    const base = this.config.get<string>('paymob.publicApiBaseUrl') ?? '';
    return `${base}/v1/subscription/paymob/webhook`;
  }

  get redirectUrl(): string {
    const base = this.config.get<string>('paymob.publicApiBaseUrl') ?? '';
    return `${base}/v1/subscription/paymob/redirect`;
  }

  /** Secret used to verify Paymob callbacks. Empty means callbacks must be rejected. */
  get callbackHmacSecret(): string {
    return this.hmacSecret;
  }

  /**
   * Configured price for a plan, in the smallest currency unit. Reads the
   * admin-managed price first and falls back to the env var, so pricing can be
   * changed from the dashboard without a redeploy.
   */
  async planAmountCents(plan: PaymobPlan): Promise<number> {
    const pricing = await this.platformSettings.resolvePricing();
    return plan === 'yearly' ? pricing.yearlyCents : pricing.monthlyCents;
  }

  async getCurrency(): Promise<string> {
    const pricing = await this.platformSettings.resolvePricing();
    return pricing.currency;
  }

  /**
   * Confirms with Paymob that `amountCents`/`currency` match what the plan
   * actually costs. Guards against a caller claiming a yearly plan after
   * paying the monthly price (or paying a token amount).
   */
  async assertAmountMatchesPlan(
    plan: PaymobPlan,
    amountCents: unknown,
    currency: unknown,
  ): Promise<void> {
    const pricing = await this.platformSettings.resolvePricing();
    const expected = plan === 'yearly' ? pricing.yearlyCents : pricing.monthlyCents;
    if (!expected) {
      throw new ServiceUnavailableException({
        message: 'Paymob plan pricing is not configured.',
      });
    }

    const paid = Number(amountCents);
    if (!Number.isFinite(paid) || paid < expected) {
      throw new BadRequestException({ message: 'Payment amount does not match the plan price.' });
    }

    const paidCurrency = typeof currency === 'string' ? currency.toUpperCase() : '';
    if (paidCurrency && paidCurrency !== pricing.currency) {
      throw new BadRequestException({ message: 'Payment currency does not match the plan.' });
    }
  }

  /**
   * Resolves the plan a transaction actually paid for, from its verified
   * amount. Returns null when the amount matches no configured plan.
   */
  async resolvePlanFromAmount(amountCents: unknown): Promise<PaymobPlan | null> {
    const paid = Number(amountCents);
    if (!Number.isFinite(paid)) return null;

    const { monthlyCents: monthly, yearlyCents: yearly } =
      await this.platformSettings.resolvePricing();

    if (yearly && paid >= yearly) return 'yearly';
    if (monthly && paid >= monthly) return 'monthly';
    return null;
  }

  /**
   * Fetches a transaction straight from Paymob. This is the authority on
   * whether a payment happened — never trust a client-supplied transaction id
   * or status without running it through here.
   */
  async fetchTransaction(transactionId: string): Promise<Record<string, unknown>> {
    this.assertConfigured();

    // This endpoint takes a session token from /api/auth/tokens as a Bearer —
    // the secret key is refused here ("Authentication credentials were not
    // provided"), which silently broke every native-SDK confirmation.
    const authToken = await this.fetchLegacyAuthToken();

    const response = await fetch(
      `${this.baseUrl}/api/acceptance/transactions/${encodeURIComponent(transactionId)}`,
      {
        method: 'GET',
        headers: {
          Authorization: `Bearer ${authToken}`,
          Accept: 'application/json',
        },
      },
    );

    if (!response.ok) {
      this.logger.warn(
        `Paymob transaction inquiry failed for ${transactionId} (${response.status}).`,
      );
      throw new BadRequestException({ message: 'Could not verify this payment with Paymob.' });
    }

    return (await response.json()) as Record<string, unknown>;
  }

  /**
   * Asks Paymob what happened to one of our orders, addressed by the
   * `merchant_order_id` we minted at checkout. This is how a payment is found
   * again when the webhook never arrived — returns the settling transaction, or
   * null when Paymob knows of no successful payment for that reference.
   */
  async inquireOrderByReference(specialReference: string): Promise<Record<string, unknown> | null> {
    const authToken = await this.fetchLegacyAuthToken();

    const response = await fetch(`${this.baseUrl}/api/ecommerce/orders/transaction_inquiry`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
      body: JSON.stringify({ auth_token: authToken, merchant_order_id: specialReference }),
    });

    const data = (await response.json().catch(() => null)) as Record<string, unknown> | null;

    if (!response.ok || !data) {
      // "Order Not Found" is the normal answer for a checkout nobody paid.
      const detail = typeof data?.detail === 'string' ? data.detail : `HTTP ${response.status}`;
      this.logger.debug(`Paymob inquiry for ${specialReference}: ${detail}`);
      return null;
    }

    return this.pickSettlingTransaction(data);
  }

  /**
   * Paymob answers an inquiry with either the transaction itself or the order
   * carrying its transactions. Either way we want the successful one.
   */
  private pickSettlingTransaction(data: Record<string, unknown>): Record<string, unknown> | null {
    const isSuccessful = (tx: Record<string, unknown>): boolean =>
      (tx.success === true || tx.success === 'true') &&
      tx.pending !== true &&
      tx.pending !== 'true' &&
      tx.is_refunded !== true &&
      tx.is_refunded !== 'true' &&
      tx.is_voided !== true &&
      tx.is_voided !== 'true';

    if (Array.isArray(data.transactions)) {
      const candidates = data.transactions.filter(
        (tx): tx is Record<string, unknown> => !!tx && typeof tx === 'object',
      );
      return candidates.find(isSuccessful) ?? null;
    }

    if (data.id != null && 'success' in data) {
      return isSuccessful(data) ? data : null;
    }

    return null;
  }

  /**
   * The legacy API key is a base64-wrapped JWT naming the merchant profile it
   * serves. If that profile is not the one taking the payments, every order and
   * transaction lookup answers "not found" — a silent failure worth shouting
   * about at boot rather than discovering during a reconciliation.
   */
  private warnIfApiKeyProfileMismatch(): void {
    const merchantId = (process.env.PAYMOB_MERCHANT_ID ?? '').trim();
    if (!this.apiKey || !merchantId) return;

    let profilePk: string | null = null;
    try {
      const jwt = Buffer.from(this.apiKey, 'base64').toString('utf8');
      const payload = jwt.split('.')[1] ?? '';
      const claims = JSON.parse(Buffer.from(payload, 'base64').toString('utf8')) as {
        profile_pk?: number;
      };
      profilePk = claims.profile_pk == null ? null : String(claims.profile_pk);
    } catch {
      this.logger.warn('PAYMOB_API_KEY is not in the expected format; cannot check its profile.');
      return;
    }

    if (profilePk && profilePk !== merchantId) {
      this.logger.error(
        `PAYMOB_API_KEY belongs to profile ${profilePk} but payments run on ${merchantId}. ` +
          'Order/transaction lookups will return "Order Not Found", so payments that miss the ' +
          'webhook cannot be recovered. Copy the API key for the correct account from the Paymob dashboard.',
      );
    }
  }

  /**
   * Verifies a native-SDK payment before any premium is granted: the
   * transaction must exist at Paymob, have succeeded, belong to this user,
   * and have paid at least the configured price for the requested plan.
   */
  async verifySdkTransaction(
    userId: string,
    plan: PaymobPlan,
    transactionId: string,
  ): Promise<{
    transactionId: string;
    amountCents: number;
    currency: string;
    plan: PaymobPlan;
  }> {
    const tx = await this.fetchTransaction(transactionId.trim());

    const success = tx.success === true || tx.success === 'true';
    const pending = tx.pending === true || tx.pending === 'true';
    const errored = tx.error_occured === true || tx.error_occured === 'true';
    const refunded = tx.is_refunded === true || tx.is_refunded === 'true';
    const voided = tx.is_voided === true || tx.is_voided === 'true';

    if (!success || pending || errored || refunded || voided) {
      throw new BadRequestException({
        message: 'This Paymob transaction is not a completed payment.',
      });
    }

    const order = tx.order as Record<string, unknown> | undefined;
    const extras = (tx.extras ?? order?.extras) as Record<string, unknown> | undefined;
    const reference =
      (order?.merchant_order_id as string | undefined) ??
      (tx.special_reference as string | undefined);

    const referencedUserId =
      parseUserIdFromSpecialReference(reference) ??
      (typeof extras?.userId === 'string' ? extras.userId : null);

    if (referencedUserId !== userId) {
      this.logger.warn(
        `Paymob SDK confirm rejected: transaction ${transactionId} does not belong to user ${userId}.`,
      );
      throw new BadRequestException({ message: 'This payment does not belong to your account.' });
    }

    await this.assertAmountMatchesPlan(plan, tx.amount_cents, tx.currency);

    const rawId = tx.id;
    const resolvedId =
      typeof rawId === 'string' || typeof rawId === 'number' ? String(rawId) : transactionId.trim();

    return {
      transactionId: resolvedId,
      amountCents: Number(tx.amount_cents),
      currency:
        typeof tx.currency === 'string' ? tx.currency.toUpperCase() : await this.getCurrency(),
      plan: (await this.resolvePlanFromAmount(tx.amount_cents)) ?? plan,
    };
  }

  private callbacksReachable(): boolean {
    const base = this.config.get<string>('paymob.publicApiBaseUrl') ?? '';
    return (
      !!base &&
      !base.includes('YOUR_PUBLIC_HOST') &&
      !base.includes('localhost') &&
      !base.includes('127.0.0.1')
    );
  }

  async createPremiumCheckout(
    userId: string,
    plan: PaymobPlan,
    checkoutBaseUrl?: string,
    requestOrigin?: string,
  ): Promise<PaymobCheckoutResult> {
    this.assertConfigured();
    this.warnIfCallbacksUnreachable();

    const user = await this.usersRepo.findActiveById(userId);
    if (!user) {
      throw new BadRequestException({ message: 'User not found.' });
    }

    const pricing = await this.platformSettings.resolvePricing();
    const amountCents = plan === 'yearly' ? pricing.yearlyCents : pricing.monthlyCents;
    const currency = pricing.currency;
    const specialReference = buildPaymobSpecialReference(userId);
    const billingData = this.buildBillingData(user.name, user.email);

    const intention = await this.tryCreateIntention({
      amountCents,
      currency,
      plan,
      userId,
      specialReference,
      billingData,
    });
    if (intention) {
      return this.recordAttempt(userId, plan, intention);
    }

    this.logger.warn(
      `Paymob intention API unavailable for integration ${this.integrationId}; ` +
        'using legacy payment key flow (typical for VPC/wallet integrations).',
    );

    const legacy = await this.createLegacyCheckout({
      amountCents,
      currency,
      plan,
      userId,
      specialReference,
      billingData,
    });

    const wrapped = this.wrapLegacyCheckoutForHostedPage(legacy, {
      userId,
      plan,
      checkoutBaseUrl: this.resolveCheckoutBaseUrl(checkoutBaseUrl, requestOrigin),
    });

    return this.recordAttempt(userId, plan, wrapped);
  }

  /**
   * Persists the checkout before the user is sent to pay, then strips the
   * provider ids from what the client sees. A payment can now be recovered from
   * our own records even if the webhook never lands.
   */
  private async recordAttempt(
    userId: string,
    plan: PaymobPlan,
    creation: PaymobCheckoutCreation,
  ): Promise<PaymobCheckoutResult> {
    const { intentionId, paymobOrderId, ...result } = creation;

    try {
      await this.attemptsRepo.record({
        userId,
        specialReference: creation.specialReference,
        plan,
        amountCents: creation.amountCents,
        currency: creation.currency,
        intentionId,
        paymobOrderId,
      });
    } catch (error) {
      // A bookkeeping failure must not stop a user from paying; it only costs
      // us the ability to auto-recover this one checkout.
      this.logger.error(
        `Could not record Paymob checkout attempt ${creation.specialReference}: ${String(error)}`,
      );
    }

    return result;
  }

  renderHostedCheckoutPage(sessionId: string): string {
    const session = this.checkoutSessions.get(sessionId);
    if (!session) {
      throw new BadRequestException({ message: 'Checkout session expired or not found.' });
    }

    const amountLabel = (session.amountCents / 100).toFixed(2);
    const planLabel =
      session.plan === 'yearly' ? 'Zakerly Premium — Yearly' : 'Zakerly Premium — Monthly';
    const checkoutBase = session.checkoutBaseUrl.replace(/\/$/, '');

    return renderPaymobHostedCheckoutPage({
      sessionId,
      amountLabel,
      currency: session.currency,
      planLabel,
      payUrl: `${checkoutBase}/v1/subscription/paymob/open/${sessionId}/pay`,
      scriptUrl: `${checkoutBase}/v1/subscription/paymob/open/${sessionId}/checkout.js`,
      appSuccessUrl:
        this.config.get<string>('paymob.appRedirectSuccess') ?? 'zakerly://payment/success',
      appFailureUrl:
        this.config.get<string>('paymob.appRedirectFailure') ?? 'zakerly://payment/failure',
    });
  }

  renderHostedCheckoutScript(sessionId: string): string {
    const session = this.checkoutSessions.get(sessionId);
    if (!session) {
      throw new BadRequestException({ message: 'Checkout session expired or not found.' });
    }

    const checkoutBase = session.checkoutBaseUrl.replace(/\/$/, '');
    return renderPaymobHostedCheckoutScript({
      payUrl: `${checkoutBase}/v1/subscription/paymob/open/${sessionId}/pay`,
      appSuccessUrl:
        this.config.get<string>('paymob.appRedirectSuccess') ?? 'zakerly://payment/success',
      appFailureUrl:
        this.config.get<string>('paymob.appRedirectFailure') ?? 'zakerly://payment/failure',
    });
  }

  async processHostedCardPayment(
    sessionId: string,
    card: PaymobCardPayDto,
  ): Promise<{
    success: boolean;
    message: string;
    redirectUrl?: string;
    terminalFailure?: boolean;
  }> {
    const session = this.checkoutSessions.get(sessionId);
    if (!session) {
      throw new BadRequestException({ message: 'Checkout session expired or not found.' });
    }

    const response = await fetch(`${this.baseUrl}/api/acceptance/payments/pay`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
      body: JSON.stringify({
        source: {
          identifier: card.number,
          sourceholder_name: card.name,
          subtype: 'CARD',
          expiry_month: card.expiryMonth,
          expiry_year: card.expiryYear,
          cvn: card.cvv,
        },
        payment_token: session.paymentToken,
        api_source: 'IFRAME',
      }),
    });

    const data = (await response.json()) as Record<string, unknown>;
    const redirectUrl =
      typeof data.redirection_url === 'string'
        ? data.redirection_url
        : typeof data.redirect === 'string'
          ? data.redirect
          : undefined;

    if (response.ok && redirectUrl) {
      try {
        const redirectSuccess = new URL(redirectUrl).searchParams.get('success') === 'true';
        if (redirectSuccess) {
          return { success: false, message: 'Redirecting to complete payment…', redirectUrl };
        }
      } catch {
        return { success: false, message: 'Redirecting to complete payment…', redirectUrl };
      }

      return {
        success: false,
        message:
          `Paymob declined this card. Integration ${this.integrationId} is VPC/wallet — Visa test cards need ` +
          'an Online Card (MIGS) integration in Paymob Dashboard. Create one and set PAYMOB_INTEGRATION_ID.',
        terminalFailure: true,
      };
    }

    const success = data.success === true || data.success === 'true';
    if (response.ok && success) {
      this.checkoutSessions.delete(sessionId);
      return {
        success: true,
        message: 'Payment successful. Return to the Zakerly app and tap Refresh.',
      };
    }

    const message =
      typeof data['data.message'] === 'string'
        ? data['data.message']
        : typeof data.message === 'string'
          ? data.message
          : 'Payment was declined. Check your card details or try another card.';

    return { success: false, message, terminalFailure: true };
  }

  private wrapLegacyCheckoutForHostedPage(
    legacy: PaymobCheckoutCreation,
    input: { userId: string; plan: PaymobPlan; checkoutBaseUrl: string },
  ): PaymobCheckoutCreation {
    if (this.isIntentionClientSecret(legacy.clientSecret)) {
      return legacy;
    }

    if (this.iframeId) {
      return legacy;
    }

    const base = input.checkoutBaseUrl;
    const session = this.checkoutSessions.create({
      userId: input.userId,
      plan: input.plan,
      paymentToken: legacy.clientSecret,
      amountCents: legacy.amountCents,
      currency: legacy.currency,
      specialReference: legacy.specialReference,
      checkoutBaseUrl: base,
    });
    return {
      ...legacy,
      checkoutUrl: `${base}/v1/subscription/paymob/open/${session.id}`,
    };
  }

  private isUsableCheckoutBaseUrl(url: string): boolean {
    if (!url || !/^https?:\/\//i.test(url)) {
      return false;
    }

    const lower = url.toLowerCase();
    if (lower.includes('your_public_host') || lower.includes('example.com')) {
      return false;
    }

    return true;
  }

  private resolveCheckoutBaseUrl(explicit?: string, requestOrigin?: string): string {
    const candidates = [
      explicit,
      requestOrigin,
      this.config.get<string>('paymob.checkoutBaseUrl'),
      this.config.get<string>('paymob.publicApiBaseUrl'),
    ];

    for (const raw of candidates) {
      const candidate = (raw ?? '').trim().replace(/\/$/, '');
      if (this.isUsableCheckoutBaseUrl(candidate) && !this.isLoopbackUrl(candidate)) {
        return candidate;
      }
    }

    for (const raw of candidates) {
      const candidate = (raw ?? '').trim().replace(/\/$/, '');
      if (this.isUsableCheckoutBaseUrl(candidate)) {
        return candidate;
      }
    }

    return `http://127.0.0.1:${process.env.PORT ?? '5000'}`;
  }

  private isLoopbackUrl(url: string): boolean {
    try {
      const { hostname } = new URL(url);
      return hostname === 'localhost' || hostname === '127.0.0.1' || hostname === '::1';
    } catch {
      return true;
    }
  }

  buildCheckoutUrl(clientSecret: string): string {
    if (this.isIntentionClientSecret(clientSecret)) {
      return this.buildUnifiedCheckoutUrl(clientSecret);
    }

    return this.buildLegacyCheckoutUrl(clientSecret);
  }

  private isIntentionClientSecret(value: string): boolean {
    return /^egy_csk_/i.test(value) || /^csk_/i.test(value);
  }

  private buildUnifiedCheckoutUrl(clientSecret: string): string {
    const publicKey = encodeURIComponent(this.publicKey);
    const secret = encodeURIComponent(clientSecret);
    return `${this.baseUrl}/unifiedcheckout/?publicKey=${publicKey}&clientSecret=${secret}`;
  }

  private buildLegacyCheckoutUrl(paymentToken: string): string {
    const token = encodeURIComponent(paymentToken);

    if (this.iframeId) {
      return `${this.baseUrl}/api/acceptance/iframes/${this.iframeId}?payment_token=${token}`;
    }

    // VPC / legacy integrations without an iFrame entry (common in test accounts).
    return `${this.baseUrl}/standalone/?payment_token=${token}`;
  }

  private buildBillingData(name: string, email: string): PaymobBillingData {
    const parts = (name || 'Zakerly User').trim().split(/\s+/);
    const firstName = parts[0] ?? 'Zakerly';
    const lastName = parts.slice(1).join(' ') || 'User';

    return {
      apartment: 'NA',
      first_name: firstName,
      last_name: lastName,
      street: 'NA',
      building: 'NA',
      phone_number: '+201000000000',
      country: 'EG',
      email,
      floor: 'NA',
      state: 'NA',
      city: 'Cairo',
    };
  }

  private async tryCreateIntention(input: {
    amountCents: number;
    currency: string;
    plan: PaymobPlan;
    userId: string;
    specialReference: string;
    billingData: PaymobBillingData;
  }): Promise<PaymobCheckoutCreation | null> {
    const body: Record<string, unknown> = {
      amount: input.amountCents,
      currency: input.currency,
      payment_methods: [this.integrationId],
      items: [
        {
          name: input.plan === 'yearly' ? 'Zakerly Premium Yearly' : 'Zakerly Premium Monthly',
          amount: input.amountCents,
          description: 'Zakerly study app premium subscription',
          quantity: 1,
        },
      ],
      billing_data: input.billingData,
      special_reference: input.specialReference,
      extras: { plan: input.plan, userId: input.userId },
    };

    if (this.callbacksReachable()) {
      body.notification_url = this.webhookUrl;
      body.redirection_url = this.redirectUrl;
    }

    const response = await fetch(`${this.baseUrl}/v1/intention/`, {
      method: 'POST',
      headers: {
        Authorization: `Token ${this.secretKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(body),
    });

    const data = (await response.json()) as Record<string, unknown>;
    if (!response.ok) {
      const detail = this.intentionErrorDetail(data);
      // Missing / wrong integration for Unified Checkout → use legacy payment key.
      if (
        response.status === 404 ||
        /integration/i.test(detail) ||
        /does not exist/i.test(detail)
      ) {
        this.logger.warn(
          `Paymob intention unavailable (${response.status}): ${detail || JSON.stringify(data)}; ` +
            'falling back to legacy payment key.',
        );
        return null;
      }

      this.logger.error(`Paymob intention failed (${response.status}): ${JSON.stringify(data)}`);
      throw this.mapIntentionError(response.status, data);
    }

    const rawSecret = data.client_secret;
    const clientSecret =
      typeof rawSecret === 'string' || typeof rawSecret === 'number' ? String(rawSecret) : '';
    if (!clientSecret) {
      throw new ServiceUnavailableException({
        message: 'Paymob did not return a client secret.',
      });
    }

    return {
      checkoutUrl: this.buildCheckoutUrl(clientSecret),
      clientSecret,
      publicKey: this.publicKey,
      canUseNativeSdk: this.isIntentionClientSecret(clientSecret),
      specialReference: input.specialReference,
      amountCents: input.amountCents,
      currency: input.currency,
      intentionId: toIdString(data.id),
      paymobOrderId: null,
    };
  }

  private async createLegacyCheckout(input: {
    amountCents: number;
    currency: string;
    plan: PaymobPlan;
    userId: string;
    specialReference: string;
    billingData: PaymobBillingData;
  }): Promise<PaymobCheckoutCreation> {
    const authToken = await this.fetchLegacyAuthToken();

    const orderResponse = await fetch(`${this.baseUrl}/api/ecommerce/orders`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        auth_token: authToken,
        delivery_needed: false,
        amount_cents: input.amountCents,
        currency: input.currency,
        merchant_order_id: input.specialReference,
        items: [
          {
            name: input.plan === 'yearly' ? 'Zakerly Premium Yearly' : 'Zakerly Premium Monthly',
            amount_cents: input.amountCents,
            description: 'Zakerly study app premium subscription',
            quantity: 1,
          },
        ],
      }),
    });

    const orderData = (await orderResponse.json()) as Record<string, unknown>;
    if (!orderResponse.ok || orderData.id == null) {
      this.logger.error(`Paymob legacy order failed: ${JSON.stringify(orderData)}`);
      throw new BadRequestException({
        message: 'Could not create Paymob order.',
        details: orderData,
      });
    }

    const paymentKeyResponse = await fetch(`${this.baseUrl}/api/acceptance/payment_keys`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        auth_token: authToken,
        amount_cents: input.amountCents,
        expiration: 3600,
        order_id: orderData.id,
        billing_data: input.billingData,
        currency: input.currency,
        integration_id: this.integrationId,
        extras: { plan: input.plan, userId: input.userId },
      }),
    });

    const paymentKeyData = (await paymentKeyResponse.json()) as Record<string, unknown>;
    const paymentToken =
      typeof paymentKeyData.token === 'string' ? paymentKeyData.token.trim() : '';

    if (!paymentKeyResponse.ok || !paymentToken) {
      this.logger.error(`Paymob legacy payment key failed: ${JSON.stringify(paymentKeyData)}`);
      throw new BadRequestException({
        message: 'Could not start Paymob checkout.',
        details: paymentKeyData,
      });
    }

    return {
      checkoutUrl: this.buildCheckoutUrl(paymentToken),
      clientSecret: paymentToken,
      publicKey: this.publicKey,
      canUseNativeSdk: false,
      specialReference: input.specialReference,
      amountCents: input.amountCents,
      currency: input.currency,
      intentionId: null,
      paymobOrderId: toIdString(orderData.id),
    };
  }

  private async fetchLegacyAuthToken(): Promise<string> {
    const response = await fetch(`${this.baseUrl}/api/auth/tokens`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ api_key: this.apiKey }),
    });

    const data = (await response.json()) as Record<string, unknown>;
    const token = typeof data.token === 'string' ? data.token.trim() : '';

    if (!response.ok || !token) {
      this.logger.error(`Paymob auth token failed: ${JSON.stringify(data)}`);
      throw new BadRequestException({
        message:
          'Paymob rejected the API key. Copy PAYMOB_API_KEY from Accept Dashboard → Settings (Test mode).',
        details: data,
      });
    }

    return token;
  }

  private assertConfigured(): void {
    if (
      !this.apiKey ||
      !this.secretKey ||
      !this.publicKey ||
      !this.integrationId ||
      !this.hmacSecret
    ) {
      throw new ServiceUnavailableException({
        message:
          'Paymob is not configured. Set PAYMOB_API_KEY, PAYMOB_SECRET_KEY, PAYMOB_PUBLIC_KEY, PAYMOB_INTEGRATION_ID, and PAYMOB_HMAC_SECRET.',
      });
    }
  }

  private warnIfCallbacksUnreachable(): void {
    if (this.callbacksReachable()) {
      return;
    }

    const base = this.config.get<string>('paymob.publicApiBaseUrl') ?? '';
    this.logger.warn(
      `PUBLIC_API_BASE_URL is "${base || '(empty)'}" — Paymob cannot reach the ` +
        'webhook/redirect callbacks, so premium will NOT be granted after payment. ' +
        'Run scripts/paymob-tunnel.ps1 (dev) or set a public HTTPS host, then ' +
        'update Integration Callbacks in Paymob dashboard (not the default post_pay URLs).',
    );
  }

  private intentionErrorDetail(data: Record<string, unknown>): string {
    if (typeof data.detail === 'string') {
      return data.detail;
    }
    if (Array.isArray(data.detail)) {
      return data.detail.map((item) => String(item)).join('; ');
    }
    if (typeof data.message === 'string') {
      return data.message;
    }
    return '';
  }

  private mapIntentionError(status: number, data: Record<string, unknown>): BadRequestException {
    const detail = this.intentionErrorDetail(data) || undefined;

    if (
      status === 401 ||
      detail === 'Authentication credentials were not provided.' ||
      detail === 'Invalid token.'
    ) {
      return new BadRequestException({
        message:
          'Paymob rejected the secret key. In the Accept Dashboard (Test mode), copy a fresh Secret Key into PAYMOB_SECRET_KEY and ensure it matches your Integration ID mode.',
        details: data,
      });
    }

    return new BadRequestException({
      message: 'Could not start Paymob checkout.',
      details: data,
    });
  }
}
