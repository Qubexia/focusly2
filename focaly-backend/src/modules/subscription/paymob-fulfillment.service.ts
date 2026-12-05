import { Injectable, Logger } from '@nestjs/common';

import { CoinsService } from '../coins/coins.service';

import { PaymentEventsRepository } from './payment-events.repository';
import { PaymobCheckoutAttemptsRepository } from './paymob-checkout-attempts.repository';
import { PaymobService } from './paymob.service';
import { PaymobCheckoutAttemptDocument } from './schemas/paymob-checkout-attempt.schema';
import { SubscriptionsService } from './subscriptions.service';

export type PaymobPaymentSource = 'webhook' | 'reconciliation' | 'native_sdk';

export interface FulfilPaymentInput {
  userId: string;
  /** Our `merchant_order_id`, as Paymob echoed it back. */
  specialReference: string | null;
  /** A transaction Paymob reported as successful (caller has verified it). */
  transaction: Record<string, unknown>;
  source: PaymobPaymentSource;
  rawPayload: Record<string, unknown>;
  /** The checkout this payment settles, when the caller already has it. */
  attempt?: PaymobCheckoutAttemptDocument | null;
}

export interface FulfilPaymentResult {
  /** applied: this call granted it · noop: already granted · ignored: grants nothing. */
  outcome: 'applied' | 'noop' | 'ignored';
  reason?: string;
  kind?: 'coins' | 'premium';
  transactionId?: string;
  coins?: number;
  balance?: number;
}

function toIdString(value: unknown): string | null {
  return typeof value === 'string' || typeof value === 'number' ? String(value) : null;
}

/**
 * Turns a confirmed Paymob payment into what was bought. Webhook, the
 * native-SDK confirmation and reconciliation all end up here, and all key on
 * the Paymob transaction id — so a payment seen three ways is granted once.
 *
 * What was bought comes from the checkout we recorded, never from the payload:
 * `extras` are client-influenced and must not decide how many coins to credit.
 */
@Injectable()
export class PaymobFulfillmentService {
  private readonly logger = new Logger(PaymobFulfillmentService.name);

  constructor(
    private readonly paymobService: PaymobService,
    private readonly attemptsRepo: PaymobCheckoutAttemptsRepository,
    private readonly paymentEventsRepo: PaymentEventsRepository,
    private readonly coinsService: CoinsService,
    private readonly subscriptionsService: SubscriptionsService,
  ) {}

  async fulfil(input: FulfilPaymentInput): Promise<FulfilPaymentResult> {
    const transactionId = toIdString(input.transaction.id);
    if (!transactionId) {
      return { outcome: 'ignored', reason: 'transaction_has_no_id' };
    }

    const attempt =
      input.attempt ??
      (input.specialReference
        ? await this.attemptsRepo.findByReference(input.specialReference)
        : null);

    if (attempt && String(attempt.userId) !== input.userId) {
      this.logger.warn(
        `Paymob tx ${transactionId}: checkout ${attempt.specialReference} belongs to another user.`,
      );
      return { outcome: 'ignored', reason: 'reference_user_mismatch', transactionId };
    }

    if (attempt?.packageId && attempt.coins) {
      return this.fulfilCoins(input, attempt, transactionId);
    }
    return this.fulfilLegacyPremium(input, attempt, transactionId);
  }

  private async fulfilCoins(
    input: FulfilPaymentInput,
    attempt: PaymobCheckoutAttemptDocument,
    transactionId: string,
  ): Promise<FulfilPaymentResult> {
    const paidCents = Number(input.transaction.amount_cents);
    const paidCurrency = this.currencyOf(input.transaction);

    if (paidCurrency && paidCurrency !== attempt.currency.toUpperCase()) {
      this.logger.warn(`Paymob tx ${transactionId}: currency ${paidCurrency} ≠ checkout.`);
      return { outcome: 'ignored', reason: 'currency_mismatch', transactionId };
    }
    if (!Number.isFinite(paidCents) || paidCents < attempt.amountCents) {
      this.logger.warn(
        `Paymob tx ${transactionId}: paid ${String(input.transaction.amount_cents)} < ` +
          `${attempt.amountCents} expected for ${attempt.specialReference}.`,
      );
      return { outcome: 'ignored', reason: 'amount_mismatch', transactionId };
    }

    const coins = attempt.coins!;
    const { event, isNew } = await this.paymentEventsRepo.insertIdempotent({
      provider: 'paymob',
      eventId: `paymob-tx-${transactionId}`,
      userId: input.userId,
      payload: { source: input.source, ...input.rawPayload },
      amountCents: paidCents,
      currency: paidCurrency || attempt.currency,
      plan: null,
      packageId: String(attempt.packageId),
      coins,
      providerTxId: transactionId,
    });

    // Credit even when the event already existed: if a previous delivery
    // crashed between the two writes, this is what finishes the job. The
    // ledger key makes it a no-op otherwise.
    const credit = await this.coinsService.credit({
      userId: input.userId,
      amount: coins,
      type: 'purchase',
      idempotencyKey: `purchase:paymob:${transactionId}`,
      refId: transactionId,
      note: `Package ${String(attempt.packageId)}`,
    });

    const eventId = event._id.toString();
    if (isNew || credit.applied) {
      await this.paymentEventsRepo.markProcessed(eventId, 'applied');
    } else {
      await this.paymentEventsRepo.markDuplicate(eventId);
    }

    await this.attemptsRepo.settle(attempt._id.toString(), 'paid', transactionId);

    return {
      outcome: credit.applied ? 'applied' : 'noop',
      kind: 'coins',
      transactionId,
      coins,
      balance: credit.balance,
    };
  }

  /**
   * A checkout started before coins replaced plans (or one we have no record
   * of). Grants premium by the amount actually paid, exactly as before.
   */
  private async fulfilLegacyPremium(
    input: FulfilPaymentInput,
    attempt: PaymobCheckoutAttemptDocument | null,
    transactionId: string,
  ): Promise<FulfilPaymentResult> {
    const expectedCurrency = await this.paymobService.getCurrency();
    const paidCurrency = this.currencyOf(input.transaction);
    if (paidCurrency && paidCurrency !== expectedCurrency) {
      return { outcome: 'ignored', reason: 'currency_mismatch', transactionId };
    }

    const plan = await this.paymobService.resolvePlanFromAmount(input.transaction.amount_cents);
    if (!plan) {
      this.logger.warn(
        `Paymob tx ${transactionId}: amount ${JSON.stringify(input.transaction.amount_cents)} ` +
          'matches no package checkout and no plan price.',
      );
      return { outcome: 'ignored', reason: 'amount_mismatch', transactionId };
    }

    // The period runs from when the payment happened, not from when we saw it.
    const paidAt = this.parsePaidAt(input.transaction) ?? attempt?.createdAt ?? new Date();
    const periodEnd = new Date(paidAt);
    if (plan === 'yearly') {
      periodEnd.setFullYear(periodEnd.getFullYear() + 1);
    } else {
      periodEnd.setMonth(periodEnd.getMonth() + 1);
    }

    const result = await this.subscriptionsService.applyEvent({
      provider: 'paymob',
      eventId: `paymob-tx-${transactionId}`,
      providerSubId: transactionId,
      userId: input.userId,
      status: 'active',
      currentPeriodEnd: periodEnd,
      priceId: input.specialReference,
      eventTimestamp: paidAt,
      rawPayload: { source: input.source, ...input.rawPayload },
      amountCents: Number(input.transaction.amount_cents),
      currency: paidCurrency || expectedCurrency,
      plan,
    });

    if (attempt) {
      await this.attemptsRepo.settle(attempt._id.toString(), 'paid', transactionId);
    }

    return {
      outcome: result.outcome === 'applied' ? 'applied' : 'noop',
      kind: 'premium',
      transactionId,
    };
  }

  private currencyOf(transaction: Record<string, unknown>): string {
    return typeof transaction.currency === 'string' ? transaction.currency.toUpperCase() : '';
  }

  private parsePaidAt(transaction: Record<string, unknown>): Date | null {
    const raw = transaction.created_at;
    if (typeof raw !== 'string') return null;
    const parsed = new Date(raw);
    return Number.isNaN(parsed.getTime()) ? null : parsed;
  }
}
