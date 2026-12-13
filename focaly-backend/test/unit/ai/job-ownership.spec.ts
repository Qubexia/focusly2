import { ForbiddenException, HttpException, HttpStatus, NotFoundException } from '@nestjs/common';

import type { CurrentUserPayload } from '../../../src/common/decorators/current-user.decorator';
import { AiArtifactsRepository } from '../../../src/modules/ai/ai-artifacts.repository';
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
const JOB_ID = 'cccccccccccccccccccccccc';

const user = (id: string): CurrentUserPayload =>
  ({ id, email: 'x@example.com', role: 'user' }) as CurrentUserPayload;

describe('AI job ownership', () => {
  let jobsRepo: {
    findByIdAndUser: jest.Mock;
    create: jest.Mock;
    deleteById: jest.Mock;
    updateStatus: jest.Mock;
    setCoinTx: jest.Mock;
  };
  let filesService: { info: jest.Mock };
  let coins: { spend: jest.Mock; refundSpend: jest.Mock };
  let worker: { enqueueJob: jest.Mock };
  let controller: AiController;

  beforeEach(() => {
    // Mirrors a userId-scoped query: only the owner ever gets the document.
    jobsRepo = {
      findByIdAndUser: jest.fn((id: string, userId: string) =>
        Promise.resolve(userId === OWNER ? { _id: id, userId: OWNER } : null),
      ),
      create: jest.fn(() => Promise.resolve({ _id: 'job-1' })),
      deleteById: jest.fn(() => Promise.resolve(undefined)),
      updateStatus: jest.fn(() => Promise.resolve(null)),
      setCoinTx: jest.fn(() => Promise.resolve(undefined)),
    };
    coins = {
      spend: jest.fn(() => Promise.resolve({ applied: true, balance: 15, transactionId: 'ct-1' })),
      refundSpend: jest.fn(() => Promise.resolve(null)),
    };
    worker = { enqueueJob: jest.fn(() => Promise.resolve(undefined)) };
    filesService = {
      info: jest.fn((_fileId: string, userId: string) =>
        Promise.resolve(userId === OWNER ? { contentType: 'application/pdf', length: 1000 } : null),
      ),
    };

    controller = new AiController(
      jobsRepo as unknown as AiJobsRepository,
      {} as AiArtifactsRepository,
      {
        check: jest.fn(() => Promise.resolve({ allowed: true })),
        increment: jest.fn(() => Promise.resolve(undefined)),
      } as unknown as AiRateLimiterService,
      worker as unknown as AiWorkerService,
      {
        resolve: jest.fn(() => Promise.resolve({ enabled: true, apiKey: 'sk-test' })),
      } as unknown as AiSettingsService,
      filesService as unknown as AiFilesService,
      coins as unknown as CoinsService,
      {
        resolve: jest.fn(() => Promise.resolve({ aiFeatureCosts: DEFAULT_AI_FEATURE_COSTS })),
      } as unknown as PlatformSettingsService,
      { deleteByJob: jest.fn() } as unknown as QuizAttemptsRepository,
    );
  });

  it("does not return another user's job", async () => {
    await expect(controller.getJob(user(ATTACKER), JOB_ID)).rejects.toBeInstanceOf(
      NotFoundException,
    );
  });

  it("returns the owner's own job", async () => {
    await expect(controller.getJob(user(OWNER), JOB_ID)).resolves.toMatchObject({ userId: OWNER });
  });

  it("refuses a job that references another user's S3 image key", async () => {
    await expect(
      controller.submitJob(user(ATTACKER), {
        subjectId: 'subject-1',
        imageKeys: [`uploads/${OWNER}/ai-notes-image/secret.png`],
      }),
    ).rejects.toBeInstanceOf(ForbiddenException);
    expect(jobsRepo.create).not.toHaveBeenCalled();
  });

  it("refuses a job that references another user's uploaded PDF", async () => {
    await expect(
      controller.submitJob(user(ATTACKER), {
        subjectId: 'subject-1',
        pdfKeys: ['64b7f0c2c1a2b3d4e5f60718'],
      }),
    ).rejects.toBeInstanceOf(ForbiddenException);
    expect(jobsRepo.create).not.toHaveBeenCalled();
  });

  it('accepts a job that only references the caller own files', async () => {
    await controller.submitJob(user(OWNER), {
      subjectId: 'subject-1',
      imageKeys: [`uploads/${OWNER}/ai-notes-image/mine.png`],
      pdfKeys: ['64b7f0c2c1a2b3d4e5f60718'],
    });

    expect(jobsRepo.create).toHaveBeenCalledTimes(1);
  });
});

describe('AI job charging', () => {
  const OWNER_PDF = '64b7f0c2c1a2b3d4e5f60718';
  let jobsRepo: {
    create: jest.Mock;
    deleteById: jest.Mock;
    updateStatus: jest.Mock;
    setCoinTx: jest.Mock;
  };
  let coins: { spend: jest.Mock; refundSpend: jest.Mock };
  let worker: { enqueueJob: jest.Mock };
  let limiter: { check: jest.Mock; increment: jest.Mock };
  let controller: AiController;

  beforeEach(() => {
    jobsRepo = {
      create: jest.fn(() => Promise.resolve({ _id: 'job-1' })),
      deleteById: jest.fn(() => Promise.resolve(undefined)),
      updateStatus: jest.fn(() => Promise.resolve(null)),
      setCoinTx: jest.fn(() => Promise.resolve(undefined)),
    };
    coins = {
      spend: jest.fn(() => Promise.resolve({ applied: true, balance: 15, transactionId: 'ct-1' })),
      refundSpend: jest.fn(() => Promise.resolve(null)),
    };
    worker = { enqueueJob: jest.fn(() => Promise.resolve(undefined)) };
    limiter = {
      check: jest.fn(() => Promise.resolve({ allowed: true })),
      increment: jest.fn(() => Promise.resolve(undefined)),
    };

    controller = new AiController(
      jobsRepo as unknown as AiJobsRepository,
      {} as AiArtifactsRepository,
      limiter as unknown as AiRateLimiterService,
      worker as unknown as AiWorkerService,
      {
        resolve: jest.fn(() => Promise.resolve({ enabled: true, apiKey: 'sk-test' })),
      } as unknown as AiSettingsService,
      {
        info: jest.fn(() => Promise.resolve({ contentType: 'application/pdf', length: 1000 })),
      } as unknown as AiFilesService,
      coins as unknown as CoinsService,
      {
        resolve: jest.fn(() =>
          Promise.resolve({ aiFeatureCosts: { ...DEFAULT_AI_FEATURE_COSTS, study_pack: 7 } }),
        ),
      } as unknown as PlatformSettingsService,
      { deleteByJob: jest.fn() } as unknown as QuizAttemptsRepository,
    );
  });

  const submit = () =>
    controller.submitJob(user(OWNER), { subjectId: 'subject-1', pdfKeys: [OWNER_PDF] });

  it('charges the admin-set price, keyed on the job, then queues it', async () => {
    const result = await submit();

    expect(coins.spend).toHaveBeenCalledWith({
      userId: OWNER,
      feature: 'study_pack',
      amount: 7,
      refId: 'job-1',
      idempotencyKey: 'ai:job-1',
    });
    expect(jobsRepo.create).toHaveBeenCalledWith(expect.objectContaining({ coinCost: 7 }));
    expect(worker.enqueueJob).toHaveBeenCalledTimes(1);
    expect(result).toEqual({
      jobId: 'job-1',
      type: 'study_pack',
      status: 'queued',
      coinCost: 7,
      balance: 15,
    });
  });

  it('drops the job and queues nothing when the user cannot pay', async () => {
    coins.spend.mockRejectedValue(
      new HttpException({ code: 'INSUFFICIENT_COINS' }, HttpStatus.PAYMENT_REQUIRED),
    );

    await expect(submit()).rejects.toBeInstanceOf(HttpException);

    expect(jobsRepo.deleteById).toHaveBeenCalledWith('job-1');
    expect(worker.enqueueJob).not.toHaveBeenCalled();
    expect(limiter.increment).not.toHaveBeenCalled();
  });

  it('refunds and fails the job when it cannot be queued', async () => {
    worker.enqueueJob.mockRejectedValue(new Error('redis down'));

    await expect(submit()).rejects.toThrow('redis down');

    expect(coins.refundSpend).toHaveBeenCalledWith('ai:job-1', 'Job could not be queued');
    expect(jobsRepo.updateStatus).toHaveBeenCalledWith(
      'job-1',
      'failed',
      expect.objectContaining({ failureReason: 'Could not queue the job.' }),
    );
  });

  it('charges nothing when the hourly abuse cap is hit', async () => {
    limiter.check.mockResolvedValue({ allowed: false, retryAfterMs: 1000 });

    await expect(submit()).rejects.toBeInstanceOf(HttpException);

    expect(coins.spend).not.toHaveBeenCalled();
    expect(jobsRepo.create).not.toHaveBeenCalled();
  });
});
