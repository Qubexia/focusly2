import {
  Body,
  Controller,
  Delete,
  ForbiddenException,
  Get,
  HttpCode,
  HttpException,
  HttpStatus,
  NotFoundException,
  Param,
  Post,
  Query,
} from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';

import { CurrentUser, CurrentUserPayload } from '../../common/decorators/current-user.decorator';
import { aiSpendKey } from '../coins/coin-keys';
import { CoinsService } from '../coins/coins.service';
import { PlatformSettingsService } from '../platform-settings/platform-settings.service';

import { AiArtifactsRepository } from './ai-artifacts.repository';
import { AiFilesService } from './ai-files.service';
import { AiJobsRepository } from './ai-jobs.repository';
import { AiRateLimiterService } from './ai-rate-limiter.service';
import { AiSettingsService } from './ai-settings.service';
import { AiWorkerService } from './ai-worker.service';
import { SubmitAiNotesJobDto } from './dto';

@ApiTags('AI')
@Controller({ path: 'ai', version: '1' })
export class AiController {
  constructor(
    private readonly aiJobsRepo: AiJobsRepository,
    private readonly aiArtifactsRepo: AiArtifactsRepository,
    private readonly rateLimiter: AiRateLimiterService,
    private readonly aiWorkerService: AiWorkerService,
    private readonly aiSettings: AiSettingsService,
    private readonly aiFiles: AiFilesService,
    private readonly coins: CoinsService,
    private readonly platformSettings: PlatformSettingsService,
  ) {}

  @Post('notes/jobs')
  @HttpCode(HttpStatus.ACCEPTED)
  async submitJob(@CurrentUser() user: CurrentUserPayload, @Body() dto: SubmitAiNotesJobDto) {
    const settings = await this.aiSettings.resolve();
    if (!settings.enabled || !settings.apiKey) {
      throw new HttpException(
        {
          error: 'AI_UNAVAILABLE',
          message: 'AI features are currently unavailable. Please try again later.',
        },
        HttpStatus.SERVICE_UNAVAILABLE,
      );
    }

    const rateCheck = await this.rateLimiter.check(user.id);
    if (!rateCheck.allowed) {
      throw new HttpException(
        {
          error: 'AI_RATE_LIMIT',
          message: 'AI rate limit reached. Try again later.',
          retryAfterMs: rateCheck.retryAfterMs,
        },
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    // Reject borrowed file references up front: an S3 key is only usable by the
    // account it was presigned for, and a GridFS id only by its uploader.
    const ownedPrefix = `uploads/${user.id}/`;
    if ((dto.imageKeys ?? []).some((key) => !key.startsWith(ownedPrefix))) {
      throw new ForbiddenException({ message: 'One or more image keys do not belong to you.' });
    }

    for (const fileId of dto.pdfKeys ?? []) {
      if (!(await this.aiFiles.isOwnedBy(fileId, user.id))) {
        throw new ForbiddenException({ message: 'One or more PDF files do not belong to you.' });
      }
    }

    const { aiFeatureCosts } = await this.platformSettings.resolve();
    const coinCost = aiFeatureCosts.study_pack;

    const job = await this.aiJobsRepo.create({
      userId: user.id,
      subjectId: dto.subjectId ?? null,
      chapterId: dto.chapterId ?? null,
      imageKeys: dto.imageKeys ?? [],
      pdfKeys: dto.pdfKeys ?? [],
      language: dto.language ?? null,
      detailLevel: dto.detailLevel ?? null,
      coinCost,
    });
    const jobId = String(job._id);

    // Charge before queueing. Not enough coins → the job never existed.
    let balance: number;
    try {
      const spent = await this.coins.spend({
        userId: user.id,
        feature: 'study_pack',
        amount: coinCost,
        refId: jobId,
        idempotencyKey: aiSpendKey(jobId),
      });
      balance = spent.balance;
    } catch (error) {
      await this.aiJobsRepo.deleteById(jobId);
      throw error;
    }

    try {
      await this.aiWorkerService.enqueueJob(
        jobId,
        user.id,
        dto.subjectId ?? null,
        dto.chapterId ?? null,
      );
    } catch (error) {
      await this.coins.refundSpend(aiSpendKey(jobId), 'Job could not be queued');
      await this.aiJobsRepo.updateStatus(jobId, 'failed', {
        failureReason: 'Could not queue the job.',
        completedAt: new Date(),
      });
      throw error;
    }

    await this.rateLimiter.increment(user.id);

    return { jobId, status: 'queued', coinCost, balance };
  }

  @Get('notes/jobs/:id')
  async getJob(@CurrentUser() user: CurrentUserPayload, @Param('id') id: string) {
    const job = await this.aiJobsRepo.findByIdAndUser(id, user.id);
    if (!job) {
      throw new NotFoundException({ message: 'Job not found.' });
    }

    return job;
  }

  @Get('artifacts')
  async getArtifacts(
    @CurrentUser() user: CurrentUserPayload,
    @Query('subjectId') subjectId?: string,
    @Query('chapterId') chapterId?: string,
  ) {
    if (chapterId) {
      return this.aiArtifactsRepo.findByChapter(user.id, chapterId);
    }
    return this.aiArtifactsRepo.findBySubject(user.id, subjectId ?? '');
  }

  @Delete('artifacts/jobs/:jobId')
  @HttpCode(HttpStatus.NO_CONTENT)
  async deleteJobArtifacts(
    @CurrentUser() user: CurrentUserPayload,
    @Param('jobId') jobId: string,
  ): Promise<void> {
    const deletedCount = await this.aiArtifactsRepo.deleteByJob(user.id, jobId);
    if (deletedCount === 0) {
      throw new NotFoundException('Study pack not found.');
    }
  }
}
