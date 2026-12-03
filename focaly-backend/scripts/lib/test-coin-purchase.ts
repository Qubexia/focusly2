import { INestApplicationContext } from '@nestjs/common';

import { CoinPackagesRepository } from '../../src/modules/coins/coin-packages.repository';
import { PaymobCoinPurchase } from '../../src/modules/subscription/paymob.service';

/**
 * The purchase the Paymob smoke-test scripts check out: the store's first
 * active coin package, exactly as the app would buy it.
 */
export async function firstActiveCoinPurchase(
  app: INestApplicationContext,
): Promise<PaymobCoinPurchase> {
  const [pkg] = await app.get(CoinPackagesRepository).listActive();
  if (!pkg) {
    throw new Error('No active coin package. Create one in the admin panel first.');
  }
  console.log(`Package: ${pkg.nameEn} — ${pkg.coins} coins for ${pkg.priceCents / 100}`);
  return { packageId: String(pkg._id), coins: pkg.coins, amountCents: pkg.priceCents };
}
