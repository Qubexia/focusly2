import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { isValidObjectId, Model } from 'mongoose';

import { CoinPackage, CoinPackageDocument } from './schemas/coin-package.schema';

export type CoinPackageInput = Pick<
  CoinPackage,
  'nameAr' | 'nameEn' | 'coins' | 'priceCents' | 'badge' | 'sortOrder' | 'isActive'
>;

@Injectable()
export class CoinPackagesRepository {
  constructor(
    @InjectModel(CoinPackage.name)
    private readonly model: Model<CoinPackageDocument>,
  ) {}

  /** What the store shows: active packages, in the admin's order. */
  listActive(): Promise<CoinPackageDocument[]> {
    return this.model.find({ isActive: true }).sort({ sortOrder: 1, priceCents: 1 }).exec();
  }

  listAll(): Promise<CoinPackageDocument[]> {
    return this.model.find().sort({ isActive: -1, sortOrder: 1, priceCents: 1 }).exec();
  }

  findById(id: string): Promise<CoinPackageDocument | null> {
    if (!isValidObjectId(id)) return Promise.resolve(null);
    return this.model.findById(id).exec();
  }

  /** Only a package the store currently offers can be bought. */
  findActiveById(id: string): Promise<CoinPackageDocument | null> {
    if (!isValidObjectId(id)) return Promise.resolve(null);
    return this.model.findOne({ _id: id, isActive: true }).exec();
  }

  create(input: CoinPackageInput): Promise<CoinPackageDocument> {
    return this.model.create(input);
  }

  update(id: string, input: Partial<CoinPackageInput>): Promise<CoinPackageDocument | null> {
    if (!isValidObjectId(id)) return Promise.resolve(null);
    return this.model
      .findByIdAndUpdate(id, { $set: input }, { new: true, runValidators: true })
      .exec();
  }
}
