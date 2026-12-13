import { createHash } from 'crypto';

import { DetectDocumentTextCommand, TextractClient } from '@aws-sdk/client-textract';
import { Processor, WorkerHost } from '@nestjs/bullmq';
import { Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { EventBus } from '@nestjs/cqrs';
import { Job } from 'bullmq';
import OpenAI from 'openai';

import { QUEUE_AI } from '../../../infrastructure/queue/queue.constants';
import { AiJobCompletedEvent } from '../../../shared/events/ai-job-completed.event';
import { aiSpendKey } from '../../coins/coin-keys';
import { CoinsService } from '../../coins/coins.service';
import { AiArtifactsRepository } from '../ai-artifacts.repository';
import { AiFilesService } from '../ai-files.service';
import { isAiJobType, sourceKindOf } from '../ai-job-types';
import { AiJobsRepository } from '../ai-jobs.repository';
import { AiSettingsService, ResolvedAiSettings } from '../ai-settings.service';
import { GeminiClient, GeminiSource } from '../gemini.client';
import { GENERATORS, GenerationResult } from '../generators';
import { PromptContext, systemPromptOrDefault } from '../prompts/shared';
import {
  buildStudyPackInstruction,
  parseStudyPack,
  studyConfigFor,
} from '../prompts/study-pack.prompt';
import { AiJobDocument } from '../schemas/ai-job.schema';

interface AiJobData {
  jobId: string;
  userId: string;
  subjectId: string | null;
  chapterId?: string | null;
}

/** At most this many source files are sent to the model per job. */
export const MAX_SOURCES_PER_JOB = 10;

@Processor(QUEUE_AI)
export class AiWorker extends WorkerHost {
  private readonly logger = new Logger(AiWorker.name);
  private readonly gemini = new GeminiClient();

  constructor(
    private readonly aiJobsRepo: AiJobsRepository,
    private readonly aiArtifactsRepo: AiArtifactsRepository,
    private readonly aiFiles: AiFilesService,
    private readonly eventBus: EventBus,
    private readonly config: ConfigService,
    private readonly aiSettings: AiSettingsService,
    private readonly coins: CoinsService,
  ) {
    super();
  }

  async process(job: Job<AiJobData>): Promise<void> {
    await this.runJob(job.data);
  }

  /**
   * Core job processing. Invoked by the BullMQ processor, or directly (inline)
   * when Redis/queues are disabled in local dev (FOCALY_DISABLE_REDIS=true).
   */
  async runJob(data: AiJobData): Promise<void> {
    const { jobId, userId, subjectId, chapterId = null } = data;

    await this.aiJobsRepo.updateStatus(jobId, 'processing', { startedAt: new Date() });

    try {
      if (!subjectId) {
        // Nothing gets generated without a subject, so nothing is owed.
        await this.coins.refundSpend(aiSpendKey(jobId), 'No subject: nothing generated');
        await this.aiJobsRepo.updateStatus(jobId, 'completed', { completedAt: new Date() });
        this.eventBus.publish(new AiJobCompletedEvent(userId, jobId, '', []));
        return;
      }

      const aiJob = await this.aiJobsRepo.findByIdAndUser(jobId, userId);
      if (!aiJob) {
        throw new Error(`AI job not found: ${jobId}`);
      }

      const settings = await this.aiSettings.resolve();
      if (!settings.enabled) {
        throw new Error('AI features are currently disabled by the administrator.');
      }

      const type = isAiJobType(aiJob.type) ? aiJob.type : 'study_pack';
      const fileIds = this.gridFsIds(aiJob);
      const legacyImageKeys = aiJob.imageKeys ?? [];

      const cacheHash = createHash('sha256')
        .update([type, ...fileIds, ...legacyImageKeys, aiJob.userNote ?? ''].join('|'))
        .digest('hex');
      await this.aiJobsRepo.updateStatus(jobId, 'processing', { ocrCacheHash: cacheHash });

      let result: GenerationResult;
      if (type === 'study_pack' && fileIds.length === 0 && legacyImageKeys.length > 0) {
        // Old app builds upload photos to S3 for Textract OCR.
        result = await this.legacyImageStudyPack(aiJob, userId, settings);
      } else {
        result = await this.generate(aiJob, type, fileIds, userId, settings);
      }

      for (const artifact of result.artifacts) {
        await this.aiArtifactsRepo.create({
          userId,
          subjectId,
          chapterId,
          jobId,
          kind: artifact.kind,
          content: artifact.content,
        });
      }

      await this.aiJobsRepo.updateStatus(jobId, 'completed', {
        completedAt: new Date(),
        tokensIn: result.tokensIn ?? undefined,
        tokensOut: result.tokensOut ?? undefined,
      });

      const lang = /[\u0600-\u06FF]/.test(JSON.stringify(result.artifacts).slice(0, 4000))
        ? 'ar'
        : 'en';
      this.eventBus.publish(
        new AiJobCompletedEvent(userId, jobId, subjectId ?? '', [], type, lang),
      );
    } catch (err) {
      const msg = err instanceof Error ? err.message : 'Unknown error';
      this.logger.error(`AI job ${jobId} failed: ${msg}`);
      await this.aiJobsRepo.updateStatus(jobId, 'failed', {
        failureReason: msg,
        completedAt: new Date(),
      });
      // A failed job must not cost the student anything.
      try {
        await this.coins.refundSpend(aiSpendKey(jobId), msg.slice(0, 200));
      } catch (refundError) {
        this.logger.error(`Refund for AI job ${jobId} failed: ${String(refundError)}`);
      }
    }
  }

  /** GridFS file ids of a job: legacy pdfKeys plus v2 fileIds, de-duplicated. */
  private gridFsIds(job: AiJobDocument): string[] {
    return [...new Set([...(job.pdfKeys ?? []), ...(job.fileIds ?? [])])];
  }

  private async generate(
    job: AiJobDocument,
    type: keyof typeof GENERATORS,
    fileIds: string[],
    userId: string,
    settings: ResolvedAiSettings,
  ): Promise<GenerationResult> {
    const apiKey = this.config.get<string>('openai.geminiApiKey') ?? '';
    const model = this.config.get<string>('openai.geminiModel') ?? 'gemini-2.5-flash';
    if (!apiKey) {
      throw new Error('Gemini is not configured (set GEMINI_API_KEY).');
    }

    // Ownership is re-checked inside AiFilesService on every read.
    const sources: GeminiSource[] = [];
    for (const fileId of fileIds.slice(0, MAX_SOURCES_PER_JOB)) {
      const info = await this.aiFiles.info(fileId, userId);
      if (!info || !sourceKindOf(info.contentType)) {
        throw new Error('A source file is missing or not readable.');
      }
      sources.push({ mime: info.contentType, data: await this.aiFiles.read(fileId, userId) });
    }

    const userNote = job.userNote?.trim() || null;
    if (sources.length === 0 && !userNote) {
      throw new Error('No source material was provided for this job.');
    }

    const prompt: PromptContext = {
      language: job.language,
      userNote,
      adminOverride: settings.promptOverrides[type] ?? null,
      hasSources: sources.length > 0,
      hasAudio: sources.some((source) => source.mime.startsWith('audio/')),
    };

    return GENERATORS[type]({
      gemini: this.gemini,
      apiKey,
      model,
      temperature: settings.temperature,
      systemPrompt: systemPromptOrDefault(settings.systemPrompt),
      sources,
      prompt,
      detailLevel: job.detailLevel,
      questionCount: job.questionCount,
    });
  }

  /** Pre-v2 path: S3 photos → Textract OCR → OpenAI-compatible model. */
  private async legacyImageStudyPack(
    job: AiJobDocument,
    userId: string,
    settings: ResolvedAiSettings,
  ): Promise<GenerationResult> {
    const ownedPrefix = `uploads/${userId}/`;
    const imageKeys = (job.imageKeys ?? []).filter((key) => key.startsWith(ownedPrefix));
    if (imageKeys.length !== (job.imageKeys ?? []).length) {
      throw new Error('Job references image keys that do not belong to this user');
    }
    if (!settings.apiKey) {
      throw new Error('OpenAI is not configured (set an API key in the admin dashboard).');
    }
    const s3Bucket = this.config.get<string>('s3.bucket') ?? '';
    if (!s3Bucket) {
      throw new Error('S3 bucket is not configured (S3_BUCKET missing).');
    }
    const region =
      this.config.get<string>('openai.textractRegion') ||
      this.config.get<string>('s3.region') ||
      'us-east-1';

    const ocrText = (await this.extractOcrText(imageKeys, s3Bucket, region)).slice(0, 40_000);
    if (ocrText.trim().length === 0) {
      throw new Error('Textract returned empty OCR text.');
    }

    const usesCustomBaseUrl = settings.baseUrl.length > 0;
    const openai = new OpenAI({
      apiKey: settings.apiKey,
      baseURL: usesCustomBaseUrl ? settings.baseUrl : undefined,
      defaultHeaders: usesCustomBaseUrl
        ? { 'HTTP-Referer': 'https://zakerlyai.tech', 'X-Title': 'Zakerly' }
        : undefined,
    });

    const config = studyConfigFor(job.detailLevel);
    const instruction = buildStudyPackInstruction(
      {
        language: job.language,
        userNote: null,
        adminOverride: settings.promptOverrides.study_pack ?? null,
        hasSources: false,
        hasAudio: false,
      },
      config,
    );
    const completion = await openai.chat.completions.create({
      model: settings.model,
      temperature: settings.temperature,
      ...(!usesCustomBaseUrl ? { response_format: { type: 'json_object' as const } } : {}),
      messages: [
        { role: 'system', content: systemPromptOrDefault(settings.systemPrompt) },
        {
          role: 'user',
          content: `Use the OCR text below as the source material.\n\nOCR TEXT:\n${ocrText}\n\n${instruction}`,
        },
      ],
    });

    const pack = parseStudyPack(completion.choices?.[0]?.message?.content ?? '{}', config);
    return {
      artifacts: [
        { kind: 'summary', content: { text: pack.summary } },
        { kind: 'flashcards', content: { cards: pack.flashcards } },
        { kind: 'questions', content: { questions: pack.questions } },
      ],
      tokensIn: completion.usage?.prompt_tokens,
      tokensOut: completion.usage?.completion_tokens,
    };
  }

  private async extractOcrText(keys: string[], bucket: string, region: string): Promise<string> {
    const client = new TextractClient({ region });
    const parts: string[] = [];
    for (const key of keys.slice(0, 4)) {
      const res = await client.send(
        new DetectDocumentTextCommand({ Document: { S3Object: { Bucket: bucket, Name: key } } }),
      );
      const text = (res.Blocks ?? [])
        .filter((b) => b.BlockType === 'LINE' && (b.Text?.trim() ?? '') !== '')
        .map((b) => b.Text)
        .join('\n');
      if (text.trim().length > 0) parts.push(text);
    }
    return parts.join('\n\n');
  }
}
