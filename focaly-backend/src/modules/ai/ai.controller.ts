import {
  BadRequestException,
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
import mongoose from 'mongoose';

import { CurrentUser, CurrentUserPayload } from '../../common/decorators/current-user.decorator';
import { aiSpendKey } from '../coins/coin-keys';
import { CoinsService } from '../coins/coins.service';
import { PlatformSettingsService } from '../platform-settings/platform-settings.service';

import { AiArtifactsRepository } from './ai-artifacts.repository';
import { AiFilesService } from './ai-files.service';
import { AiJobType, sourceKindOf } from './ai-job-types';
import { AiJobsRepository } from './ai-jobs.repository';
import { AiRateLimiterService } from './ai-rate-limiter.service';
import { AiSettingsService } from './ai-settings.service';
import { AiWorkerService } from './ai-worker.service';
import { SubmitAiJobDto, SubmitAiNotesJobDto, SubmitQuizAttemptDto } from './dto';
import { QuizAttemptsRepository } from './quiz/quiz-attempts.repository';
import { gradeQuiz, GradableQuestion, hideQuizAnswers } from './quiz/quiz-grading';
import { MAX_SOURCES_PER_JOB } from './workers/ai.worker';

/** Everything a job needs once the request has been validated. */
interface JobRequest {
  type: AiJobType;
  subjectId: string | null;
  chapterId: string | null;
  fileIds: string[];
  imageKeys: string[];
  sourceJobId: string | null;
  userNote: string | null;
  language: string | null;
  detailLevel: string | null;
  questionCount: number | null;
}

/** Types that can work from a typed question alone, without any file. */
const TEXT_ONLY_TYPES: AiJobType[] = ['explain', 'solve'];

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
    private readonly quizAttempts: QuizAttemptsRepository,
  ) {}

  /** Starts any AI job: study_pack, exam_questions, quiz, explain or solve. */
  @Post('jobs')
  @HttpCode(HttpStatus.ACCEPTED)
  submitAiJob(@CurrentUser() user: CurrentUserPayload, @Body() dto: SubmitAiJobDto) {
    return this.createJob(user, {
      type: dto.type,
      subjectId: dto.subjectId,
      chapterId: dto.chapterId ?? null,
      fileIds: [...(dto.pdfKeys ?? []), ...(dto.fileIds ?? [])],
      imageKeys: [],
      sourceJobId: dto.sourceJobId ?? null,
      userNote: dto.prompt?.trim() || null,
      language: dto.language ?? null,
      detailLevel: dto.detailLevel ?? null,
      questionCount: dto.questionCount ?? null,
    });
  }

  /** Study pack (summary + flashcards + questions). Kept for older app builds. */
  @Post('notes/jobs')
  @HttpCode(HttpStatus.ACCEPTED)
  submitJob(@CurrentUser() user: CurrentUserPayload, @Body() dto: SubmitAiNotesJobDto) {
    return this.createJob(user, {
      type: 'study_pack',
      subjectId: dto.subjectId ?? null,
      chapterId: dto.chapterId ?? null,
      fileIds: dto.pdfKeys ?? [],
      imageKeys: dto.imageKeys ?? [],
      sourceJobId: null,
      userNote: null,
      language: dto.language ?? null,
      detailLevel: dto.detailLevel ?? null,
      questionCount: null,
    });
  }

  private async createJob(user: CurrentUserPayload, req: JobRequest) {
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

    let fileIds = [...new Set(req.fileIds)];
    let imageKeys = req.imageKeys;

    // "Quiz me on this file": reuse the sources of one of the caller's own jobs.
    if (req.sourceJobId) {
      const source = await this.aiJobsRepo.findByIdAndUser(req.sourceJobId, user.id);
      if (!source) {
        throw new NotFoundException({ message: 'Source job not found.' });
      }
      fileIds = [...new Set([...fileIds, ...(source.pdfKeys ?? []), ...(source.fileIds ?? [])])];
      imageKeys = [...imageKeys, ...(source.imageKeys ?? [])];
    }

    if (fileIds.length > MAX_SOURCES_PER_JOB) {
      throw new BadRequestException({
        message: `Attach at most ${MAX_SOURCES_PER_JOB} files per request.`,
      });
    }

    // Reject borrowed file references up front: an S3 key is only usable by the
    // account it was presigned for, and a GridFS id only by its uploader.
    const ownedPrefix = `uploads/${user.id}/`;
    if (imageKeys.some((key) => !key.startsWith(ownedPrefix))) {
      throw new ForbiddenException({ message: 'One or more image keys do not belong to you.' });
    }

    const audioKeys: string[] = [];
    for (const fileId of fileIds) {
      const info = await this.aiFiles.info(fileId, user.id);
      if (!info) {
        throw new ForbiddenException({ message: 'One or more files do not belong to you.' });
      }
      if (sourceKindOf(info.contentType) === 'audio') {
        audioKeys.push(fileId);
      }
    }

    const hasFiles = fileIds.length > 0 || imageKeys.length > 0;
    if (!hasFiles && !(TEXT_ONLY_TYPES.includes(req.type) && req.userNote)) {
      throw new BadRequestException({
        code: 'NO_SOURCE',
        message: TEXT_ONLY_TYPES.includes(req.type)
          ? 'Attach a file or type your question.'
          : 'Provide at least one file.',
      });
    }

    const { aiFeatureCosts } = await this.platformSettings.resolve();
    const coinCost =
      aiFeatureCosts[req.type] + (audioKeys.length > 0 ? aiFeatureCosts.audio_surcharge : 0);

    const job = await this.aiJobsRepo.create({
      userId: user.id,
      type: req.type,
      subjectId: req.subjectId,
      chapterId: req.chapterId,
      imageKeys,
      fileIds,
      audioKeys,
      sourceJobId: req.sourceJobId,
      userNote: req.userNote,
      language: req.language,
      detailLevel: req.detailLevel,
      questionCount: req.questionCount,
      coinCost,
    });
    const jobId = String(job._id);

    // Charge before queueing. Not enough coins → the job never existed.
    let balance: number;
    let coinTxId: string | null;
    try {
      const spent = await this.coins.spend({
        userId: user.id,
        feature: req.type,
        amount: coinCost,
        refId: jobId,
        idempotencyKey: aiSpendKey(jobId),
      });
      balance = spent.balance;
      coinTxId = spent.transactionId;
    } catch (error) {
      await this.aiJobsRepo.deleteById(jobId);
      throw error;
    }

    // Bookkeeping only: the refund is keyed on the job, not on this id.
    if (coinTxId) {
      await this.aiJobsRepo.setCoinTx(jobId, coinTxId).catch(() => undefined);
    }

    try {
      await this.aiWorkerService.enqueueJob(jobId, user.id, req.subjectId, req.chapterId);
    } catch (error) {
      await this.coins.refundSpend(aiSpendKey(jobId), 'Job could not be queued');
      await this.aiJobsRepo.updateStatus(jobId, 'failed', {
        failureReason: 'Could not queue the job.',
        completedAt: new Date(),
      });
      throw error;
    }

    await this.rateLimiter.increment(user.id);

    return { jobId, type: req.type, status: 'queued', coinCost, balance };
  }

  @Get('jobs')
  listJobs(@CurrentUser() user: CurrentUserPayload, @Query('limit') limit?: string) {
    const parsed = Number(limit);
    const safe = Number.isInteger(parsed) && parsed > 0 ? Math.min(parsed, 50) : 20;
    return this.aiJobsRepo.findByUser(user.id, safe);
  }

  @Get('jobs/:id')
  getAiJob(@CurrentUser() user: CurrentUserPayload, @Param('id') id: string) {
    return this.getJob(user, id);
  }

  @Get('notes/jobs/:id')
  async getJob(@CurrentUser() user: CurrentUserPayload, @Param('id') id: string) {
    const job = mongoose.isValidObjectId(id)
      ? await this.aiJobsRepo.findByIdAndUser(id, user.id)
      : null;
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
    const artifacts = chapterId
      ? await this.aiArtifactsRepo.findByChapter(user.id, chapterId)
      : await this.aiArtifactsRepo.findBySubject(user.id, subjectId ?? '');

    // Quiz answers stay on the server until the student submits an attempt.
    return artifacts.map((artifact) => {
      const plain = artifact.toObject() as unknown as Record<string, unknown>;
      if (plain.kind === 'quiz') {
        plain.content = hideQuizAnswers((plain.content ?? {}) as Record<string, unknown>);
      }
      return plain;
    });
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
    await this.quizAttempts.deleteByJob(user.id, jobId);
  }

  /** Grades a quiz attempt on the server and returns the corrections. */
  @Post('quizzes/:artifactId/attempts')
  @HttpCode(HttpStatus.CREATED)
  async submitQuizAttempt(
    @CurrentUser() user: CurrentUserPayload,
    @Param('artifactId') artifactId: string,
    @Body() dto: SubmitQuizAttemptDto,
  ) {
    const quiz = await this.findQuiz(user.id, artifactId);
    const questions = (quiz.content.questions ?? []) as GradableQuestion[];
    const grade = gradeQuiz(questions, dto.answers);

    const attempt = await this.quizAttempts.create({
      userId: user.id,
      artifactId,
      jobId: String(quiz.jobId),
      subjectId: quiz.subjectId ? String(quiz.subjectId) : null,
      answers: grade.results.map((result) => result.selectedIndex),
      score: grade.score,
      total: grade.total,
      percent: grade.percent,
      durationSec: dto.durationSec ?? null,
    });

    return { attemptId: String(attempt._id), createdAt: attempt.createdAt, ...grade };
  }

  @Get('quizzes/:artifactId/attempts')
  async listQuizAttempts(
    @CurrentUser() user: CurrentUserPayload,
    @Param('artifactId') artifactId: string,
  ) {
    await this.findQuiz(user.id, artifactId);
    return this.quizAttempts.findByArtifact(user.id, artifactId);
  }

  private async findQuiz(userId: string, artifactId: string) {
    const artifact = mongoose.isValidObjectId(artifactId)
      ? await this.aiArtifactsRepo.findByIdAndUser(artifactId, userId)
      : null;
    if (!artifact || artifact.kind !== 'quiz') {
      throw new NotFoundException({ message: 'Quiz not found.' });
    }
    return artifact;
  }
}
