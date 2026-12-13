import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { HydratedDocument, SchemaTypes } from 'mongoose';

export type QuizAttemptDocument = HydratedDocument<QuizAttempt>;

@Schema({ timestamps: { createdAt: true, updatedAt: false }, collection: 'quiz_attempts' })
export class QuizAttempt {
  @Prop({ type: SchemaTypes.ObjectId, required: true, index: true })
  userId!: string;

  @Prop({ type: SchemaTypes.ObjectId, required: true, index: true })
  artifactId!: string;

  @Prop({ type: SchemaTypes.ObjectId, required: true })
  jobId!: string;

  @Prop({ type: SchemaTypes.ObjectId, default: null })
  subjectId!: string | null;

  /** Selected option per question; null = skipped. */
  @Prop({ type: [SchemaTypes.Mixed], default: [] })
  answers!: Array<number | null>;

  @Prop({ type: Number, required: true })
  score!: number;

  @Prop({ type: Number, required: true })
  total!: number;

  @Prop({ type: Number, required: true })
  percent!: number;

  @Prop({ type: Number, default: null })
  durationSec!: number | null;

  createdAt!: Date;
}

export const QuizAttemptSchema = SchemaFactory.createForClass(QuizAttempt);

QuizAttemptSchema.index({ userId: 1, artifactId: 1, createdAt: -1 });
