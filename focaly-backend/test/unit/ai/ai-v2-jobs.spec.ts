import {
  BadRequestException,
  ForbiddenException,
  HttpException,
  NotFoundException,
} from '@nestjs/common';

import type { CurrentUserPayload } from '../../../src/common/decorators/current-user.decorator';
import { AiArtifactsRepository } from '../../../src/modules/ai/ai-artifacts.repository';
import { AiFilesController } from '../../../src/modules/ai/ai-files.controller';
import { AiFilesService } from '../../../src/modules/ai/ai-files.service';
import { AiJobsRepository } from '../../../src/modules/ai/ai-jobs.repository';
import { AiRateLimiterService } from '../../../src/modules/ai/ai-rate-limiter.service';
import { AiSettingsService } from '../../../src/modules/ai/ai-settings.service';
import { AiWorkerService } from '../../../src/modules/ai/ai-worker.service';
import { AiController } from '../../../src/modules/ai/ai.controller';
import { QuizAttemptsRepository } from '../../../src/modules/ai/quiz/quiz-attempts.repository';
import { CoinsService } from '../../../src/modules/coins/coins.service';
import { DEFAULT_AI_FEATURE_COSTS } from '../../../src/modules/platform-settings/ai-feature-costs';
import { PlatformSettingsService } from '../../../src/modules/platform-settings/platform-settings.service';

const OWNER = 'aaaaaaaaaaaaaaaaaaaaaaaa';
const ATTACKER = 'bbbbbbbbbbbbbbbbbbbbbbbb';
const SUBJECT = 'dddddddddddddddddddddddd';
const PDF = '64b7f0c2c1a2b3d4e5f60718';
const AUDIO = '64b7f0c2c1a2b3d4e5f60719';
const SOURCE_JOB = 'eeeeeeeeeeeeeeeeeeeeeeee';
const QUIZ_ID = 'ffffffffffffffffffffffff';

const user = (id: string): CurrentUserPayload =>
  ({ id, email: 'x@example.com', role: 'user' }) as CurrentUserPayload;

const FILES: Record<string, { contentType: string; length: number }> = {
  [PDF]: { contentType: 'application/pdf', length: 1000 },
  [AUDIO]: { contentType: 'audio/mpeg', length: 5000 },
};

describe('AI v2 jobs', () => {
  let jobsRepo: Record<string, jest.Mock>;
  let artifactsRepo: Record<string, jest.Mock>;
  let attempts: Record<string, jest.Mock>;
  let coins: { spend: jest.Mock; refundSpend: jest.Mock };
  let worker: { enqueueJob: jest.Mock };
  let controller: AiController;

  beforeEach(() => {
    jobsRepo = {
      findByIdAndUser: jest.fn((id: string, userId: string) =>
        Promise.resolve(
          id === SOURCE_JOB && userId === OWNER
            ? { _id: SOURCE_JOB, userId: OWNER, pdfKeys: [PDF], fileIds: [], imageKeys: [] }
            : null,
        ),
      ),
      create: jest.fn(() => Promise.resolve({ _id: 'job-2' })),
      deleteById: jest.fn(() => Promise.resolve(undefined)),
      updateStatus: jest.fn(() => Promise.resolve(null)),
      setCoinTx: jest.fn(() => Promise.resolve(undefined)),
    };
    const quizDoc = {
      _id: QUIZ_ID,
      kind: 'quiz',
      jobId: SOURCE_JOB,
      subjectId: SUBJECT,
      content: {
        questions: [
          { question: 'q1', options: ['a', 'b', 'c', 'd'], correctIndex: 2, explanation: 'x' },
          { question: 'q2', options: ['a', 'b', 'c', 'd'], correctIndex: 0, explanation: 'y' },
        ],
      },
      toObject() {
        return { kind: this.kind, content: this.content };
      },
    };
    artifactsRepo = {
      findByIdAndUser: jest.fn((id: string, userId: string) =>
        Promise.resolve(id === QUIZ_ID && userId === OWNER ? quizDoc : null),
      ),
      findBySubject: jest.fn(() => Promise.resolve([quizDoc])),
    };
    attempts = {
      create: jest.fn((input: Record<string, unknown>) =>
        Promise.resolve({ _id: 'attempt-1', createdAt: new Date(0), ...input }),
      ),
      findByArtifact: jest.fn(() => Promise.resolve([])),
      deleteByJob: jest.fn(() => Promise.resolve(undefined)),
    };
    coins = {
      spend: jest.fn(() => Promise.resolve({ applied: true, balance: 20, transactionId: 'ct-9' })),
      refundSpend: jest.fn(() => Promise.resolve(null)),
    };
    worker = { enqueueJob: jest.fn(() => Promise.resolve(undefined)) };

    controller = new AiController(
      jobsRepo as unknown as AiJobsRepository,
      artifactsRepo as unknown as AiArtifactsRepository,
      {
        check: jest.fn(() => Promise.resolve({ allowed: true })),
        increment: jest.fn(() => Promise.resolve(undefined)),
      } as unknown as AiRateLimiterService,
      worker as unknown as AiWorkerService,
      {
        resolve: jest.fn(() => Promise.resolve({ enabled: true, apiKey: 'k' })),
      } as unknown as AiSettingsService,
      {
        info: jest.fn((fileId: string, userId: string) =>
          Promise.resolve(userId === OWNER ? (FILES[fileId] ?? null) : null),
        ),
      } as unknown as AiFilesService,
      coins as unknown as CoinsService,
      {
        resolve: jest.fn(() => Promise.resolve({ aiFeatureCosts: DEFAULT_AI_FEATURE_COSTS })),
      } as unknown as PlatformSettingsService,
      attempts as unknown as QuizAttemptsRepository,
    );
  });

  it('charges the price of the requested type', async () => {
    const result = await controller.submitAiJob(user(OWNER), {
      type: 'quiz',
      subjectId: SUBJECT,
      fileIds: [PDF],
      questionCount: 10,
    });
    expect(result).toMatchObject({ type: 'quiz', coinCost: DEFAULT_AI_FEATURE_COSTS.quiz });
    expect(coins.spend).toHaveBeenCalledWith(
      expect.objectContaining({ feature: 'quiz', amount: DEFAULT_AI_FEATURE_COSTS.quiz }),
    );
    expect(jobsRepo.create).toHaveBeenCalledWith(
      expect.objectContaining({ type: 'quiz', fileIds: [PDF], audioKeys: [], questionCount: 10 }),
    );
  });

  it('adds the audio surcharge when a source is a recording', async () => {
    const result = await controller.submitAiJob(user(OWNER), {
      type: 'study_pack',
      subjectId: SUBJECT,
      fileIds: [AUDIO],
    });
    expect(result.coinCost).toBe(
      DEFAULT_AI_FEATURE_COSTS.study_pack + DEFAULT_AI_FEATURE_COSTS.audio_surcharge,
    );
    expect(jobsRepo.create).toHaveBeenCalledWith(expect.objectContaining({ audioKeys: [AUDIO] }));
  });

  it("reuses the sources of the caller's own earlier job", async () => {
    await controller.submitAiJob(user(OWNER), {
      type: 'quiz',
      subjectId: SUBJECT,
      sourceJobId: SOURCE_JOB,
    });
    expect(jobsRepo.create).toHaveBeenCalledWith(
      expect.objectContaining({ fileIds: [PDF], sourceJobId: SOURCE_JOB }),
    );
  });

  it("refuses to reuse another user's job and charges nothing", async () => {
    await expect(
      controller.submitAiJob(user(ATTACKER), {
        type: 'quiz',
        subjectId: SUBJECT,
        sourceJobId: SOURCE_JOB,
      }),
    ).rejects.toBeInstanceOf(NotFoundException);
    expect(jobsRepo.create).not.toHaveBeenCalled();
    expect(coins.spend).not.toHaveBeenCalled();
  });

  it("refuses another user's file", async () => {
    await expect(
      controller.submitAiJob(user(ATTACKER), { type: 'solve', subjectId: SUBJECT, fileIds: [PDF] }),
    ).rejects.toBeInstanceOf(ForbiddenException);
    expect(coins.spend).not.toHaveBeenCalled();
  });

  it('lets explain/solve work from a typed question alone', async () => {
    await controller.submitAiJob(user(OWNER), {
      type: 'explain',
      subjectId: SUBJECT,
      prompt: '  What is inertia?  ',
    });
    expect(jobsRepo.create).toHaveBeenCalledWith(
      expect.objectContaining({ type: 'explain', userNote: 'What is inertia?', fileIds: [] }),
    );
  });

  it('requires a file for quiz, exam and study pack', async () => {
    for (const type of ['quiz', 'exam_questions', 'study_pack'] as const) {
      await expect(
        controller.submitAiJob(user(OWNER), { type, subjectId: SUBJECT, prompt: 'hello' }),
      ).rejects.toBeInstanceOf(BadRequestException);
    }
    expect(coins.spend).not.toHaveBeenCalled();
  });

  it('hides quiz answers in the artifact list', async () => {
    const list = (await controller.getArtifacts(user(OWNER), SUBJECT)) as Array<{
      content: { questions: Array<Record<string, unknown>> };
    }>;
    expect(list[0]!.content.questions[0]).toEqual({
      question: 'q1',
      options: ['a', 'b', 'c', 'd'],
    });
  });

  it('grades a quiz attempt on the server and stores it', async () => {
    const result = await controller.submitQuizAttempt(user(OWNER), QUIZ_ID, {
      answers: [2, 1],
      durationSec: 30,
    });
    expect(result).toMatchObject({ attemptId: 'attempt-1', score: 1, total: 2, percent: 50 });
    expect(result.results[1]).toMatchObject({
      selectedIndex: 1,
      correctIndex: 0,
      isCorrect: false,
    });
    expect(attempts.create).toHaveBeenCalledWith(
      expect.objectContaining({ userId: OWNER, artifactId: QUIZ_ID, answers: [2, 1], score: 1 }),
    );
  });

  it("will not grade or list another user's quiz", async () => {
    await expect(
      controller.submitQuizAttempt(user(ATTACKER), QUIZ_ID, { answers: [0, 0] }),
    ).rejects.toBeInstanceOf(NotFoundException);
    await expect(controller.listQuizAttempts(user(ATTACKER), QUIZ_ID)).rejects.toBeInstanceOf(
      NotFoundException,
    );
    expect(attempts.create).not.toHaveBeenCalled();
  });
});

describe('AI file uploads', () => {
  const MB = 1024 * 1024;
  let store: jest.Mock;
  let controller: AiFilesController;

  beforeEach(() => {
    store = jest.fn(() => Promise.resolve('file-1'));
    controller = new AiFilesController(
      { store } as unknown as AiFilesService,
      {
        resolve: jest.fn(() => Promise.resolve({ audioMaxMb: 20 })),
      } as unknown as AiSettingsService,
    );
  });

  const file = (name: string, mimetype: string, size: number) => ({
    originalname: name,
    mimetype,
    size,
    buffer: Buffer.alloc(1),
  });

  it('rejects audio over the admin limit', async () => {
    const error = await controller
      .upload(user(OWNER), file('lesson.mp3', 'audio/mpeg', 21 * MB))
      .catch((e: unknown) => e);
    expect(error).toBeInstanceOf(HttpException);
    expect((error as HttpException).getStatus()).toBe(413);
    expect((error as HttpException).getResponse()).toMatchObject({ code: 'AUDIO_TOO_LARGE' });
    expect(store).not.toHaveBeenCalled();
  });

  it('accepts audio within the limit, recognised by extension', async () => {
    const result = await controller.upload(
      user(OWNER),
      file('lesson.m4a', 'application/octet-stream', 5 * MB),
    );
    expect(result).toMatchObject({ fileId: 'file-1', kind: 'audio', contentType: 'audio/mp4' });
    expect(store).toHaveBeenCalledWith(expect.objectContaining({ contentType: 'audio/mp4' }));
  });

  it('rejects oversized images and unsupported files', async () => {
    await expect(
      controller.upload(user(OWNER), file('a.jpg', 'image/jpeg', 13 * MB)),
    ).rejects.toBeInstanceOf(HttpException);
    await expect(
      controller.upload(user(OWNER), file('a.exe', 'application/x-msdownload', 10)),
    ).rejects.toBeInstanceOf(BadRequestException);
  });
});
