import { HttpException, HttpStatus, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';

import { ERROR_CODES } from '../../common/dto/api-response';
import { AiFeature } from '../platform-settings/ai-feature-costs';
import { PlatformSettingsService } from '../platform-settings/platform-settings.service';
import { User, UserDocument } from '../users/schemas/user.schema';

import {
  CoinTransaction,
  CoinTransactionDocument,
  CoinTransactionType,
} from './schemas/coin-transaction.schema';

export interface CoinEntryInput {
  userId: string;
  /** Signed coin delta. */
  amount: number;
  type: CoinTransactionType;
  /** Same key → same movement. A repeat is reported as `applied: false`. */
  idempotencyKey: string;
  feature?: string | null;
  refId?: string | null;
  note?: string | null;
  actorId?: string | null;
}

export interface CoinEntryResult {
  applied: boolean;
  balance: number;
  transactionId: string | null;
}

export interface SpendInput {
  userId: string;
  feature: AiFeature;
  amount: number;
  /** What is being paid for, e.g. the AI job id. */
  refId: string;
  idempotencyKey: string;
}

const MONGO_DUPLICATE_KEY = 11000;

function isDuplicateKeyError(error: unknown): boolean {
  return (error as { code?: number } | null)?.code === MONGO_DUPLICATE_KEY;
}

/**
 * The only writer of `User.coinBalance`.
 *
 * Every movement is two writes: a ledger row keyed by `idempotencyKey`, then an
 * atomic `$inc` on the user. The unique key makes retries harmless; the
 * conditional `$inc` (`coinBalance >= amount`) makes overspending impossible
 * even when two requests race, without needing a replica-set transaction.
 */
@Injectable()
export class CoinsService {
  private readonly logger = new Logger(CoinsService.name);

  constructor(
    @InjectModel(CoinTransaction.name)
    private readonly ledger: Model<CoinTransactionDocument>,
    @InjectModel(User.name)
    private readonly users: Model<UserDocument>,
    private readonly platformSettings: PlatformSettingsService,
  ) {}

  async getBalance(userId: string): Promise<number> {
    await this.ensureWelcomeCoins(userId);
    const user = await this.users
      .findById(userId, { coinBalance: 1 })
      .lean<{ coinBalance?: number }>()
      .exec();
    return user?.coinBalance ?? 0;
  }

  /**
   * Credits the sign-up gift the first time an account touches coins. Lazy so
   * that it covers every sign-up path (email, Google) and every account that
   * existed before coins did, with no migration.
   */
  async ensureWelcomeCoins(userId: string): Promise<void> {
    const claimed = await this.users
      .updateOne(
        { _id: userId, welcomeCoinsGrantedAt: null, isDeleted: { $ne: true } },
        { $set: { welcomeCoinsGrantedAt: new Date() } },
      )
      .exec();
    if (claimed.modifiedCount !== 1) return;

    const { welcomeCoins } = await this.platformSettings.resolve();
    if (welcomeCoins <= 0) return;

    await this.applyEntry({
      userId,
      amount: welcomeCoins,
      type: 'welcome',
      idempotencyKey: `welcome:${userId}`,
      note: 'Sign-up gift',
    });
  }

  /** Adds coins. Repeating the same `idempotencyKey` adds nothing. */
  async credit(input: CoinEntryInput): Promise<CoinEntryResult> {
    if (!Number.isInteger(input.amount) || input.amount <= 0) {
      throw new Error(`Coin credit must be a positive integer, got ${input.amount}.`);
    }
    return this.applyEntry(input);
  }

  /**
   * Takes coins for a feature, or throws 402 INSUFFICIENT_COINS. A cost of 0
   * is free and writes nothing.
   */
  async spend(input: SpendInput): Promise<CoinEntryResult> {
    if (!Number.isInteger(input.amount) || input.amount < 0) {
      throw new Error(`Coin cost must be a non-negative integer, got ${input.amount}.`);
    }
    if (input.amount === 0) {
      return { applied: false, balance: await this.getBalance(input.userId), transactionId: null };
    }

    await this.ensureWelcomeCoins(input.userId);

    const result = await this.applyEntry({
      userId: input.userId,
      amount: -input.amount,
      type: 'spend',
      idempotencyKey: input.idempotencyKey,
      feature: input.feature,
      refId: input.refId,
    });
    return result;
  }

  /**
   * Gives back what a spend took (e.g. the AI job failed). Safe to call more
   * than once, and a no-op when nothing was spent under that key.
   */
  async refundSpend(spendKey: string, note: string | null = null): Promise<CoinEntryResult | null> {
    const spent = await this.ledger
      .findOne({ idempotencyKey: spendKey, type: 'spend', applied: true })
      .lean<CoinTransaction & { _id: unknown }>()
      .exec();
    if (!spent) return null;

    return this.applyEntry({
      userId: String(spent.userId),
      amount: -spent.amount,
      type: 'refund',
      idempotencyKey: `refund:${spendKey}`,
      feature: spent.feature,
      refId: spent.refId,
      note,
    });
  }

  /** Manual correction by an admin. Can go down, but never below zero. */
  async adminAdjust(input: {
    userId: string;
    amount: number;
    reason: string;
    actorId: string;
    idempotencyKey: string;
  }): Promise<CoinEntryResult> {
    if (!Number.isInteger(input.amount) || input.amount === 0) {
      throw new Error('Adjustment must be a non-zero integer.');
    }
    return this.applyEntry({
      userId: input.userId,
      amount: input.amount,
      type: 'admin_adjust',
      idempotencyKey: input.idempotencyKey,
      note: input.reason,
      actorId: input.actorId,
    });
  }

  /** Newest first. `cursor` is the last `id` of the previous page. */
  async listTransactions(
    userId: string,
    limit = 20,
    cursor?: string,
  ): Promise<{ items: CoinTransactionView[]; nextCursor: string | null }> {
    const safeLimit = Math.min(Math.max(Math.trunc(limit) || 20, 1), 100);
    const filter: Record<string, unknown> = { userId, applied: true };
    if (cursor) filter._id = { $lt: cursor };

    const rows = await this.ledger
      .find(filter)
      .sort({ _id: -1 })
      .limit(safeLimit + 1)
      .lean<(CoinTransaction & { _id: unknown })[]>()
      .exec();

    const page = rows.slice(0, safeLimit);
    const last = page[page.length - 1];
    return {
      items: page.map((row) => ({
        id: String(row._id),
        type: row.type,
        amount: row.amount,
        balanceAfter: row.balanceAfter,
        feature: row.feature,
        refId: row.refId,
        note: row.note,
        createdAt: row.createdAt,
      })),
      nextCursor: rows.length > safeLimit && last ? String(last._id) : null,
    };
  }

  private async applyEntry(input: CoinEntryInput): Promise<CoinEntryResult> {
    let row: CoinTransactionDocument;
    try {
      row = await this.ledger.create({
        userId: input.userId,
        type: input.type,
        amount: input.amount,
        idempotencyKey: input.idempotencyKey,
        feature: input.feature ?? null,
        refId: input.refId ?? null,
        note: input.note ?? null,
        actorId: input.actorId ?? null,
        applied: false,
      });
    } catch (error) {
      if (!isDuplicateKeyError(error)) throw error;
      return { applied: false, balance: await this.readBalance(input.userId), transactionId: null };
    }

    // A debit only goes through while the balance covers it — checked and
    // applied in one atomic step, so racing requests cannot overdraw.
    const filter: Record<string, unknown> = { _id: input.userId };
    if (input.amount < 0) filter.coinBalance = { $gte: -input.amount };

    const user = await this.users
      .findOneAndUpdate(filter, { $inc: { coinBalance: input.amount } }, { new: true })
      .lean<{ coinBalance: number }>()
      .exec();

    if (!user) {
      await this.ledger.deleteOne({ _id: row._id }).exec();
      if (input.amount >= 0) {
        throw new Error(`Cannot credit coins: user ${input.userId} not found.`);
      }
      const balance = await this.readBalance(input.userId);
      throw new HttpException(
        {
          code: ERROR_CODES.INSUFFICIENT_COINS,
          message: 'Not enough coins for this feature.',
          details: { required: -input.amount, balance },
        },
        HttpStatus.PAYMENT_REQUIRED,
      );
    }

    await this.ledger
      .updateOne({ _id: row._id }, { $set: { applied: true, balanceAfter: user.coinBalance } })
      .exec();

    this.logger.log(
      `coins ${input.type} ${input.amount > 0 ? '+' : ''}${input.amount} user=${input.userId} ` +
        `balance=${user.coinBalance} key=${input.idempotencyKey}`,
    );

    return { applied: true, balance: user.coinBalance, transactionId: String(row._id) };
  }

  private async readBalance(userId: string): Promise<number> {
    const user = await this.users
      .findById(userId, { coinBalance: 1 })
      .lean<{ coinBalance?: number }>()
      .exec();
    return user?.coinBalance ?? 0;
  }
}

export interface CoinTransactionView {
  id: string;
  type: CoinTransactionType;
  amount: number;
  balanceAfter: number | null;
  feature: string | null;
  refId: string | null;
  note: string | null;
  createdAt: Date;
}
