import type { ChildrenRepository } from '../../../src/modules/children/children.repository';
import type { NotificationJobsRepository } from '../../../src/modules/notifications/notification-jobs.repository';
import {
  ScheduleReminderService,
  scheduleReminderText,
} from '../../../src/modules/notifications/schedule-reminder.service';
import type { StudySchedulesRepository } from '../../../src/modules/study-schedules/study-schedules.repository';
import type { UsersRepository } from '../../../src/modules/users/users.repository';

describe('scheduleReminderText', () => {
  it('writes Arabic with the right plural forms', () => {
    const body = (minutes: number, entryType = 'study') =>
      scheduleReminderText({ locale: 'ar', entryType, minutes, title: 'رياضيات' }).body;
    expect(body(0)).toBe('جلسة المذاكرة تبدأ الآن');
    expect(body(1)).toBe('جلسة المذاكرة تبدأ بعد دقيقة');
    expect(body(2)).toBe('جلسة المذاكرة تبدأ بعد دقيقتين');
    expect(body(5)).toBe('جلسة المذاكرة تبدأ بعد 5 دقائق');
    expect(body(15)).toBe('جلسة المذاكرة تبدأ بعد 15 دقيقة');
    expect(body(10, 'lesson')).toBe('الدرس يبدأ بعد 10 دقائق');
  });

  it('falls back to English', () => {
    const t = scheduleReminderText({
      locale: 'en-US',
      entryType: 'lesson',
      minutes: 1,
      title: 'Math',
    });
    expect(t.body).toBe('Lesson starts in 1 minute');
    expect(
      scheduleReminderText({ locale: undefined, entryType: null, minutes: 15, title: 'x' }).body,
    ).toBe('Study session starts in 15 minutes');
  });

  it('adds the child name to the title', () => {
    expect(
      scheduleReminderText({
        locale: 'ar',
        entryType: 'study',
        minutes: 5,
        title: 'علوم',
        childName: 'سارة',
      }).title,
    ).toBe('علوم – سارة');
  });
});

describe('ScheduleReminderService.sync', () => {
  const NOW = new Date('2026-06-01T12:00:00Z'); // Monday 15:00 Cairo
  let jobs: { cancelByRef: jest.Mock; create: jest.Mock };
  let schedules: { findById: jest.Mock };
  let users: { findActiveById: jest.Mock };
  let children: { namesByIds: jest.Mock };
  let service: ScheduleReminderService;

  const schedule = (over: Record<string, unknown> = {}) => ({
    userId: { toString: () => 'user-1' },
    title: 'Math',
    startAt: new Date('2026-05-25T15:00:00Z'), // Mondays 18:00 Cairo
    daysOfWeek: [1, 3],
    reminderEnabled: true,
    reminderMinutesBefore: 15,
    isActive: true,
    entryType: 'study',
    childId: null,
    ...over,
  });

  beforeEach(() => {
    jest.useFakeTimers({ now: NOW });
    jobs = { cancelByRef: jest.fn().mockResolvedValue(undefined), create: jest.fn() };
    schedules = { findById: jest.fn().mockResolvedValue(schedule()) };
    users = {
      findActiveById: jest
        .fn()
        .mockResolvedValue({ settings: { timezone: 'Africa/Cairo', locale: 'ar' } }),
    };
    children = { namesByIds: jest.fn().mockResolvedValue(new Map([['child-1', 'سارة']])) };
    service = new ScheduleReminderService(
      jobs as unknown as NotificationJobsRepository,
      schedules as unknown as StudySchedulesRepository,
      users as unknown as UsersRepository,
      children as unknown as ChildrenRepository,
    );
  });

  afterEach(() => jest.useRealTimers());

  it('plans the next session, not only the first one', async () => {
    const at = await service.sync('sched-1');
    // Today's 18:00 session is still ahead: remind at 17:45 Cairo.
    expect(at?.toISOString()).toBe('2026-06-01T14:45:00.000Z');
    expect(jobs.cancelByRef).toHaveBeenCalledWith('study_schedule', 'sched-1');
    expect(jobs.create).toHaveBeenCalledWith(
      expect.objectContaining({
        refId: 'sched-1',
        title: 'Math',
        body: 'جلسة المذاكرة تبدأ بعد 15 دقيقة',
      }),
    );
  });

  it('rolls forward past a reminder that was just queued', async () => {
    const at = await service.sync('sched-1', new Date('2026-06-01T14:45:00Z'));
    // Next is Wednesday 18:00 Cairo.
    expect(at?.toISOString()).toBe('2026-06-03T14:45:00.000Z');
  });

  it('skips a session whose reminder time has passed', async () => {
    jest.setSystemTime(new Date('2026-06-01T14:50:00Z')); // 17:50, reminder was 17:45
    const at = await service.sync('sched-1');
    expect(at?.toISOString()).toBe('2026-06-03T14:45:00.000Z');
  });

  it('names the child and uses the lesson wording', async () => {
    schedules.findById.mockResolvedValue(
      schedule({ childId: { toString: () => 'child-1' }, entryType: 'lesson' }),
    );
    await service.sync('sched-1');
    expect(jobs.create).toHaveBeenCalledWith(
      expect.objectContaining({ title: 'Math – سارة', body: 'الدرس يبدأ بعد 15 دقيقة' }),
    );
  });

  it('only cancels for a stopped or silenced schedule', async () => {
    schedules.findById.mockResolvedValue(schedule({ isActive: false }));
    expect(await service.sync('sched-1')).toBeNull();
    schedules.findById.mockResolvedValue(schedule({ reminderEnabled: false }));
    expect(await service.sync('sched-1')).toBeNull();
    schedules.findById.mockResolvedValue(null);
    expect(await service.sync('sched-1')).toBeNull();
    expect(jobs.cancelByRef).toHaveBeenCalledTimes(3);
    expect(jobs.create).not.toHaveBeenCalled();
  });
});

describe('ScheduleReminderService.planMissing', () => {
  it('plans only schedules without a pending reminder', async () => {
    const jobs = {
      pendingRefIds: jest.fn().mockResolvedValue(new Set(['a'])),
      cancelByRef: jest.fn().mockResolvedValue(undefined),
      create: jest.fn(),
    };
    const schedules = {
      activeReminderIds: jest.fn().mockResolvedValue(['a', 'b']),
      findById: jest.fn().mockResolvedValue({
        userId: { toString: () => 'user-1' },
        title: 'Math',
        startAt: new Date(Date.now() + 86_400_000),
        daysOfWeek: [0, 1, 2, 3, 4, 5, 6],
        reminderEnabled: true,
        reminderMinutesBefore: 10,
        isActive: true,
        entryType: 'study',
        childId: null,
      }),
    };
    const users = { findActiveById: jest.fn().mockResolvedValue({ settings: {} }) };
    const service = new ScheduleReminderService(
      jobs as unknown as NotificationJobsRepository,
      schedules as unknown as StudySchedulesRepository,
      users as unknown as UsersRepository,
      { namesByIds: jest.fn() } as unknown as ChildrenRepository,
    );

    expect(await service.planMissing()).toBe(1);
    expect(schedules.findById).toHaveBeenCalledTimes(1);
    expect(schedules.findById).toHaveBeenCalledWith('b');
  });

  it('treats a duplicate pending reminder as already planned', async () => {
    const jobs = {
      cancelByRef: jest.fn().mockResolvedValue(undefined),
      create: jest.fn().mockRejectedValue(Object.assign(new Error('dup'), { code: 11000 })),
    };
    const service = new ScheduleReminderService(
      jobs as unknown as NotificationJobsRepository,
      {
        findById: jest.fn().mockResolvedValue({
          userId: { toString: () => 'user-1' },
          title: 'Math',
          startAt: new Date(Date.now() + 86_400_000),
          daysOfWeek: [1],
          reminderEnabled: true,
          reminderMinutesBefore: 10,
          isActive: true,
        }),
      } as unknown as StudySchedulesRepository,
      {
        findActiveById: jest.fn().mockResolvedValue({ settings: {} }),
      } as unknown as UsersRepository,
      { namesByIds: jest.fn() } as unknown as ChildrenRepository,
    );
    await expect(service.sync('x')).resolves.toBeNull();
  });
});
