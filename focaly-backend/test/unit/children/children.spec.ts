import { NotFoundException } from '@nestjs/common';
import type { EventBus } from '@nestjs/cqrs';

import type { ChildrenRepository } from '../../../src/modules/children/children.repository';
import { ChildrenService } from '../../../src/modules/children/children.service';
import type { StudySchedulesRepository } from '../../../src/modules/study-schedules/study-schedules.repository';
import type { SubjectsRepository } from '../../../src/modules/subjects/subjects.repository';
import type { UsersRepository } from '../../../src/modules/users/users.repository';
import { ScheduleChangedEvent } from '../../../src/shared/events/schedule-changed.event';

describe('ChildrenService', () => {
  let children: Record<string, jest.Mock>;
  let subjects: Record<string, jest.Mock>;
  let schedules: {
    deactivateByChild: jest.Mock;
    findActiveByUserInRange: jest.Mock;
    completionsForSchedules: jest.Mock;
  };
  let users: Record<string, jest.Mock>;
  let eventBus: { publish: jest.Mock };
  let service: ChildrenService;

  const child = { _id: 'child-1', parentUserId: 'parent-1', name: 'Sara' };

  beforeEach(() => {
    children = {
      findOwned: jest.fn((parent: string, id: string) =>
        Promise.resolve(parent === 'parent-1' && id === 'child-1' ? child : null),
      ),
      updateById: jest.fn().mockResolvedValue(child),
      create: jest.fn(),
    };
    subjects = {
      archiveByChild: jest.fn().mockResolvedValue(['subj-1']),
      findAllByUser: jest.fn().mockResolvedValue([]),
    };
    schedules = {
      deactivateByChild: jest.fn().mockResolvedValue(['s-1', 's-2']),
      findActiveByUserInRange: jest.fn().mockResolvedValue([]),
      completionsForSchedules: jest.fn().mockResolvedValue([]),
    };
    users = {
      findActiveById: jest.fn().mockResolvedValue({ settings: { timezone: 'Africa/Cairo' } }),
    };
    eventBus = { publish: jest.fn() };
    service = new ChildrenService(
      children as unknown as ChildrenRepository,
      subjects as unknown as SubjectsRepository,
      schedules as unknown as StudySchedulesRepository,
      users as unknown as UsersRepository,
      eventBus as unknown as EventBus,
    );
  });

  it("hides another parent's child", async () => {
    await expect(service.findOne('parent-2', 'child-1')).rejects.toBeInstanceOf(NotFoundException);
    await expect(service.update('parent-2', 'child-1', { name: 'x' })).rejects.toBeInstanceOf(
      NotFoundException,
    );
    await expect(service.remove('parent-2', 'child-1')).rejects.toBeInstanceOf(NotFoundException);
    await expect(service.overview('parent-2', 'child-1')).rejects.toBeInstanceOf(NotFoundException);
    expect(children.updateById).not.toHaveBeenCalled();
    expect(schedules.deactivateByChild).not.toHaveBeenCalled();
  });

  it('trims the name and empties a blank grade', async () => {
    await service.create('parent-1', { name: '  Sara ', grade: '  ' });
    expect(children.create).toHaveBeenCalledWith(
      expect.objectContaining({ parentUserId: 'parent-1', name: 'Sara', grade: null }),
    );
  });

  it('archives subjects and stops sessions so reminders are cancelled', async () => {
    await service.remove('parent-1', 'child-1');
    expect(children.updateById).toHaveBeenCalledWith('child-1', { $set: { isArchived: true } });
    expect(subjects.archiveByChild).toHaveBeenCalledWith('parent-1', 'child-1');
    expect(schedules.deactivateByChild).toHaveBeenCalledWith('parent-1', 'child-1');
    expect(eventBus.publish).toHaveBeenCalledTimes(2);
    expect(eventBus.publish).toHaveBeenCalledWith(
      new ScheduleChangedEvent('parent-1', 's-1', 'updated'),
    );
  });

  describe('overview adherence', () => {
    // Wednesday 2026-06-10 19:00 Cairo.
    const now = new Date('2026-06-10T16:00:00Z');
    // Mondays and Wednesdays 18:00 Cairo since 2026-06-01; Wednesday 20:00 lesson.
    const study = { _id: 'study', startAt: new Date('2026-06-01T15:00:00Z'), daysOfWeek: [1, 3] };
    const lesson = { _id: 'lesson', startAt: new Date('2026-06-03T17:00:00Z'), daysOfWeek: [3] };

    it('counts due sessions of the last 7 days and the ones kept', async () => {
      schedules.findActiveByUserInRange.mockResolvedValue([study, lesson]);
      schedules.completionsForSchedules.mockResolvedValue([
        { scheduleId: 'study', date: '2026-06-08' },
        { scheduleId: 'study', date: '2026-06-10' },
      ]);

      const result = await service.overview('parent-1', 'child-1', now);

      // Window 06-04..06-10: Mon 06-08 study, Wed 06-10 study (18:00, due).
      // The 20:00 lesson today is not due yet and not done, so it doesn't count.
      expect(result.adherence.expected).toBe(2);
      expect(result.adherence.completed).toBe(2);
      expect(result.adherence.percent).toBe(100);
      expect(result.adherence.days).toHaveLength(7);
      expect(result.adherence.days[0]?.date).toBe('2026-06-04');
      expect(result.today).toEqual({ date: '2026-06-10', doneScheduleIds: ['study'] });
      expect(schedules.completionsForSchedules).toHaveBeenCalledWith(
        ['study', 'lesson'],
        '2026-06-04',
        '2026-06-10',
      );
      expect(subjects.findAllByUser).toHaveBeenCalledWith('parent-1', false, 'all', 'child-1');
    });

    it('reports missed sessions and no percent without any', async () => {
      schedules.findActiveByUserInRange.mockResolvedValue([study]);
      const missed = await service.overview('parent-1', 'child-1', now);
      expect(missed.adherence).toMatchObject({ expected: 2, completed: 0, percent: 0 });

      schedules.findActiveByUserInRange.mockResolvedValue([]);
      const empty = await service.overview('parent-1', 'child-1', now);
      expect(empty.adherence).toMatchObject({ expected: 0, completed: 0, percent: null });
    });
  });
});
