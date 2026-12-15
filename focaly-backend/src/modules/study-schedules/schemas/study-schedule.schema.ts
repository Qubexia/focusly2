import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { HydratedDocument, SchemaTypes } from 'mongoose';

export const SCHEDULE_ENTRY_TYPES = ['study', 'lesson'] as const;
export type ScheduleEntryType = (typeof SCHEDULE_ENTRY_TYPES)[number];

export type StudyScheduleDocument = HydratedDocument<StudySchedule>;

@Schema({ timestamps: true, collection: 'study_schedules' })
export class StudySchedule {
  @Prop({ type: SchemaTypes.ObjectId, required: true, index: true })
  userId!: string;

  @Prop({ type: SchemaTypes.ObjectId, required: true, index: true })
  subjectId!: string;

  @Prop({ required: true, trim: true })
  title!: string;

  @Prop({ type: Date, required: true, index: true })
  startAt!: Date;

  @Prop({ type: Date, default: null })
  endAt!: Date | null;

  @Prop({ type: [Number], default: [] })
  daysOfWeek!: number[];

  @Prop({ type: String, default: null })
  rrule!: string | null;

  @Prop({ type: Number, default: 15 })
  reminderMinutesBefore!: number;

  @Prop({ type: Boolean, default: true })
  reminderEnabled!: boolean;

  @Prop({ type: Boolean, default: true })
  isActive!: boolean;

  /** Copied from the subject: set when the session is a child's. */
  @Prop({ type: SchemaTypes.ObjectId, default: null, index: true })
  childId!: string | null;

  /** 'study' (self study) or 'lesson' (a class with a teacher). */
  @Prop({ type: String, enum: SCHEDULE_ENTRY_TYPES, default: 'study' })
  entryType!: ScheduleEntryType;

  @Prop({ type: String, default: null, trim: true, maxlength: 120 })
  location!: string | null;

  @Prop({ type: String, default: null, trim: true, maxlength: 80 })
  teacherName!: string | null;

  createdAt!: Date;
  updatedAt!: Date;
}

export const StudyScheduleSchema = SchemaFactory.createForClass(StudySchedule);

StudyScheduleSchema.index({ userId: 1, startAt: 1 });
