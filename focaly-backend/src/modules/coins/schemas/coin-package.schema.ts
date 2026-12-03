import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { HydratedDocument } from 'mongoose';

export type CoinPackageDocument = HydratedDocument<CoinPackage>;

/**
 * A coin bundle users can buy. Every feature is open on every package; the
 * only difference between packages is how many coins they carry.
 */
@Schema({ timestamps: true, collection: 'coin_packages' })
export class CoinPackage {
  @Prop({ type: String, required: true, trim: true })
  nameAr!: string;

  @Prop({ type: String, required: true, trim: true })
  nameEn!: string;

  /** Coins credited on purchase. */
  @Prop({ type: Number, required: true, min: 1 })
  coins!: number;

  /** Price in the smallest currency unit (piastres for EGP). */
  @Prop({ type: Number, required: true, min: 100 })
  priceCents!: number;

  /** Optional ribbon text, e.g. "الأكثر مبيعاً". */
  @Prop({ type: String, default: null, trim: true })
  badge!: string | null;

  @Prop({ type: Number, default: 0 })
  sortOrder!: number;

  /** Hidden from the store when false; past purchases keep pointing at it. */
  @Prop({ type: Boolean, default: true, index: true })
  isActive!: boolean;

  createdAt!: Date;
  updatedAt!: Date;
}

export const CoinPackageSchema = SchemaFactory.createForClass(CoinPackage);

CoinPackageSchema.index({ isActive: 1, sortOrder: 1 });
