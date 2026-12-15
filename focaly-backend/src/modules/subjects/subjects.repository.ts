import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { FilterQuery, Model, UpdateQuery } from 'mongoose';

import { Subject, SubjectDocument, SubjectKind } from './schemas/subject.schema';

export type SubjectKindFilter = SubjectKind | 'all';

export interface CreateSubjectInput {
  userId: string;
  name: string;
  color?: string | null;
  icon?: string | null;
  dailyTargetMinutes?: number;
  kind?: SubjectKind;
  description?: string | null;
  childId?: string | null;
}

@Injectable()
export class SubjectsRepository {
  constructor(@InjectModel(Subject.name) private readonly subjectModel: Model<SubjectDocument>) {}

  create(input: CreateSubjectInput): Promise<SubjectDocument> {
    return new this.subjectModel(input).save();
  }

  countActiveByUser(userId: string): Promise<number> {
    return this.subjectModel.countDocuments({ userId, isArchived: false, childId: null }).exec();
  }

  findActiveById(userId: string, id: string): Promise<SubjectDocument | null> {
    return this.subjectModel.findOne({ _id: id, userId, isDeleted: { $ne: true } }).exec();
  }

  findById(id: string): Promise<SubjectDocument | null> {
    return this.subjectModel.findById(id).exec();
  }

  /**
   * The user's subjects. Without [childId] only the user's own subjects are
   * returned (never a child's); with it, only that child's.
   */
  findAllByUser(
    userId: string,
    includeArchived = false,
    kind: SubjectKindFilter = 'academic',
    childId: string | null = null,
  ): Promise<SubjectDocument[]> {
    // `childId: null` also matches subjects created before the field existed.
    const filter: FilterQuery<SubjectDocument> = { userId, childId };
    if (!includeArchived) {
      filter.isArchived = false;
    }
    // Subjects created before `kind` existed have no value and are academic.
    if (kind === 'academic') filter.kind = { $ne: 'skill' };
    if (kind === 'skill') filter.kind = 'skill';
    return this.subjectModel.find(filter).sort({ createdAt: -1 }).exec();
  }

  updateById(id: string, update: UpdateQuery<SubjectDocument>): Promise<SubjectDocument | null> {
    return this.subjectModel
      .findByIdAndUpdate(id, update, { new: true, runValidators: true })
      .exec();
  }

  /** Archives every subject of a child (used when the child is removed). */
  async archiveByChild(userId: string, childId: string): Promise<string[]> {
    const docs = await this.subjectModel.find({ userId, childId }, { _id: 1 }).lean().exec();
    await this.subjectModel.updateMany({ userId, childId }, { $set: { isArchived: true } }).exec();
    return docs.map((d) => String(d._id));
  }

  async softDelete(id: string): Promise<void> {
    await this.subjectModel.updateOne({ _id: id }, { $set: { isArchived: true } }).exec();
  }
}
