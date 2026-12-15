import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { HydratedDocument, SchemaTypes } from 'mongoose';

import { AI_JOB_TYPES, AiJobType } from '../ai-job-types';

export type AiJobDocument = HydratedDocument<AiJob>;
export type AiJobStatus = 'queued' | 'processing' | 'completed' | 'failed';

@Schema({ timestamps: true, collection: 'ai_jobs' })
export class AiJob {
  @Prop({ type: SchemaTypes.ObjectId, required: true, index: true })
  userId!: string;

  /** What the job produces. Jobs created before AI v2 are study packs. */
  @Prop({ type: String, enum: AI_JOB_TYPES, default: 'study_pack', index: true })
  type!: AiJobType;

  @Prop({ type: SchemaTypes.ObjectId, default: null, index: true })
  subjectId!: string | null;

  @Prop({ type: SchemaTypes.ObjectId, default: null, index: true })
  chapterId!: string | null;

  @Prop({ type: [String], default: [] })
  imageKeys!: string[];

  @Prop({ type: [String], default: [] })
  pdfKeys!: string[];

  /** GridFS ids of uploaded sources of any kind (PDF, image, audio). */
  @Prop({ type: [String], default: [] })
  fileIds!: string[];

  /** The subset of fileIds that are audio recordings. */
  @Prop({ type: [String], default: [] })
  audioKeys!: string[];

  /** Set when this job reuses the sources of an earlier job ("quiz me on this file"). */
  @Prop({ type: SchemaTypes.ObjectId, default: null })
  sourceJobId!: string | null;

  /** What the student typed: a question to explain/solve or a focus area. */
  @Prop({ type: String, default: null, maxlength: 1000 })
  userNote!: string | null;

  /** Requested number of questions for quiz / exam_questions. */
  @Prop({ type: Number, default: null })
  questionCount!: number | null;

  @Prop({ type: String, default: null })
  language!: string | null;

  @Prop({ type: String, default: null })
  detailLevel!: string | null;

  @Prop({
    type: String,
    required: true,
    enum: ['queued', 'processing', 'completed', 'failed'],
    default: 'queued',
    index: true,
  })
  status!: AiJobStatus;

  @Prop({ type: String, default: null })
  failureReason!: string | null;

  @Prop({ type: String, default: null })
  ocrCacheHash!: string | null;

  @Prop({ type: Number, default: null })
  tokensIn!: number | null;

  @Prop({ type: Number, default: null })
  tokensOut!: number | null;

  /** Coins charged for this job (refunded automatically if it fails). */
  @Prop({ type: Number, default: 0 })
  coinCost!: number;

  /** Ledger entry of the charge. */
  @Prop({ type: String, default: null })
  coinTxId!: string | null;

  @Prop({ type: Date, default: null })
  startedAt!: Date | null;

  @Prop({ type: Date, default: null })
  completedAt!: Date | null;

  createdAt!: Date;
  updatedAt!: Date;
}

export const AiJobSchema = SchemaFactory.createForClass(AiJob);

AiJobSchema.index({ userId: 1, status: 1 });
AiJobSchema.index({ userId: 1, createdAt: -1 });
