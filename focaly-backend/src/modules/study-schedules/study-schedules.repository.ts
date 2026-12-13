import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types, UpdateQuery } from 'mongoose';

import {
  ScheduleCompletion,
  ScheduleCompletionDocument,
} from './schemas/schedule-completion.schema';
import {
  ScheduleEntryType,
  StudySchedule,
  StudyScheduleDocument,
} from './schemas/study-schedule.schema';

export interface CreateStudyScheduleInput {
  userId: string;
  subjectId: string;
  title: string;
  startAt: Date;
  endAt?: Date | null;
  daysOfWeek: number[];
  rrule?: string | null;
  reminderMinutesBefore?: number;
  reminderEnabled?: boolean;
  childId?: string | null;
  entryType?: ScheduleEntryType;
  location?: string | null;
  teacherName?: string | null;
}

@Injectable()
export class StudySchedulesRepository {
  constructor(
    @InjectModel(StudySchedule.name)
    private readonly model: Model<StudyScheduleDocument>,
    @InjectModel(ScheduleCompletion.name)
    private readonly completionModel: Model<ScheduleCompletionDocument>,
  ) {}

  create(input: CreateStudyScheduleInput): Promise<StudyScheduleDocument> {
    return new this.model(input).save();
  }

  findById(id: string): Promise<StudyScheduleDocument | null> {
    return this.model.findById(id).exec();
  }

  /** Ids of every active schedule that wants reminders. */
  async activeReminderIds(): Promise<string[]> {
    const docs = await this.model
      .find({ isActive: true, reminderEnabled: true }, { _id: 1 })
      .lean()
      .exec();
    return docs.map((d) => String(d._id));
  }

  /**
   * Active schedules with sessions in the range. A schedule repeats weekly
   * from its start with no end date (`endAt` is when a session ends, not when
   * the repetition stops), so any schedule that started by `to` qualifies.
   * Without [childId] only the user's own schedules are returned.
   */
  findActiveByUserInRange(
    userId: string,
    _from: Date,
    to: Date,
    childId: string | null = null,
  ): Promise<StudyScheduleDocument[]> {
    // `childId: null` also matches schedules created before the field existed.
    return this.model
      .find({ userId, childId, isActive: true, startAt: { $lte: to } })
      .sort({ startAt: 1 })
      .exec();
  }

  /** Stops every schedule of a child; returns the ids it stopped. */
  async deactivateByChild(userId: string, childId: string): Promise<string[]> {
    const docs = await this.model
      .find({ userId, childId, isActive: true }, { _id: 1 })
      .lean()
      .exec();
    await this.model.updateMany({ userId, childId }, { $set: { isActive: false } }).exec();
    return docs.map((d) => String(d._id));
  }

  completionsForSchedules(
    scheduleIds: string[],
    from: string,
    to: string,
  ): Promise<ScheduleCompletionDocument[]> {
    if (scheduleIds.length === 0) return Promise.resolve([]);
    return this.completionModel
      .find({
        scheduleId: { $in: scheduleIds.map(toObjectIdIfPossible) },
        date: { $gte: from, $lte: to },
      })
      .exec();
  }

  updateById(
    id: string,
    update: UpdateQuery<StudyScheduleDocument>,
  ): Promise<StudyScheduleDocument | null> {
    return this.model.findByIdAndUpdate(id, update, { new: true, runValidators: true }).exec();
  }

  async deleteById(id: string): Promise<void> {
    await this.model.deleteOne({ _id: id }).exec();
  }

  /**
   * Records a completion for that day. Returns true only when this call
   * created the record (false if the day was already marked done), which is
   * what makes the session reward idempotent.
   */
  async upsertCompletion(userId: string, scheduleId: string, date: string): Promise<boolean> {
    try {
      const res = await this.completionModel
        .updateOne(
          { userId, scheduleId, date },
          { $setOnInsert: { userId, scheduleId, date } },
          { upsert: true },
        )
        .exec();
      return res.upsertedCount === 1;
    } catch (err) {
      // Two concurrent upserts: the loser hits the unique index. The day is
      // done either way; only the winner counts as the new completion.
      if ((err as { code?: number }).code === 11000) return false;
      throw err;
    }
  }

  findCompletionsByUserInRange(
    userId: string,
    from: string,
    to: string,
  ): Promise<ScheduleCompletionDocument[]> {
    return this.completionModel.find({ userId, date: { $gte: from, $lte: to } }).exec();
  }

  async deleteCompletionsBySchedule(scheduleId: string): Promise<void> {
    await this.completionModel.deleteMany({ scheduleId: toObjectIdIfPossible(scheduleId) }).exec();
  }
}

function toObjectIdIfPossible(value: string): Types.ObjectId | string {
  return Types.ObjectId.isValid(value) ? new Types.ObjectId(value) : value;
}
