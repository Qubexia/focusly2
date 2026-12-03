import './dev-runtime-flags.cjs';
import { NestFactory } from '@nestjs/core';
import { getModelToken } from '@nestjs/mongoose';
import { Model } from 'mongoose';

import { AppModule } from '../src/app.module';
import { CoinsService } from '../src/modules/coins/coins.service';
import { User, UserDocument } from '../src/modules/users/schemas/user.schema';

/**
 * One-off, for the switch from premium plans to coins: gives every user with
 * premium time left a coin grant, so nobody loses what they paid for.
 *
 *   npm run grant-premium-coins -- <coins>            (dry run: lists who would get it)
 *   npm run grant-premium-coins -- <coins> --apply    (credits the coins)
 *
 * Safe to re-run: each user's grant is keyed `grant:premium-migration:<id>`,
 * so a second run credits nobody twice.
 */
async function main(): Promise<void> {
  const coins = Number(process.argv[2]);
  const apply = process.argv.includes('--apply');
  if (!Number.isInteger(coins) || coins <= 0) {
    console.error('Usage: npm run grant-premium-coins -- <coins> [--apply]');
    process.exitCode = 1;
    return;
  }

  const app = await NestFactory.createApplicationContext(AppModule, { logger: false });
  try {
    const users = app.get<Model<UserDocument>>(getModelToken(User.name));
    const coinsService = app.get(CoinsService);

    const premium = await users
      .find({
        plan: 'premium',
        isDeleted: { $ne: true },
        $or: [{ premiumUntil: null }, { premiumUntil: { $gt: new Date() } }],
      })
      .select('email premiumUntil')
      .lean<{ _id: unknown; email: string; premiumUntil: Date | null }[]>()
      .exec();

    console.log(`${premium.length} user(s) with active premium → ${coins} coins each.`);
    let credited = 0;
    for (const user of premium) {
      const userId = String(user._id);
      const until = user.premiumUntil ? user.premiumUntil.toISOString().slice(0, 10) : 'no end';
      if (!apply) {
        console.log(`  would grant: ${user.email} (premium until ${until})`);
        continue;
      }
      const result = await coinsService.credit({
        userId,
        amount: coins,
        type: 'grant',
        idempotencyKey: `grant:premium-migration:${userId}`,
        note: `Premium → coins migration (premium until ${until})`,
      });
      if (result.applied) credited++;
      console.log(
        `  ${result.applied ? 'granted' : 'already had it'}: ${user.email} → ${result.balance}`,
      );
    }

    console.log(apply ? `✓ Credited ${credited} user(s).` : 'Dry run. Add --apply to credit.');
  } finally {
    await app.close();
  }
}

void main();
