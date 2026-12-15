import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types, UpdateQuery } from 'mongoose';

import { Child, ChildDocument } from './schemas/child.schema';

export interface CreateChildInput {
  parentUserId: string;
  name: string;
  grade?: string | null;
  color?: string | null;
  avatar?: string | null;
}

@Injectable()
export class ChildrenRepository {
  constructor(@InjectModel(Child.name) private readonly model: Model<ChildDocument>) {}

  create(input: CreateChildInput): Promise<ChildDocument> {
    return new this.model(input).save();
  }

  /** The parent's non-archived child with this id, or null. */
  findOwned(parentUserId: string, id: string): Promise<ChildDocument | null> {
    if (!Types.ObjectId.isValid(id)) return Promise.resolve(null);
    return this.model.findOne({ _id: id, parentUserId, isArchived: false }).exec();
  }

  findAllByParent(parentUserId: string): Promise<ChildDocument[]> {
    return this.model.find({ parentUserId, isArchived: false }).sort({ createdAt: 1 }).exec();
  }

  /** Names of the given children, keyed by id (archived ones included). */
  async namesByIds(ids: string[]): Promise<Map<string, string>> {
    if (ids.length === 0) return new Map();
    const docs = await this.model
      .find({ _id: { $in: ids } }, { name: 1 })
      .lean()
      .exec();
    return new Map(docs.map((d) => [String(d._id), d.name]));
  }

  updateById(id: string, update: UpdateQuery<ChildDocument>): Promise<ChildDocument | null> {
    return this.model.findByIdAndUpdate(id, update, { new: true, runValidators: true }).exec();
  }
}
