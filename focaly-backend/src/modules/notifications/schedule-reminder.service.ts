import { Injectable, Logger } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';

import { ChildrenRepository } from '../children/children.repository';
import { nextOccurrenceStart } from '../study-schedules/schedule-occurrences';
import { StudySchedulesRepository } from '../study-schedules/study-schedules.repository';
import { UsersRepository } from '../users/users.repository';

import { NotificationJobsRepository } from './notification-jobs.repository';

export const SCHEDULE_REF_TYPE = 'study_schedule';

export interface ReminderTextInput {
  locale: string | null | undefined;
  entryType: string | null | undefined;
  minutes: number;
  title: string;
  childName?: string | null;
}

/** Title and body of a schedule reminder in the user's language. */
export function scheduleReminderText(input: ReminderTextInput): { title: string; body: string } {
  const arabic = (input.locale ?? '').toLowerCase().startsWith('ar');
  const lesson = input.entryType === 'lesson';
  const n = Math.max(0, Math.round(input.minutes));
  const title = input.childName ? `${input.title} – ${input.childName}` : input.title;

  if (arabic) {
    const subject = lesson ? 'الدرس يبدأ' : 'جلسة المذاكرة تبدأ';
    let when: string;
    if (n === 0) when = 'الآن';
    else if (n === 1) when = 'بعد دقيقة';
    else if (n === 2) when = 'بعد دقيقتين';
    else if (n <= 10) when = `بعد ${n} دقائق`;
    else when = `بعد ${n} دقيقة`;
    return { title, body: `${subject} ${when}` };
  }

  const subject = lesson ? 'Lesson starts' : 'Study session starts';
  const when = n === 0 ? 'now' : `in ${n} ${n === 1 ? 'minute' : 'minutes'}`;
  return { title, body: `${subject} ${when}` };
}

/**
 * Keeps exactly one pending reminder per study schedule: the one for its next
 * session. Schedules repeat weekly, so once a reminder is handed to the queue
 * the next one is planned straight away.
 */
@Injectable()
export class ScheduleReminderService {
  private readonly logger = new Logger(ScheduleReminderService.name);

  constructor(
    private readonly jobsRepo: NotificationJobsRepository,
    private readonly schedulesRepo: StudySchedulesRepository,
    private readonly usersRepo: UsersRepository,
    private readonly childrenRepo: ChildrenRepository,
  ) {}

  /**
   * Replaces the pending reminder of `scheduleId`. The new one fires strictly
   * after `notBefore` (default: now), so rolling forward from a reminder that
   * was just queued picks the following session instead of the same one.
   */
  async sync(scheduleId: string, notBefore?: Date): Promise<Date | null> {
    await this.jobsRepo.cancelByRef(SCHEDULE_REF_TYPE, scheduleId);

    const schedule = await this.schedulesRepo.findById(scheduleId);
    if (!schedule || !schedule.isActive || !schedule.reminderEnabled) return null;

    const userId = schedule.userId.toString();
    const user = await this.usersRepo.findActiveById(userId);
    if (!user) return null;

    const minutes = schedule.reminderMinutesBefore ?? 0;
    const now = new Date();
    const floor = notBefore && notBefore > now ? notBefore : now;
    const nextStart = nextOccurrenceStart(
      { startAt: schedule.startAt, daysOfWeek: schedule.daysOfWeek ?? [] },
      new Date(floor.getTime() + minutes * 60_000),
      user.settings?.timezone ?? 'UTC',
    );
    if (!nextStart) return null;

    let childName: string | null = null;
    if (schedule.childId) {
      const names = await this.childrenRepo.namesByIds([schedule.childId.toString()]);
      childName = names.get(schedule.childId.toString()) ?? null;
    }

    const { title, body } = scheduleReminderText({
      locale: user.settings?.locale,
      entryType: schedule.entryType,
      minutes,
      title: schedule.title,
      childName,
    });

    const remindAt = new Date(nextStart.getTime() - minutes * 60_000);
    try {
      await this.jobsRepo.create({
        userId,
        refType: SCHEDULE_REF_TYPE,
        refId: scheduleId,
        category: 'reminder',
        scheduledAt: remindAt,
        title,
        body,
      });
    } catch (err: unknown) {
      // Another process planned the same reminder at the same moment.
      if ((err as { code?: number }).code === 11000) return null;
      throw err;
    }
    this.logger.log(`Schedule reminder for ${scheduleId} at ${remindAt.toISOString()}`);
    return remindAt;
  }

  /**
   * Plans a reminder for every active schedule that has none: schedules saved
   * before reminders repeated, and any roll-forward that failed.
   */
  @Cron(CronExpression.EVERY_HOUR)
  async planMissing(): Promise<number> {
    const [ids, pending] = await Promise.all([
      this.schedulesRepo.activeReminderIds(),
      this.jobsRepo.pendingRefIds(SCHEDULE_REF_TYPE),
    ]);
    let planned = 0;
    for (const id of ids) {
      if (pending.has(id)) continue;
      try {
        if (await this.sync(id)) planned += 1;
      } catch (err: unknown) {
        const msg = err instanceof Error ? err.message : 'Unknown error';
        this.logger.error(`Planning reminder for schedule ${id} failed: ${msg}`);
      }
    }
    if (planned > 0) this.logger.log(`Planned ${planned} missing schedule reminders`);
    return planned;
  }

  cancel(scheduleId: string): Promise<void> {
    return this.jobsRepo.cancelByRef(SCHEDULE_REF_TYPE, scheduleId);
  }
}
