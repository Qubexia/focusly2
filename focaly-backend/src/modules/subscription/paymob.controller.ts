import {
  BadRequestException,
  Body,
  Controller,
  Get,
  Header,
  HttpCode,
  HttpStatus,
  Logger,
  NotFoundException,
  Param,
  Post,
  Query,
  Req,
  Res,
  UnauthorizedException,
  UseGuards,
} from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { Request, Response } from 'express';

import { CurrentUser, CurrentUserPayload } from '../../common/decorators/current-user.decorator';
import { Public } from '../../common/decorators/public.decorator';
import { Roles } from '../../common/decorators/roles.decorator';
import { ERROR_CODES } from '../../common/dto/api-response';
import { EmailVerifiedGuard } from '../../common/guards/email-verified.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { CoinPackagesRepository } from '../coins/coin-packages.repository';

import { PaymobCardPayDto } from './dto/paymob-card-pay.dto';
import { PaymobCheckoutDto } from './dto/paymob-checkout.dto';
import { PaymobConfirmSdkDto } from './dto/paymob-confirm-sdk.dto';
import { PaymobFulfillmentService } from './paymob-fulfillment.service';
import {
  parseUserIdFromSpecialReference,
  verifyResponseCallbackHmac,
  verifyTransactionProcessedHmac,
} from './paymob-hmac.util';
import { PaymobReconciliationService } from './paymob-reconciliation.service';
import { PaymobService } from './paymob.service';

@ApiTags('Subscription — Paymob')
@Controller({ path: 'subscription/paymob', version: '1' })
export class PaymobController {
  private readonly logger = new Logger(PaymobController.name);

  constructor(
    private readonly paymobService: PaymobService,
    private readonly fulfillment: PaymobFulfillmentService,
    private readonly reconciliationService: PaymobReconciliationService,
    private readonly coinPackages: CoinPackagesRepository,
  ) {}

  /** URLs to paste in Paymob dashboard (admin-only: leaks integration metadata). */
  @Roles('admin')
  @UseGuards(RolesGuard)
  @Get('config-urls')
  getConfigUrls() {
    return {
      transactionProcessedCallback: this.paymobService.webhookUrl,
      transactionResponseCallback: this.paymobService.redirectUrl,
      checkoutRequirements: {
        unifiedCheckout:
          'Needs an Online Card (MIGS) integration ID — works with Intention API + Unified Checkout.',
        legacyIframe:
          'VPC/wallet integrations need PAYMOB_IFRAME_ID from Developers → iFrames in Accept Dashboard.',
        currentIntegrationId: Number(process.env.PAYMOB_INTEGRATION_ID ?? 0),
        iframeIdConfigured: Number(process.env.PAYMOB_IFRAME_ID ?? 0) > 0,
      },
      note:
        'Use a public HTTPS URL in production (e.g. ngrok for local dev). ' +
        'Processed callback = server webhook (POST). Response callback = user redirect (GET). ' +
        'Replace the default post_pay URLs on your Paymob integration with the two URLs above.',
    };
  }

  @UseGuards(EmailVerifiedGuard)
  @Post('checkout')
  async createCheckout(
    @CurrentUser() user: CurrentUserPayload,
    @Body() dto: PaymobCheckoutDto,
    @Req() req: Request,
  ) {
    const proto =
      (typeof req.headers['x-forwarded-proto'] === 'string'
        ? req.headers['x-forwarded-proto']
        : undefined) ??
      req.protocol ??
      'http';
    const requestOrigin = req.headers.host ? `${proto}://${req.headers.host}` : undefined;

    if (!dto.packageId) {
      // Only apps from before coins send a plan instead of a package.
      throw new BadRequestException({
        code: ERROR_CODES.APP_UPDATE_REQUIRED,
        message: 'Please update Zakerly to buy coins.',
      });
    }

    const pkg = await this.coinPackages.findActiveById(dto.packageId);
    if (!pkg) {
      throw new NotFoundException({ message: 'This coin package is no longer available.' });
    }

    return this.paymobService.createCoinCheckout(
      user.id,
      { packageId: pkg._id.toString(), coins: pkg.coins, amountCents: pkg.priceCents },
      dto.checkoutBaseUrl,
      requestOrigin,
    );
  }

  /** Credits the purchase right after a successful native Paymob SDK payment. */
  @UseGuards(EmailVerifiedGuard)
  @Post('confirm-sdk')
  @HttpCode(HttpStatus.OK)
  async confirmSdkPayment(
    @CurrentUser() user: CurrentUserPayload,
    @Body() dto: PaymobConfirmSdkDto,
  ) {
    // Never grant anything on the client's word alone — Paymob is asked
    // whether this transaction really succeeded, and for this user.
    const verified = await this.paymobService.verifySdkTransaction(user.id, dto.transactionId);

    const result = await this.fulfillment.fulfil({
      userId: user.id,
      specialReference: verified.specialReference,
      transaction: verified.transaction,
      source: 'native_sdk',
      rawPayload: { transactionId: dto.transactionId },
    });

    if (result.outcome === 'ignored') {
      throw new BadRequestException({
        message: 'This payment does not match the checkout it was made for.',
        details: { reason: result.reason },
      });
    }
    return result;
  }

  /**
   * Recovers a payment the webhook never delivered. Safe to call whenever the
   * app suspects it is owed premium — it only ever grants what Paymob confirms.
   */
  @UseGuards(EmailVerifiedGuard)
  @Post('reconcile')
  @HttpCode(HttpStatus.OK)
  async reconcile(@CurrentUser() user: CurrentUserPayload) {
    return this.reconciliationService.reconcileUser(user.id);
  }

  /** Hosted card checkout page (replaces broken Paymob /standalone/ SPA on mobile). */
  @Public()
  @Get('open/:sessionId/checkout.js')
  @Header('Content-Type', 'application/javascript; charset=utf-8')
  hostedCheckoutScript(@Param('sessionId') sessionId: string): string {
    return this.paymobService.renderHostedCheckoutScript(sessionId);
  }

  @Public()
  @Get('open/:sessionId')
  @Header('Content-Type', 'text/html; charset=utf-8')
  openHostedCheckout(@Param('sessionId') sessionId: string): string {
    return this.paymobService.renderHostedCheckoutPage(sessionId);
  }

  @Public()
  @Post('open/:sessionId/pay')
  async payHostedCheckout(@Param('sessionId') sessionId: string, @Body() dto: PaymobCardPayDto) {
    return this.paymobService.processHostedCardPayment(sessionId, dto);
  }

  /**
   * Transaction Processed Callback (webhook) — configure in Paymob integration settings.
   */
  @Public()
  @Post('webhook')
  @HttpCode(HttpStatus.OK)
  async handleWebhook(@Req() req: Request, @Query('hmac') queryHmac?: string) {
    const body = (req.body ?? {}) as Record<string, unknown>;
    const transaction = (body.obj ?? body) as Record<string, unknown>;
    const receivedHmac =
      queryHmac ?? (body.hmac as string | undefined) ?? (req.headers['hmac'] as string | undefined);

    // Fail closed: an unsigned or badly-signed callback is never processed.
    // Skipping verification when the signature is absent would let anyone mint
    // coins for any account by POSTing a forged transaction.
    const hmacSecret = this.paymobService.callbackHmacSecret;
    if (!hmacSecret) {
      this.logger.error('Rejected Paymob webhook: PAYMOB_HMAC_SECRET is not configured.');
      throw new UnauthorizedException({ message: 'Webhook verification is not configured.' });
    }
    if (!receivedHmac || !verifyTransactionProcessedHmac(transaction, receivedHmac, hmacSecret)) {
      this.logger.warn('Rejected Paymob webhook: missing or invalid HMAC signature.');
      throw new UnauthorizedException({ message: 'Invalid webhook signature.' });
    }

    const success = transaction.success === true || transaction.success === 'true';
    const pending = transaction.pending === true || transaction.pending === 'true';
    const refunded = transaction.is_refunded === true || transaction.is_refunded === 'true';
    const voided = transaction.is_voided === true || transaction.is_voided === 'true';
    if (!success || pending || refunded || voided) {
      return { received: true, outcome: 'ignored', reason: 'not_successful' };
    }

    const order = transaction.order as Record<string, unknown> | undefined;
    const specialReference =
      (order?.merchant_order_id as string | undefined) ??
      (transaction.special_reference as string | undefined) ??
      (body.special_reference as string | undefined);

    const extras =
      (transaction.extras as Record<string, unknown> | undefined) ??
      (body.extras as Record<string, unknown> | undefined);
    const userId =
      parseUserIdFromSpecialReference(specialReference) ??
      (typeof extras?.userId === 'string' ? extras.userId : null);
    if (!userId) {
      return { received: true, outcome: 'ignored', reason: 'unknown_user_reference' };
    }

    const result = await this.fulfillment.fulfil({
      userId,
      specialReference: specialReference ?? null,
      transaction,
      source: 'webhook',
      rawPayload: body,
    });

    return { received: true, outcome: result.outcome, reason: result.reason };
  }

  /**
   * Transaction Response Callback (redirect) — user lands here after payment.
   */
  @Public()
  @Get('redirect')
  handleRedirect(@Query() query: Record<string, string>, @Res() res: Response) {
    const hmacSecret = this.paymobService.callbackHmacSecret;
    const receivedHmac = query.hmac;
    if (
      !hmacSecret ||
      !receivedHmac ||
      !verifyResponseCallbackHmac(query, receivedHmac, hmacSecret)
    ) {
      res.status(400).send(this.renderHtml(false, 'Payment verification failed.'));
      return;
    }

    const success = query.success === 'true';
    const appUrl = success
      ? (process.env.PAYMOB_APP_SUCCESS_URL ?? 'zakerly://payment/success')
      : (process.env.PAYMOB_APP_FAILURE_URL ?? 'zakerly://payment/failure');

    res.send(this.renderHtml(success, success ? 'Payment successful' : 'Payment failed', appUrl));
  }

  private renderHtml(success: boolean, message: string, deepLink?: string): string {
    const color = success ? '#00B894' : '#E17055';
    const linkBlock = deepLink
      ? `<p><a href="${deepLink}" style="color:#6C5CE7;font-weight:bold;">Return to Zakerly app</a></p>`
      : '<p>You can close this page and return to the app.</p>';

    return `<!DOCTYPE html><html><head><meta charset="utf-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/><title>Zakerly Payment</title></head><body style="font-family:system-ui,sans-serif;text-align:center;padding:48px 24px;"><h1 style="color:${color}">${message}</h1>${linkBlock}</body></html>`;
  }
}
