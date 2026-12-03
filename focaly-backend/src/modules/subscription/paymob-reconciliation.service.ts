import { Injectable, Logger } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';

import { PaymobCheckoutAttemptsRepository } from './paymob-checkout-attempts.repository';
import { PaymobService } from './paymob.service';
import { PaymobCheckoutAttemptDocument } from './schemas/paymob-checkout-attempt.schema';
import { SubscriptionsService } from './subscriptions.service';

/** How far back a checkout can still be settled by an inquiry. */
const RECOVERY_WINDOW_DAYS = 3;

/** Attempts examined per sweep, so a backlog cannot stall the scheduler. */
const SWEEP_BATCH_SIZE = 50;

export interface ReconcileResult {
  checked: number;
  recovered: number;
  transactionIds: string[];
}

/**
 * Safety net for payments that never reached us through the webhook — a
 * rejected signature, an outage, a network drop. Every checkout we handed out
 * is on record, so each one can be taken back to Paymob and asked: was this
 * actually paid?
 *
 * Recovery reuses the webhook's event id (`paymob-tx-<id>`), so a payment that
 * arrives both ways is applied exactly once.
 */
@Injectable()
export class PaymobReconciliationService {
  private readonly logger = new Logger(PaymobReconciliationService.name);

  constructor(
    private readonly paymobService: PaymobService,
    private readonly attemptsRepo: PaymobCheckoutAttemptsRepository,
    private readonly subscriptionsService: SubscriptionsService,
  ) {}

  /** On-demand check, for when a user comes back from checkout still unpaid. */
  async reconcileUser(userId: string): Promise<ReconcileResult> {
    const attempts = await this.attemptsRepo.findPendingForUser(userId, this.recoveryCutoff());
    return this.reconcileAttempts(attempts);
  }

  @Cron(CronExpression.EVERY_10_MINUTES)
  async sweepPendingCheckouts(): Promise<void> {
    await this.attemptsRepo.abandonOlderThan(this.recoveryCutoff());

    const attempts = await this.attemptsRepo.findPendingToSweep(
      this.recoveryCutoff(),
      SWEEP_BATCH_SIZE,
    );
    if (!attempts.length) return;

    const result = await this.reconcileAttempts(attempts);
    if (result.recovered) {
      this.logger.warn(
        `Reconciliation recovered ${result.recovered} paid checkout(s) the webhook missed: ` +
          result.transactionIds.join(', '),
      );
    }
  }

  private async reconcileAttempts(
    attempts: PaymobCheckoutAttemptDocument[],
  ): Promise<ReconcileResult> {
    const transactionIds: string[] = [];

    for (const attempt of attempts) {
      try {
        const txId = await this.reconcileAttempt(attempt);
        if (txId) transactionIds.push(txId);
      } catch (error) {
        // One unreachable inquiry must not abort the rest of the batch.
        this.logger.error(`Reconciling ${attempt.specialReference} failed: ${String(error)}`);
        await this.attemptsRepo.markChecked(attempt._id.toString(), 'inquiry_failed');
      }
    }

    return { checked: attempts.length, recovered: transactionIds.length, transactionIds };
  }

  private async reconcileAttempt(attempt: PaymobCheckoutAttemptDocument): Promise<string | null> {
    const attemptId = attempt._id.toString();
    const transaction = await this.paymobService.inquireOrderByReference(attempt.specialReference);

    if (!transaction) {
      await this.attemptsRepo.markChecked(attemptId, 'no_successful_transaction');
      return null;
    }

    // Entitlement follows the amount Paymob confirms, never what the checkout
    // asked for — same rule the webhook applies.
    const expectedCurrency = await this.paymobService.getCurrency();
    const paidCurrency =
      typeof transaction.currency === 'string' ? transaction.currency.toUpperCase() : '';
    if (paidCurrency && paidCurrency !== expectedCurrency) {
      await this.attemptsRepo.markChecked(attemptId, 'currency_mismatch');
      return null;
    }

    const plan = await this.paymobService.resolvePlanFromAmount(transaction.amount_cents);
    if (!plan) {
      await this.attemptsRepo.markChecked(attemptId, 'amount_matches_no_plan');
      return null;
    }

    const rawId = transaction.id;
    const transactionId =
      typeof rawId === 'string' || typeof rawId === 'number' ? String(rawId) : null;
    if (!transactionId) {
      await this.attemptsRepo.markChecked(attemptId, 'transaction_has_no_id');
      return null;
    }

    // Late recovery must not silently shorten what was bought: the period runs
    // from when the payment happened, not from when we noticed it.
    const paidAt = this.parsePaidAt(transaction) ?? attempt.createdAt;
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
      userId: attempt.userId.toString(),
      status: 'active',
      currentPeriodEnd: periodEnd,
      priceId: attempt.specialReference,
      eventTimestamp: paidAt,
      rawPayload: { source: 'reconciliation', transaction },
      amountCents: Number(transaction.amount_cents),
      currency: paidCurrency || expectedCurrency,
      plan,
    });

    await this.attemptsRepo.settle(attemptId, 'paid', transactionId);

    // `noop` means the webhook had already applied it — found, not recovered.
    return result.outcome === 'applied' ? transactionId : null;
  }

  private parsePaidAt(transaction: Record<string, unknown>): Date | null {
    const raw = transaction.created_at;
    if (typeof raw !== 'string') return null;
    const parsed = new Date(raw);
    return Number.isNaN(parsed.getTime()) ? null : parsed;
  }

  private recoveryCutoff(): Date {
    const cutoff = new Date();
    cutoff.setDate(cutoff.getDate() - RECOVERY_WINDOW_DAYS);
    return cutoff;
  }
}
