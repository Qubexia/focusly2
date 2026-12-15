import { Injectable, NotFoundException } from '@nestjs/common';
import { EventBus } from '@nestjs/cqrs';

import { ERROR_CODES } from '../../common/dto/api-response';
import { ScheduleChangedEvent } from '../../shared/events/schedule-changed.event';
import { StudyDayCompletedEvent } from '../../shared/events/study-day-completed.event';
import { ChildrenRepository } from '../children/children.repository';
import { PointsService } from '../points/points.service';
import { SubjectsRepository } from '../subjects/subjects.repository';

import { CreateScheduleDto, UpdateScheduleDto } from './dto';
import { StudySchedulesRepository } from './study-schedules.repository';

export interface ScheduleCompletionView {
  scheduleId: string;
  date: string;
}

export interface ScheduleCompleteResult extends ScheduleCompletionView {
  /** Points added by this call; 0 when the day was already marked done. */
  pointsEarned: number;
}

@Injectable()
export class StudySchedulesService {
  constructor(
    private readonly repository: StudySchedulesRepository,
    private readonly eventBus: EventBus,
    private readonly subjectsRepository: SubjectsRepository,
    private readonly pointsService: PointsService,
    private readonly childrenRepository: ChildrenRepository,
  ) {}

  async create(userId: string, subjectId: string, dto: CreateScheduleDto) {
    const subject = await this.subjectsRepository.findActiveById(userId, subjectId);
    if (!subject) {
      throw new NotFoundException({
        code: ERROR_CODES.NOT_FOUND,
        message: 'Subject was not found.',
      });
    }
    const schedule = await this.repository.create({
      userId,
      subjectId,
      title: dto.title,
      startAt: new Date(dto.startAt),
      endAt: dto.endAt ? new Date(dto.endAt) : null,
      daysOfWeek: dto.daysOfWeek,
      rrule: dto.rrule ?? null,
      reminderMinutesBefore: dto.reminderMinutesBefore ?? 15,
      reminderEnabled: dto.reminderEnabled ?? true,
      // Taken from the subject, never the client, so a session can only ever
      // belong to the caller's own child.
      childId: subject.childId ? String(subject.childId) : null,
      entryType: dto.entryType ?? 'study',
      location: dto.location?.trim() || null,
      teacherName: dto.teacherName?.trim() || null,
    });
    this.eventBus.publish(new ScheduleChangedEvent(userId, String(schedule._id), 'created'));
    return schedule;
  }

  async findAll(userId: string, from: string, to: string, childId?: string) {
    if (childId && !(await this.childrenRepository.findOwned(userId, childId))) {
      throw new NotFoundException({
        code: ERROR_CODES.NOT_FOUND,
        message: 'Child was not found.',
      });
    }
    return this.repository.findActiveByUserInRange(
      userId,
      new Date(from),
      new Date(to),
      childId ?? null,
    );
  }

  async findOne(userId: string, id: string) {
    const schedule = await this.repository.findById(id);
    if (!schedule || schedule.userId.toString() !== userId) {
      throw new NotFoundException({
        code: ERROR_CODES.NOT_FOUND,
        message: 'Schedule was not found.',
      });
    }
    return schedule;
  }

  async update(userId: string, id: string, dto: UpdateScheduleDto) {
    await this.findOne(userId, id);
    const update: Record<string, unknown> = {};
    if (dto.title !== undefined) update.title = dto.title;
    if (dto.startAt !== undefined) update.startAt = new Date(dto.startAt);
    if (dto.endAt !== undefined) update.endAt = dto.endAt ? new Date(dto.endAt) : null;
    if (dto.daysOfWeek !== undefined) update.daysOfWeek = dto.daysOfWeek;
    if (dto.rrule !== undefined) update.rrule = dto.rrule;
    if (dto.reminderMinutesBefore !== undefined)
      update.reminderMinutesBefore = dto.reminderMinutesBefore;
    if (dto.reminderEnabled !== undefined) update.reminderEnabled = dto.reminderEnabled;
    if (dto.isActive !== undefined) update.isActive = dto.isActive;
    if (dto.entryType !== undefined) update.entryType = dto.entryType;
    if (dto.location !== undefined) update.location = dto.location.trim() || null;
    if (dto.teacherName !== undefined) update.teacherName = dto.teacherName.trim() || null;

    const updated = await this.repository.updateById(id, { $set: update });
    this.eventBus.publish(new ScheduleChangedEvent(userId, id, 'updated'));
    return updated;
  }

  async remove(userId: string, id: string): Promise<void> {
    await this.findOne(userId, id);
    await this.repository.deleteById(id);
    await this.repository.deleteCompletionsBySchedule(id);
    this.eventBus.publish(new ScheduleChangedEvent(userId, id, 'deleted'));
  }

  async complete(userId: string, id: string, date: string): Promise<ScheduleCompleteResult> {
    // Ownership check (throws NotFound if the schedule isn't the user's).
    const schedule = await this.findOne(userId, id);
    const created = await this.repository.upsertCompletion(userId, id, date);
    // A child's session is the child's work: it is recorded for the follow-up
    // but earns the parent no points and doesn't count toward their streak.
    if (schedule.childId) return { scheduleId: id, date, pointsEarned: 0 };
    const pointsEarned = created ? await this.pointsService.award(userId, 'session') : 0;
    // Completing a study session counts toward the daily streak (idempotent per
    // day on the handler side, so it is safe even if a pomodoro also fired).
    this.eventBus.publish(new StudyDayCompletedEvent(userId, id, date, new Date()));
    return { scheduleId: id, date, pointsEarned };
  }

  async listCompletions(
    userId: string,
    from: string,
    to: string,
  ): Promise<ScheduleCompletionView[]> {
    const completions = await this.repository.findCompletionsByUserInRange(userId, from, to);
    return completions.map((c) => ({ scheduleId: String(c.scheduleId), date: c.date }));
  }
}
