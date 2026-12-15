import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { HydratedDocument, SchemaTypes } from 'mongoose';

export const SUBJECT_KINDS = ['academic', 'skill'] as const;
export type SubjectKind = (typeof SUBJECT_KINDS)[number];

export type SubjectDocument = HydratedDocument<Subject>;

@Schema({ timestamps: true, collection: 'subjects' })
export class Subject {
  @Prop({ type: SchemaTypes.ObjectId, required: true, index: true })
  userId!: string;

  @Prop({ required: true, trim: true })
  name!: string;

  @Prop({ type: String, default: null })
  color!: string | null;

  @Prop({ type: String, default: null })
  icon!: string | null;

  @Prop({ type: Number, default: 0 })
  dailyTargetMinutes!: number;

  // Whether the target above is interpreted per day or per week.
  @Prop({ type: String, enum: ['daily', 'weekly'], default: 'daily' })
  goalType!: 'daily' | 'weekly';

  // Days of week the goal applies to (0=Sun..6=Sat). Empty = every day.
  @Prop({ type: [Number], default: [] })
  goalDays!: number[];

  @Prop({ type: Number, default: 0, min: 0, max: 100 })
  progressPercent!: number;

  @Prop({ type: Boolean, default: false, index: true })
  isArchived!: boolean;

  // 'skill' marks a self-learning course ("learn a new skill"). Documents
  // created before this field existed have no kind and count as academic.
  @Prop({ type: String, enum: SUBJECT_KINDS, default: 'academic', index: true })
  kind!: SubjectKind;

  @Prop({ type: String, default: null, trim: true, maxlength: 1000 })
  description!: string | null;

  // Set when the subject belongs to one of the user's children ("follow your
  // children"). The user's own lists only ever show subjects with no child.
  @Prop({ type: SchemaTypes.ObjectId, default: null, index: true })
  childId!: string | null;

  createdAt!: Date;
  updatedAt!: Date;
}

export const SubjectSchema = SchemaFactory.createForClass(Subject);

SubjectSchema.index({ userId: 1, isArchived: 1 });
SubjectSchema.index({ name: 'text' });
