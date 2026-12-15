import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, UpdateQuery } from 'mongoose';

import { AiJobType } from './ai-job-types';
import { AiJob, AiJobDocument, AiJobStatus } from './schemas/ai-job.schema';

export interface CreateAiJobInput {
  userId: string;
  type?: AiJobType;
  fileIds?: string[];
  audioKeys?: string[];
  sourceJobId?: string | null;
  userNote?: string | null;
  questionCount?: number | null;
  subjectId?: string | null;
  chapterId?: string | null;
  imageKeys?: string[];
  pdfKeys?: string[];
  language?: string | null;
  detailLevel?: string | null;
  coinCost?: number;
}

@Injectable()
export class AiJobsRepository {
  constructor(
    @InjectModel(AiJob.name)
    private readonly model: Model<AiJobDocument>,
  ) {}

  create(input: CreateAiJobInput): Promise<AiJobDocument> {
    return new this.model(input).save();
  }

  /** Jobs still queued/processing that were created before `before`. */
  findStale(before: Date, limit: number): Promise<AiJobDocument[]> {
    return this.model
      .find({ status: { $in: ['queued', 'processing'] }, createdAt: { $lt: before } })
      .sort({ createdAt: 1 })
      .limit(limit)
      .exec();
  }

  /**
   * Fails a job only if it is still unfinished — so a worker that completes it
   * at the same moment wins, and the job is never both completed and refunded.
   */
  failIfUnfinished(id: string, reason: string): Promise<AiJobDocument | null> {
    return this.model
      .findOneAndUpdate(
        { _id: id, status: { $in: ['queued', 'processing'] } },
        { $set: { status: 'failed', failureReason: reason, completedAt: new Date() } },
        { new: true },
      )
      .exec();
  }

  async setCoinTx(id: string, coinTxId: string): Promise<void> {
    await this.model.updateOne({ _id: id }, { $set: { coinTxId } }).exec();
  }

  /** Undoes a job that was never charged or queued. */
  async deleteById(id: string): Promise<void> {
    await this.model.deleteOne({ _id: id }).exec();
  }

  findById(id: string): Promise<AiJobDocument | null> {
    return this.model.findById(id).exec();
  }

  /** Ownership-scoped lookup — use this for anything reachable from a request. */
  findByIdAndUser(id: string, userId: string): Promise<AiJobDocument | null> {
    return this.model.findOne({ _id: id, userId }).exec();
  }

  findByUser(userId: string, limit = 20): Promise<AiJobDocument[]> {
    return this.model.find({ userId }).sort({ createdAt: -1 }).limit(limit).exec();
  }

  updateStatus(
    id: string,
    status: AiJobStatus,
    extra?: Partial<{
      failureReason: string;
      ocrCacheHash: string;
      tokensIn: number;
      tokensOut: number;
      startedAt: Date;
      completedAt: Date;
    }>,
  ): Promise<AiJobDocument | null> {
    const update: UpdateQuery<AiJobDocument> = { $set: { status, ...extra } };
    return this.model.findByIdAndUpdate(id, update, { new: true }).exec();
  }
}
