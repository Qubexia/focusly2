import { Injectable, Logger } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';

import { PaymobCheckoutAttemptsRepository } from './paymob-checkout-attempts.repository';
import { PaymobFulfillmentService } from './paymob-fulfillment.service';
import { PaymobService } from './paymob.service';
import { PaymobCheckoutAttemptDocument } from './schemas/paymob-checkout-attempt.schema';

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
 * Recovery goes through the same fulfilment as the webhook, keyed on the
 * Paymob transaction id, so a payment that arrives both ways is applied once.
 */
@Injectable()
export class PaymobReconciliationService {
  private readonly logger = new Logger(PaymobReconciliationService.name);

  constructor(
    private readonly paymobService: PaymobService,
    private readonly attemptsRepo: PaymobCheckoutAttemptsRepository,
    private readonly fulfillment: PaymobFulfillmentService,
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

    const result = await this.fulfillment.fulfil({
      userId: attempt.userId.toString(),
      specialReference: attempt.specialReference,
      transaction,
      source: 'reconciliation',
      rawPayload: { transaction },
      attempt,
    });

    if (result.outcome === 'ignored') {
      await this.attemptsRepo.markChecked(attemptId, result.reason ?? 'ignored');
      return null;
    }

    // `noop` means the webhook had already applied it — found, not recovered.
    return result.outcome === 'applied' ? (result.transactionId ?? null) : null;
  }

  private recoveryCutoff(): Date {
    const cutoff = new Date();
    cutoff.setDate(cutoff.getDate() - RECOVERY_WINDOW_DAYS);
    return cutoff;
  }
}
