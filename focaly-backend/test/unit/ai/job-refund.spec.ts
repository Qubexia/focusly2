import { ConfigService } from '@nestjs/config';
import { EventBus } from '@nestjs/cqrs';

import { AiArtifactsRepository } from '../../../src/modules/ai/ai-artifacts.repository';
import { AiFilesService } from '../../../src/modules/ai/ai-files.service';
import { AiJobsRepository } from '../../../src/modules/ai/ai-jobs.repository';
import { AiSettingsService } from '../../../src/modules/ai/ai-settings.service';
import { AiWorker } from '../../../src/modules/ai/workers/ai.worker';
import { CoinsService } from '../../../src/modules/coins/coins.service';

const USER = 'aaaaaaaaaaaaaaaaaaaaaaaa';

/** A student is never charged for a study pack they did not get. */
describe('AI job refunds', () => {
  let jobsRepo: { updateStatus: jest.Mock; findByIdAndUser: jest.Mock };
  let refundSpend: jest.Mock;
  let worker: AiWorker;

  beforeEach(() => {
    jobsRepo = {
      updateStatus: jest.fn(() => Promise.resolve(null)),
      findByIdAndUser: jest.fn(() => Promise.resolve(null)),
    };
    refundSpend = jest.fn(() => Promise.resolve(null));

    worker = new AiWorker(
      jobsRepo as unknown as AiJobsRepository,
      {} as AiArtifactsRepository,
      {} as AiFilesService,
      { publish: jest.fn() } as unknown as EventBus,
      { get: jest.fn() } as unknown as ConfigService,
      {
        resolve: jest.fn(() => Promise.resolve({ enabled: false })),
      } as unknown as AiSettingsService,
      { refundSpend } as unknown as CoinsService,
    );
  });

  it('refunds when the job fails', async () => {
    // The job record cannot be found → the worker throws inside its try.
    await worker.runJob({ jobId: 'job-1', userId: USER, subjectId: 'subject-1' });

    expect(jobsRepo.updateStatus).toHaveBeenCalledWith('job-1', 'failed', expect.any(Object));
    expect(refundSpend).toHaveBeenCalledWith('ai:job-1', expect.any(String));
  });

  it('refunds when the job has no subject and so generates nothing', async () => {
    await worker.runJob({ jobId: 'job-2', userId: USER, subjectId: null });

    expect(refundSpend).toHaveBeenCalledWith('ai:job-2', expect.any(String));
  });

  it('still marks the job failed when the refund itself errors', async () => {
    refundSpend.mockRejectedValue(new Error('db down'));

    await expect(
      worker.runJob({ jobId: 'job-3', userId: USER, subjectId: 'subject-1' }),
    ).resolves.toBeUndefined();
    expect(jobsRepo.updateStatus).toHaveBeenCalledWith('job-3', 'failed', expect.any(Object));
  });
});
