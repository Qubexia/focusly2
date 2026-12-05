import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';

import {
  PaymobCheckoutAttempt,
  PaymobCheckoutAttemptDocument,
  PaymobCheckoutAttemptStatus,
} from './schemas/paymob-checkout-attempt.schema';

export interface RecordAttemptInput {
  userId: string;
  specialReference: string;
  packageId: string;
  coins: number;
  amountCents: number;
  currency: string;
  intentionId?: string | null;
  paymobOrderId?: string | null;
}

@Injectable()
export class PaymobCheckoutAttemptsRepository {
  constructor(
    @InjectModel(PaymobCheckoutAttempt.name)
    private readonly model: Model<PaymobCheckoutAttemptDocument>,
  ) {}

  /** Upsert keyed on the reference so a retried checkout never duplicates rows. */
  record(input: RecordAttemptInput): Promise<PaymobCheckoutAttemptDocument | null> {
    return this.model
      .findOneAndUpdate(
        { specialReference: input.specialReference },
        {
          $set: {
            userId: input.userId,
            packageId: input.packageId,
            coins: input.coins,
            amountCents: input.amountCents,
            currency: input.currency,
            intentionId: input.intentionId ?? null,
            paymobOrderId: input.paymobOrderId ?? null,
          },
          $setOnInsert: { status: 'pending' },
        },
        { new: true, upsert: true },
      )
      .exec();
  }

  findByReference(specialReference: string): Promise<PaymobCheckoutAttemptDocument | null> {
    return this.model.findOne({ specialReference }).exec();
  }

  findPendingForUser(userId: string, since: Date): Promise<PaymobCheckoutAttemptDocument[]> {
    return this.model
      .find({ userId, status: 'pending', createdAt: { $gte: since } })
      .sort({ createdAt: -1 })
      .exec();
  }

  /** Pending attempts for the sweep: least-recently-checked first. */
  findPendingToSweep(since: Date, limit: number): Promise<PaymobCheckoutAttemptDocument[]> {
    return this.model
      .find({ status: 'pending', createdAt: { $gte: since } })
      .sort({ lastCheckedAt: 1, createdAt: 1 })
      .limit(limit)
      .exec();
  }

  markChecked(id: string, note: string | null): Promise<unknown> {
    return this.model
      .findByIdAndUpdate(id, { $set: { lastCheckedAt: new Date(), lastCheckNote: note } })
      .exec();
  }

  settle(
    id: string,
    status: PaymobCheckoutAttemptStatus,
    reconciledTxId: string | null,
  ): Promise<unknown> {
    return this.model
      .findByIdAndUpdate(id, {
        $set: { status, reconciledTxId, lastCheckedAt: new Date(), lastCheckNote: null },
      })
      .exec();
  }

  /** Stops the sweep from re-checking checkouts the user simply walked away from. */
  abandonOlderThan(cutoff: Date): Promise<{ modifiedCount: number }> {
    return this.model
      .updateMany(
        { status: 'pending', createdAt: { $lt: cutoff } },
        { $set: { status: 'abandoned', lastCheckedAt: new Date() } },
      )
      .exec();
  }
}
