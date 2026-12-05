import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { HydratedDocument, SchemaTypes } from 'mongoose';

export type CoinTransactionDocument = HydratedDocument<CoinTransaction>;

export const COIN_TRANSACTION_TYPES = [
  'purchase',
  'welcome',
  'grant',
  'spend',
  'refund',
  'admin_adjust',
] as const;
export type CoinTransactionType = (typeof COIN_TRANSACTION_TYPES)[number];

/**
 * Append-only ledger of every coin movement. `User.coinBalance` is the running
 * total; this collection is the proof of how it got there.
 *
 * `idempotencyKey` is unique, which is what makes a retried webhook, a replayed
 * reconciliation or a double-tapped button move coins at most once.
 */
@Schema({ timestamps: { createdAt: true, updatedAt: false }, collection: 'coin_transactions' })
export class CoinTransaction {
  @Prop({ type: SchemaTypes.ObjectId, required: true })
  userId!: string;

  @Prop({ type: String, required: true, enum: COIN_TRANSACTION_TYPES })
  type!: CoinTransactionType;

  /** Signed: positive credits, negative debits. */
  @Prop({ type: Number, required: true })
  amount!: number;

  /** Balance right after this entry was applied; null until it is. */
  @Prop({ type: Number, default: null })
  balanceAfter!: number | null;

  /**
   * False between writing the row and moving the balance. Rows left false
   * (a crash mid-way) are hidden from users and easy to find and repair.
   */
  @Prop({ type: Boolean, default: false })
  applied!: boolean;

  @Prop({ type: String, required: true, unique: true })
  idempotencyKey!: string;

  /** AI feature that spent (or refunded) the coins, e.g. `study_pack`. */
  @Prop({ type: String, default: null })
  feature!: string | null;

  /** What this entry is about: an AI job id, a Paymob transaction id, a package id… */
  @Prop({ type: String, default: null })
  refId!: string | null;

  @Prop({ type: String, default: null })
  note!: string | null;

  /** Admin who made a manual adjustment. */
  @Prop({ type: SchemaTypes.ObjectId, default: null })
  actorId!: string | null;

  createdAt!: Date;
}

export const CoinTransactionSchema = SchemaFactory.createForClass(CoinTransaction);

CoinTransactionSchema.index({ userId: 1, _id: -1 });
CoinTransactionSchema.index({ type: 1, createdAt: -1 });
