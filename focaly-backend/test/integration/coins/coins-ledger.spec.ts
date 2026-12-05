import { HttpException, HttpStatus } from '@nestjs/common';
import { MongoMemoryServer } from 'mongodb-memory-server';
import mongoose, { Model, Types } from 'mongoose';

import { CoinsService } from '../../../src/modules/coins/coins.service';
import {
  CoinTransaction,
  CoinTransactionDocument,
  CoinTransactionSchema,
} from '../../../src/modules/coins/schemas/coin-transaction.schema';
import { DEFAULT_AI_FEATURE_COSTS } from '../../../src/modules/platform-settings/ai-feature-costs';
import { PlatformSettingsService } from '../../../src/modules/platform-settings/platform-settings.service';
import { User, UserDocument, UserSchema } from '../../../src/modules/users/schemas/user.schema';

/**
 * Runs against a real MongoDB: the guarantees under test (no overdraft under
 * concurrency, at-most-once credits) live in the database operations
 * themselves, so mocks would prove nothing.
 */
describe('CoinsService ledger (real MongoDB)', () => {
  let mongod: MongoMemoryServer;
  let users: Model<UserDocument>;
  let ledger: Model<CoinTransactionDocument>;
  let welcomeCoins: number;
  let service: CoinsService;

  beforeAll(async () => {
    mongod = await MongoMemoryServer.create();
    await mongoose.connect(mongod.getUri());
    users = mongoose.model(User.name, UserSchema) as unknown as Model<UserDocument>;
    ledger = mongoose.model(
      CoinTransaction.name,
      CoinTransactionSchema,
    ) as unknown as Model<CoinTransactionDocument>;
    await ledger.syncIndexes();
  });

  afterAll(async () => {
    await mongoose.disconnect();
    await mongod.stop();
  });

  beforeEach(async () => {
    await users.deleteMany({});
    await ledger.deleteMany({});
    welcomeCoins = 0;
    const platformSettings = {
      resolve: () =>
        Promise.resolve({ welcomeCoins, aiFeatureCosts: { ...DEFAULT_AI_FEATURE_COSTS } }),
    } as unknown as PlatformSettingsService;
    service = new CoinsService(ledger, users, platformSettings);
  });

  async function newUser(coinBalance = 0): Promise<string> {
    const user = await users.create({
      email: `u${new Types.ObjectId().toString()}@test.dev`,
      name: 'Test',
      coinBalance,
    });
    return user._id.toString();
  }

  async function balanceOf(userId: string): Promise<number> {
    const user = await users.findById(userId).lean().exec();
    return user!.coinBalance;
  }

  const spend = (userId: string, amount: number, key: string) =>
    service.spend({ userId, feature: 'study_pack', amount, refId: key, idempotencyKey: key });

  describe('welcome gift', () => {
    it('is credited exactly once, however many times the wallet is read', async () => {
      welcomeCoins = 20;
      const userId = await newUser();

      const reads = await Promise.all([
        service.getBalance(userId),
        service.getBalance(userId),
        service.getBalance(userId),
      ]);

      expect(await balanceOf(userId)).toBe(20);
      expect(Math.max(...reads)).toBe(20);
      expect(await ledger.countDocuments({ userId, type: 'welcome' })).toBe(1);
    });

    it('is not granted again after the admin changes the gift size', async () => {
      welcomeCoins = 20;
      const userId = await newUser();
      await service.getBalance(userId);

      welcomeCoins = 50;
      expect(await service.getBalance(userId)).toBe(20);
    });

    it('records nothing when the gift is 0', async () => {
      const userId = await newUser();
      expect(await service.getBalance(userId)).toBe(0);
      expect(await ledger.countDocuments({ userId })).toBe(0);
    });
  });

  describe('spend', () => {
    it('takes the cost and records it in the ledger', async () => {
      const userId = await newUser(10);

      const result = await spend(userId, 4, 'ai:job-1');

      expect(result).toMatchObject({ applied: true, balance: 6 });
      const row = await ledger.findOne({ idempotencyKey: 'ai:job-1' }).lean().exec();
      expect(row).toMatchObject({ type: 'spend', amount: -4, balanceAfter: 6, applied: true });
    });

    it('refuses with 402 INSUFFICIENT_COINS and leaves no trace', async () => {
      const userId = await newUser(3);

      const error = await spend(userId, 5, 'ai:job-1').catch((e: unknown) => e);

      expect(error).toBeInstanceOf(HttpException);
      expect((error as HttpException).getStatus()).toBe(HttpStatus.PAYMENT_REQUIRED);
      expect((error as HttpException).getResponse()).toMatchObject({
        code: 'INSUFFICIENT_COINS',
        details: { required: 5, balance: 3 },
      });
      expect(await balanceOf(userId)).toBe(3);
      expect(await ledger.countDocuments({ userId })).toBe(0);
    });

    it('can be retried with the same key once the user has topped up', async () => {
      const userId = await newUser(3);
      await spend(userId, 5, 'ai:job-1').catch(() => undefined);
      await service.credit({ userId, amount: 10, type: 'grant', idempotencyKey: 'grant-1' });

      await expect(spend(userId, 5, 'ai:job-1')).resolves.toMatchObject({ applied: true });
      expect(await balanceOf(userId)).toBe(8);
    });

    it('never overdraws when many requests race for the same coins', async () => {
      const userId = await newUser(10);

      const outcomes = await Promise.allSettled(
        Array.from({ length: 8 }, (_, i) => spend(userId, 3, `ai:race-${i}`)),
      );

      const succeeded = outcomes.filter((o) => o.status === 'fulfilled').length;
      expect(succeeded).toBe(3);
      expect(await balanceOf(userId)).toBe(1);
      expect(await ledger.countDocuments({ userId, type: 'spend', applied: true })).toBe(3);
      expect(await ledger.countDocuments({ userId, applied: false })).toBe(0);
    });

    it('charges a repeated key only once', async () => {
      const userId = await newUser(10);

      await spend(userId, 4, 'ai:job-1');
      const again = await spend(userId, 4, 'ai:job-1');

      expect(again.applied).toBe(false);
      expect(await balanceOf(userId)).toBe(6);
    });

    it('treats a cost of 0 as free and writes nothing', async () => {
      const userId = await newUser(2);

      await expect(spend(userId, 0, 'ai:free')).resolves.toMatchObject({ applied: false });
      expect(await ledger.countDocuments({ userId })).toBe(0);
    });
  });

  describe('credit', () => {
    it('applies a purchase once even if Paymob delivers it repeatedly', async () => {
      const userId = await newUser();
      const purchase = () =>
        service.credit({
          userId,
          amount: 100,
          type: 'purchase',
          idempotencyKey: 'purchase:paymob:514418745',
        });

      const results = await Promise.all([purchase(), purchase(), purchase()]);

      expect(results.filter((r) => r.applied)).toHaveLength(1);
      expect(await balanceOf(userId)).toBe(100);
    });

    it('rejects a zero or negative credit', async () => {
      const userId = await newUser();
      await expect(
        service.credit({ userId, amount: 0, type: 'grant', idempotencyKey: 'g' }),
      ).rejects.toThrow();
      await expect(
        service.credit({ userId, amount: -5, type: 'grant', idempotencyKey: 'g2' }),
      ).rejects.toThrow();
    });
  });

  describe('refund', () => {
    it('gives back exactly what the spend took, once', async () => {
      const userId = await newUser(10);
      await spend(userId, 4, 'ai:job-1');

      await service.refundSpend('ai:job-1');
      await service.refundSpend('ai:job-1');

      expect(await balanceOf(userId)).toBe(10);
      const refund = await ledger.findOne({ type: 'refund' }).lean().exec();
      expect(refund).toMatchObject({ amount: 4, idempotencyKey: 'refund:ai:job-1' });
    });

    it('does nothing when nothing was spent under that key', async () => {
      const userId = await newUser(10);
      await expect(service.refundSpend('ai:never-charged')).resolves.toBeNull();
      expect(await balanceOf(userId)).toBe(10);
    });
  });

  describe('admin adjustment', () => {
    it('can remove coins but never below zero', async () => {
      const userId = await newUser(5);

      await expect(
        service.adminAdjust({
          userId,
          amount: -6,
          reason: 'test',
          actorId: new Types.ObjectId().toString(),
          idempotencyKey: 'admin:1',
        }),
      ).rejects.toBeInstanceOf(HttpException);
      expect(await balanceOf(userId)).toBe(5);

      await service.adminAdjust({
        userId,
        amount: -5,
        reason: 'test',
        actorId: new Types.ObjectId().toString(),
        idempotencyKey: 'admin:2',
      });
      expect(await balanceOf(userId)).toBe(0);
    });
  });

  describe('history', () => {
    it('pages newest first with a cursor', async () => {
      const userId = await newUser();
      for (let i = 1; i <= 5; i++) {
        await service.credit({ userId, amount: i, type: 'grant', idempotencyKey: `g${i}` });
      }

      const first = await service.listTransactions(userId, 2);
      const second = await service.listTransactions(userId, 2, first.nextCursor!);
      const third = await service.listTransactions(userId, 2, second.nextCursor!);

      expect(first.items.map((t) => t.amount)).toEqual([5, 4]);
      expect(second.items.map((t) => t.amount)).toEqual([3, 2]);
      expect(third.items.map((t) => t.amount)).toEqual([1]);
      expect(third.nextCursor).toBeNull();
      expect(first.items[0]?.balanceAfter).toBe(15);
    });

    it("never shows another user's movements", async () => {
      const alice = await newUser();
      const bob = await newUser();
      await service.credit({ userId: alice, amount: 7, type: 'grant', idempotencyKey: 'a' });

      expect((await service.listTransactions(bob)).items).toHaveLength(0);
    });
  });
});
