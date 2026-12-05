import { Injectable, Logger } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';

import { aiSpendKey } from '../coins/coin-keys';
import { CoinsService } from '../coins/coins.service';

import { AiJobsRepository } from './ai-jobs.repository';

/** A study pack takes a minute or two; anything older than this is lost. */
export const STALE_AI_JOB_MINUTES = 30;
const SWEEP_BATCH_SIZE = 100;

/**
 * Safety net for coins taken by a job that will never finish — the queue was
 * unreachable, or the worker died mid-job. Without it the student keeps
 * waiting on a spinner and stays charged.
 */
@Injectable()
export class AiStaleJobsService {
  private readonly logger = new Logger(AiStaleJobsService.name);

  constructor(
    private readonly aiJobsRepo: AiJobsRepository,
    private readonly coins: CoinsService,
  ) {}

  @Cron(CronExpression.EVERY_10_MINUTES)
  async sweep(now: Date = new Date()): Promise<number> {
    const cutoff = new Date(now.getTime() - STALE_AI_JOB_MINUTES * 60_000);
    const stale = await this.aiJobsRepo.findStale(cutoff, SWEEP_BATCH_SIZE);

    let refunded = 0;
    for (const job of stale) {
      const jobId = job._id.toString();
      try {
        const failed = await this.aiJobsRepo.failIfUnfinished(
          jobId,
          'Timed out: the job never finished.',
        );
        if (!failed) continue; // finished while we were looking
        await this.coins.refundSpend(aiSpendKey(jobId), 'Job timed out');
        refunded++;
      } catch (error) {
        this.logger.error(`Could not expire stale AI job ${jobId}: ${String(error)}`);
      }
    }

    if (refunded) this.logger.warn(`Expired and refunded ${refunded} stale AI job(s).`);
    return refunded;
  }
}
