import { NotFoundException } from '@nestjs/common';
import { EventBus } from '@nestjs/cqrs';

import { PointsService } from '../../../src/modules/points/points.service';
import { ChaptersRepository } from '../../../src/modules/subjects/chapters.repository';
import { ChaptersService } from '../../../src/modules/subjects/chapters.service';
import { SubjectsRepository } from '../../../src/modules/subjects/subjects.repository';

describe('ChaptersService', () => {
  let service: ChaptersService;
  let chapters: jest.Mocked<ChaptersRepository>;
  let subjects: jest.Mocked<SubjectsRepository>;
  let points: jest.Mocked<PointsService>;
  let eventBus: jest.Mocked<EventBus>;

  const chapterDoc = (completed: boolean) => ({
    toObject: () => ({ _id: 'ch-1', subjectId: 'subj-1', title: 'Intro', completed }),
  });

  beforeEach(() => {
    chapters = {
      create: jest.fn(),
      findBySubject: jest.fn(),
      findById: jest.fn().mockResolvedValue({ _id: 'ch-1' }),
      updateById: jest.fn(),
      claimPoints: jest.fn(),
    } as unknown as jest.Mocked<ChaptersRepository>;
    subjects = {
      findActiveById: jest.fn().mockResolvedValue({ _id: 'subj-1' }),
    } as unknown as jest.Mocked<SubjectsRepository>;
    points = { award: jest.fn().mockResolvedValue(20) } as unknown as jest.Mocked<PointsService>;
    eventBus = { publish: jest.fn() } as unknown as jest.Mocked<EventBus>;
    service = new ChaptersService(chapters, subjects, points, eventBus);
  });

  it('awards chapter points the first time a chapter is completed', async () => {
    chapters.updateById.mockResolvedValue(chapterDoc(true) as never);
    chapters.claimPoints.mockResolvedValue(true);

    const result = await service.update('user-1', 'subj-1', 'ch-1', { completed: true });

    expect(chapters.claimPoints).toHaveBeenCalledWith('ch-1');
    expect(points.award).toHaveBeenCalledWith('user-1', 'chapter');
    expect(result).toMatchObject({ _id: 'ch-1', completed: true, pointsEarned: 20 });
    expect(eventBus.publish).toHaveBeenCalledTimes(1);
  });

  it('does not award again once points were claimed', async () => {
    chapters.updateById.mockResolvedValue(chapterDoc(true) as never);
    chapters.claimPoints.mockResolvedValue(false);

    const result = await service.update('user-1', 'subj-1', 'ch-1', { completed: true });

    expect(points.award).not.toHaveBeenCalled();
    expect(result).toMatchObject({ pointsEarned: 0 });
  });

  it('never awards points for un-ticking or renaming', async () => {
    chapters.updateById.mockResolvedValue(chapterDoc(false) as never);

    await service.update('user-1', 'subj-1', 'ch-1', { completed: false });
    await service.update('user-1', 'subj-1', 'ch-1', { title: 'Renamed' });

    expect(chapters.claimPoints).not.toHaveBeenCalled();
    expect(points.award).not.toHaveBeenCalled();
  });

  it("rejects reading, adding or updating chapters of another user's subject", async () => {
    subjects.findActiveById.mockResolvedValue(null);

    await expect(service.findAll('user-1', 'subj-2')).rejects.toBeInstanceOf(NotFoundException);
    await expect(service.create('user-1', 'subj-2', { title: 'x' })).rejects.toBeInstanceOf(
      NotFoundException,
    );
    await expect(
      service.update('user-1', 'subj-2', 'ch-1', { completed: true }),
    ).rejects.toBeInstanceOf(NotFoundException);
    expect(chapters.findBySubject).not.toHaveBeenCalled();
    expect(chapters.create).not.toHaveBeenCalled();
    expect(chapters.updateById).not.toHaveBeenCalled();
  });

  it('returns null for a chapter outside the subject', async () => {
    chapters.findById.mockResolvedValue(null);

    await expect(
      service.update('user-1', 'subj-1', 'ch-9', { completed: true }),
    ).resolves.toBeNull();
    expect(chapters.updateById).not.toHaveBeenCalled();
  });
});
