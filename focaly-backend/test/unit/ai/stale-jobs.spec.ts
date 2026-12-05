import { AiJobsRepository } from '../../../src/modules/ai/ai-jobs.repository';
import { AiStaleJobsService } from '../../../src/modules/ai/ai-stale-jobs.service';
import { CoinsService } from '../../../src/modules/coins/coins.service';

describe('Stale AI job sweep', () => {
  const NOW = new Date('2026-12-03T12:00:00Z');
  let findStale: jest.Mock;
  let failIfUnfinished: jest.Mock;
  let refundSpend: jest.Mock;
  let service: AiStaleJobsService;

  beforeEach(() => {
    findStale = jest.fn(() => Promise.resolve([{ _id: 'job-1' }, { _id: 'job-2' }]));
    failIfUnfinished = jest.fn((id: string) => Promise.resolve({ _id: id }));
    refundSpend = jest.fn(() => Promise.resolve(null));
    service = new AiStaleJobsService(
      { findStale, failIfUnfinished } as unknown as AiJobsRepository,
      { refundSpend } as unknown as CoinsService,
    );
  });

  it('only looks at jobs older than 30 minutes', async () => {
    await service.sweep(NOW);
    const [cutoff] = findStale.mock.calls[0] as [Date, number];
    expect(cutoff.toISOString()).toBe('2026-12-03T11:30:00.000Z');
  });

  it('fails and refunds every stuck job', async () => {
    await expect(service.sweep(NOW)).resolves.toBe(2);
    expect(refundSpend).toHaveBeenCalledWith('ai:job-1', 'Job timed out');
    expect(refundSpend).toHaveBeenCalledWith('ai:job-2', 'Job timed out');
  });

  it('does not refund a job the worker finished in the meantime', async () => {
    failIfUnfinished.mockImplementation((id: string) =>
      Promise.resolve(id === 'job-1' ? null : { _id: id }),
    );

    await expect(service.sweep(NOW)).resolves.toBe(1);
    expect(refundSpend).not.toHaveBeenCalledWith('ai:job-1', expect.anything());
  });

  it('keeps going when one job errors', async () => {
    failIfUnfinished.mockImplementationOnce(() => Promise.reject(new Error('db blip')));

    await expect(service.sweep(NOW)).resolves.toBe(1);
    expect(refundSpend).toHaveBeenCalledWith('ai:job-2', 'Job timed out');
  });
});
