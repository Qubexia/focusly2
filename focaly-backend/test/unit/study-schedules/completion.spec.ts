import { NotFoundException } from '@nestjs/common';
import { EventBus } from '@nestjs/cqrs';

import type { ChildrenRepository } from '../../../src/modules/children/children.repository';
import { PointsService } from '../../../src/modules/points/points.service';
import { StudySchedulesRepository } from '../../../src/modules/study-schedules/study-schedules.repository';
import { StudySchedulesService } from '../../../src/modules/study-schedules/study-schedules.service';
import { SubjectsRepository } from '../../../src/modules/subjects/subjects.repository';

describe('StudySchedulesService completions', () => {
  let service: StudySchedulesService;
  let repo: jest.Mocked<StudySchedulesRepository>;
  let eventBus: jest.Mocked<EventBus>;
  let subjects: jest.Mocked<SubjectsRepository>;
  let points: jest.Mocked<PointsService>;

  const ownedSchedule = { _id: 'sched-1', userId: { toString: () => 'user-1' } };

  beforeEach(() => {
    repo = {
      findById: jest.fn(),
      upsertCompletion: jest.fn(),
      findCompletionsByUserInRange: jest.fn(),
      deleteCompletionsBySchedule: jest.fn(),
      create: jest.fn(),
    } as unknown as jest.Mocked<StudySchedulesRepository>;
    eventBus = { publish: jest.fn() } as unknown as jest.Mocked<EventBus>;
    subjects = { findActiveById: jest.fn() } as unknown as jest.Mocked<SubjectsRepository>;
    points = { award: jest.fn().mockResolvedValue(10) } as unknown as jest.Mocked<PointsService>;
    const children = { findOwned: jest.fn() } as unknown as ChildrenRepository;
    service = new StudySchedulesService(repo, eventBus, subjects, points, children);
  });

  describe('complete', () => {
    it("records a child's session without points or streak for the parent", async () => {
      repo.findById.mockResolvedValue({ ...ownedSchedule, childId: 'child-1' } as never);
      repo.upsertCompletion.mockResolvedValue(true);

      const result = await service.complete('user-1', 'sched-1', '2026-06-20');

      expect(repo.upsertCompletion).toHaveBeenCalledWith('user-1', 'sched-1', '2026-06-20');
      expect(result.pointsEarned).toBe(0);
      expect(points.award).not.toHaveBeenCalled();
      expect(eventBus.publish).not.toHaveBeenCalled();
    });

    it('upserts a completion for an owned schedule and awards session points', async () => {
      repo.findById.mockResolvedValue(ownedSchedule as never);
      repo.upsertCompletion.mockResolvedValue(true);

      const result = await service.complete('user-1', 'sched-1', '2026-06-20');

      expect(repo.upsertCompletion).toHaveBeenCalledWith('user-1', 'sched-1', '2026-06-20');
      expect(points.award).toHaveBeenCalledWith('user-1', 'session');
      expect(result).toEqual({ scheduleId: 'sched-1', date: '2026-06-20', pointsEarned: 10 });
    });

    it('awards nothing when the day was already completed', async () => {
      repo.findById.mockResolvedValue(ownedSchedule as never);
      repo.upsertCompletion.mockResolvedValue(false);

      const result = await service.complete('user-1', 'sched-1', '2026-06-20');

      expect(points.award).not.toHaveBeenCalled();
      expect(result.pointsEarned).toBe(0);
    });

    it("rejects completing another user's schedule", async () => {
      repo.findById.mockResolvedValue({
        _id: 'sched-1',
        userId: { toString: () => 'user-2' },
      } as never);

      await expect(service.complete('user-1', 'sched-1', '2026-06-20')).rejects.toBeInstanceOf(
        NotFoundException,
      );
      expect(repo.upsertCompletion).not.toHaveBeenCalled();
      expect(points.award).not.toHaveBeenCalled();
    });
  });

  describe('create', () => {
    it("refuses to schedule another user's subject", async () => {
      subjects.findActiveById.mockResolvedValue(null);

      await expect(
        service.create('user-1', 'subj-x', {
          title: 'Study',
          startAt: '2026-06-20T10:00:00.000Z',
          daysOfWeek: [1],
        }),
      ).rejects.toBeInstanceOf(NotFoundException);
      expect(subjects.findActiveById).toHaveBeenCalledWith('user-1', 'subj-x');
      expect(repo.create).not.toHaveBeenCalled();
    });
  });

  describe('listCompletions', () => {
    it('maps completion documents to {scheduleId, date}', async () => {
      repo.findCompletionsByUserInRange.mockResolvedValue([
        { scheduleId: 'sched-1', date: '2026-06-20' },
        { scheduleId: 'sched-2', date: '2026-06-21' },
      ] as never);

      const result = await service.listCompletions('user-1', '2026-06-14', '2026-06-28');

      expect(result).toEqual([
        { scheduleId: 'sched-1', date: '2026-06-20' },
        { scheduleId: 'sched-2', date: '2026-06-21' },
      ]);
    });
  });
});
