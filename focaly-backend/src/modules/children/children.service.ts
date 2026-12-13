import { Injectable, NotFoundException } from '@nestjs/common';
import { EventBus } from '@nestjs/cqrs';

import { ERROR_CODES } from '../../common/dto/api-response';
import { dayjs, resolveTimezone } from '../../common/utils/day.util';
import { ScheduleChangedEvent } from '../../shared/events/schedule-changed.event';
import { occurrenceStart, occursOnDay } from '../study-schedules/schedule-occurrences';
import { StudySchedulesRepository } from '../study-schedules/study-schedules.repository';
import { SubjectsRepository } from '../subjects/subjects.repository';
import { UsersRepository } from '../users/users.repository';

import { ChildrenRepository } from './children.repository';
import { CreateChildDto, UpdateChildDto } from './dto/child.dto';

/** Days of history the follow-up (adherence) figure covers, today included. */
export const ADHERENCE_DAYS = 7;

export interface AdherenceDay {
  date: string;
  expected: number;
  completed: number;
}

@Injectable()
export class ChildrenService {
  constructor(
    private readonly children: ChildrenRepository,
    private readonly subjects: SubjectsRepository,
    private readonly schedules: StudySchedulesRepository,
    private readonly users: UsersRepository,
    private readonly eventBus: EventBus,
  ) {}

  create(parentUserId: string, dto: CreateChildDto) {
    return this.children.create({
      parentUserId,
      name: dto.name.trim(),
      grade: dto.grade?.trim() || null,
      color: dto.color ?? null,
      avatar: dto.avatar ?? null,
    });
  }

  findAll(parentUserId: string) {
    return this.children.findAllByParent(parentUserId);
  }

  async findOne(parentUserId: string, id: string) {
    const child = await this.children.findOwned(parentUserId, id);
    if (!child) {
      throw new NotFoundException({ code: ERROR_CODES.NOT_FOUND, message: 'Child was not found.' });
    }
    return child;
  }

  async update(parentUserId: string, id: string, dto: UpdateChildDto) {
    await this.findOne(parentUserId, id);
    const set: Record<string, unknown> = {};
    if (dto.name !== undefined) set.name = dto.name.trim();
    if (dto.grade !== undefined) set.grade = dto.grade.trim() || null;
    if (dto.color !== undefined) set.color = dto.color || null;
    if (dto.avatar !== undefined) set.avatar = dto.avatar || null;
    return this.children.updateById(id, { $set: set });
  }

  /**
   * Removing a child archives it with its subjects and stops its sessions,
   * which also cancels their pending reminders. Nothing is deleted.
   */
  async remove(parentUserId: string, id: string): Promise<void> {
    await this.findOne(parentUserId, id);
    await this.children.updateById(id, { $set: { isArchived: true } });
    await this.subjects.archiveByChild(parentUserId, id);
    const stopped = await this.schedules.deactivateByChild(parentUserId, id);
    for (const scheduleId of stopped) {
      this.eventBus.publish(new ScheduleChangedEvent(parentUserId, scheduleId, 'updated'));
    }
  }

  /** Subjects, active timetable and how well the last week's sessions were kept. */
  async overview(parentUserId: string, id: string, now = new Date()) {
    const child = await this.findOne(parentUserId, id);
    const user = await this.users.findActiveById(parentUserId);
    const tz = resolveTimezone(user?.settings?.timezone);

    const [subjects, schedules] = await Promise.all([
      this.subjects.findAllByUser(parentUserId, false, 'all', id),
      this.schedules.findActiveByUserInRange(
        parentUserId,
        now,
        dayjs(now).add(1, 'year').toDate(),
        id,
      ),
    ]);

    const today = dayjs(now).tz(tz).startOf('day');
    const dayKeys = Array.from({ length: ADHERENCE_DAYS }, (_, i) =>
      today.subtract(ADHERENCE_DAYS - 1 - i, 'day').format('YYYY-MM-DD'),
    );
    const completions = await this.schedules.completionsForSchedules(
      schedules.map((s) => String(s._id)),
      today.subtract(ADHERENCE_DAYS - 1, 'day').format('YYYY-MM-DD'),
      today.format('YYYY-MM-DD'),
    );
    const done = new Set(completions.map((c) => `${String(c.scheduleId)}|${c.date}`));

    const days: AdherenceDay[] = dayKeys.map((date) => {
      let expected = 0;
      let completed = 0;
      for (const schedule of schedules) {
        if (!occursOnDay(schedule, date, tz)) continue;
        // Sessions later today are not due yet, unless already marked done.
        const isDone = done.has(`${String(schedule._id)}|${date}`);
        if (!isDone && occurrenceStart(schedule, date, tz) > now) continue;
        expected += 1;
        if (isDone) completed += 1;
      }
      return { date, expected, completed };
    });

    const expected = days.reduce((sum, d) => sum + d.expected, 0);
    const completed = days.reduce((sum, d) => sum + d.completed, 0);

    const todayKey = today.format('YYYY-MM-DD');
    return {
      child,
      subjects,
      schedules,
      today: {
        date: todayKey,
        doneScheduleIds: schedules
          .map((s) => String(s._id))
          .filter((sid) => done.has(`${sid}|${todayKey}`)),
      },
      adherence: {
        expected,
        completed,
        percent: expected > 0 ? Math.round((completed / expected) * 100) : null,
        days,
      },
    };
  }
}
