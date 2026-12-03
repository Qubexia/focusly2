import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { HydratedDocument, SchemaTypes } from 'mongoose';

export type PaymobCheckoutAttemptDocument = HydratedDocument<PaymobCheckoutAttempt>;

export type PaymobCheckoutAttemptStatus = 'pending' | 'paid' | 'abandoned';

/**
 * A checkout we handed to a user, recorded at the moment it was created.
 *
 * Without this row a payment can only ever reach us if Paymob's webhook does —
 * we generate `specialReference` on the fly and then forget it, so there is
 * nothing to ask Paymob about afterwards. Keeping it makes every started
 * checkout auditable and recoverable.
 */
@Schema({ timestamps: true, collection: 'paymob_checkout_attempts' })
export class PaymobCheckoutAttempt {
  @Prop({ type: SchemaTypes.ObjectId, required: true })
  userId!: string;

  /** The `merchant_order_id` Paymob echoes back — our handle on the order. */
  @Prop({ type: String, required: true, unique: true })
  specialReference!: string;

  /** Premium period bought — only on checkouts from before coins replaced plans. */
  @Prop({ type: String, default: null, enum: ['monthly', 'yearly', null] })
  plan!: string | null;

  /** Coin package bought. Set on every checkout since coins replaced plans. */
  @Prop({ type: SchemaTypes.ObjectId, default: null })
  packageId!: string | null;

  /** Coins promised at checkout — what gets credited, even if the package changes later. */
  @Prop({ type: Number, default: null })
  coins!: number | null;

  @Prop({ type: Number, required: true })
  amountCents!: number;

  @Prop({ type: String, required: true, uppercase: true, trim: true })
  currency!: string;

  /** Intention API id, when the checkout went through the modern flow. */
  @Prop({ type: String, default: null })
  intentionId!: string | null;

  /** Paymob order id, when the checkout went through the legacy flow. */
  @Prop({ type: String, default: null })
  paymobOrderId!: string | null;

  @Prop({
    type: String,
    required: true,
    enum: ['pending', 'paid', 'abandoned'],
    default: 'pending',
  })
  status!: PaymobCheckoutAttemptStatus;

  /** Transaction that settled this attempt, once one is found. */
  @Prop({ type: String, default: null })
  reconciledTxId!: string | null;

  @Prop({ type: Date, default: null })
  lastCheckedAt!: Date | null;

  /** Why the last inquiry did not settle anything — for debugging stuck rows. */
  @Prop({ type: String, default: null })
  lastCheckNote!: string | null;

  createdAt!: Date;
  updatedAt!: Date;
}

export const PaymobCheckoutAttemptSchema = SchemaFactory.createForClass(PaymobCheckoutAttempt);

// The sweep asks for pending attempts oldest-checked first.
PaymobCheckoutAttemptSchema.index({ status: 1, lastCheckedAt: 1 });
PaymobCheckoutAttemptSchema.index({ userId: 1, createdAt: -1 });
