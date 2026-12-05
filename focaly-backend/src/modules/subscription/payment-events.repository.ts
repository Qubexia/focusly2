import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';

import { PaymentEvent, PaymentEventDocument } from './schemas/payment-event.schema';

export interface CreatePaymentEventInput {
  provider: string;
  eventId: string;
  userId?: string | null;
  payload: Record<string, unknown>;
  amountCents?: number | null;
  currency?: string | null;
  plan?: string | null;
  packageId?: string | null;
  coins?: number | null;
  providerTxId?: string | null;
}

@Injectable()
export class PaymentEventsRepository {
  constructor(
    @InjectModel(PaymentEvent.name)
    private readonly model: Model<PaymentEventDocument>,
  ) {}

  async insertIdempotent(
    input: CreatePaymentEventInput,
  ): Promise<{ event: PaymentEventDocument; isNew: boolean }> {
    const existing = await this.model
      .findOne({
        provider: input.provider,
        eventId: input.eventId,
      })
      .exec();

    if (existing) {
      return { event: existing, isNew: false };
    }

    const event = await new this.model(input).save();
    return { event, isNew: true };
  }

  /**
   * Records that a duplicate delivery arrived, without rewriting what the first
   * one concluded. Overwriting here would flip a settled `applied` payment to
   * `noop` and drop it out of every revenue report — and providers do retry
   * their webhooks.
   */
  markDuplicate(id: string): Promise<PaymentEventDocument | null> {
    return this.model
      .findOneAndUpdate(
        { _id: id, outcome: null },
        { $set: { processedAt: new Date(), outcome: 'noop' } },
        { new: true },
      )
      .exec();
  }

  markProcessed(id: string, outcome: string, error?: string): Promise<PaymentEventDocument | null> {
    return this.model
      .findByIdAndUpdate(
        id,
        { $set: { processedAt: new Date(), outcome, error: error ?? null } },
        { new: true },
      )
      .exec();
  }
}
