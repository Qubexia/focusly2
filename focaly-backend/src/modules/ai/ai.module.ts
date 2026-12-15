import { Module } from '@nestjs/common';
import { CqrsModule } from '@nestjs/cqrs';
import { MongooseModule } from '@nestjs/mongoose';

import { CoinsModule } from '../coins/coins.module';
import { NotificationsModule } from '../notifications/notifications.module';
import { PlatformSettingsModule } from '../platform-settings/platform-settings.module';

import { AiArtifactsRepository } from './ai-artifacts.repository';
import { AiFilesController } from './ai-files.controller';
import { AiFilesService } from './ai-files.service';
import { AiJobsRepository } from './ai-jobs.repository';
import { AiRateLimiterService } from './ai-rate-limiter.service';
import { AiSettingsService } from './ai-settings.service';
import { AiStaleJobsService } from './ai-stale-jobs.service';
import { AiWorkerService } from './ai-worker.service';
import { AiController } from './ai.controller';
import { AiJobCompletedHandler } from './handlers/ai-job-completed.handler';
import { QuizAttemptsRepository } from './quiz/quiz-attempts.repository';
import { AiArtifact, AiArtifactSchema } from './schemas/ai-artifact.schema';
import { AiJob, AiJobSchema } from './schemas/ai-job.schema';
import { AiSetting, AiSettingSchema } from './schemas/ai-setting.schema';
import { QuizAttempt, QuizAttemptSchema } from './schemas/quiz-attempt.schema';
import { AiWorker } from './workers/ai.worker';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: AiJob.name, schema: AiJobSchema },
      { name: AiArtifact.name, schema: AiArtifactSchema },
      { name: AiSetting.name, schema: AiSettingSchema },
      { name: QuizAttempt.name, schema: QuizAttemptSchema },
    ]),
    CqrsModule,
    NotificationsModule,
    PlatformSettingsModule,
    CoinsModule,
  ],
  controllers: [AiController, AiFilesController],
  providers: [
    AiJobsRepository,
    AiArtifactsRepository,
    AiFilesService,
    AiRateLimiterService,
    AiSettingsService,
    AiStaleJobsService,
    AiWorkerService,
    AiWorker,
    AiJobCompletedHandler,
    QuizAttemptsRepository,
  ],
  exports: [AiJobsRepository, AiArtifactsRepository, AiSettingsService],
})
export class AiModule {}
