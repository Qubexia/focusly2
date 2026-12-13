import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';

import { QuizAttempt, QuizAttemptDocument } from '../schemas/quiz-attempt.schema';

export interface CreateQuizAttemptInput {
  userId: string;
  artifactId: string;
  jobId: string;
  subjectId: string | null;
  answers: Array<number | null>;
  score: number;
  total: number;
  percent: number;
  durationSec: number | null;
}

@Injectable()
export class QuizAttemptsRepository {
  constructor(
    @InjectModel(QuizAttempt.name)
    private readonly model: Model<QuizAttemptDocument>,
  ) {}

  create(input: CreateQuizAttemptInput): Promise<QuizAttemptDocument> {
    return new this.model(input).save();
  }

  findByArtifact(userId: string, artifactId: string, limit = 20): Promise<QuizAttemptDocument[]> {
    return this.model.find({ userId, artifactId }).sort({ createdAt: -1 }).limit(limit).exec();
  }

  async deleteByJob(userId: string, jobId: string): Promise<void> {
    await this.model.deleteMany({ userId, jobId }).exec();
  }
}
