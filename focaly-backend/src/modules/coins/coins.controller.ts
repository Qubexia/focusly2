import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';

import { CurrentUser, CurrentUserPayload } from '../../common/decorators/current-user.decorator';
import { PlatformSettingsService } from '../platform-settings/platform-settings.service';

import { CoinPackagesRepository } from './coin-packages.repository';
import { CoinsService } from './coins.service';
import { ListCoinTransactionsQueryDto } from './dto/coins.dto';

@ApiTags('Coins')
@ApiBearerAuth('bearerAccess')
@Controller({ path: 'coins', version: '1' })
export class CoinsController {
  constructor(
    private readonly coins: CoinsService,
    private readonly packages: CoinPackagesRepository,
    private readonly platformSettings: PlatformSettingsService,
  ) {}

  /** Balance plus what each AI feature costs — everything the wallet chip needs. */
  @Get('wallet')
  async wallet(@CurrentUser() user: CurrentUserPayload) {
    const [balance, settings, pricing] = await Promise.all([
      this.coins.getBalance(user.id),
      this.platformSettings.resolve(),
      this.platformSettings.resolvePricing(),
    ]);
    return { balance, costs: settings.aiFeatureCosts, currency: pricing.currency };
  }

  @Get('packages')
  async listPackages() {
    const [packages, pricing] = await Promise.all([
      this.packages.listActive(),
      this.platformSettings.resolvePricing(),
    ]);
    return packages.map((pkg) => ({
      id: pkg._id.toString(),
      nameAr: pkg.nameAr,
      nameEn: pkg.nameEn,
      coins: pkg.coins,
      priceCents: pkg.priceCents,
      currency: pricing.currency,
      badge: pkg.badge,
    }));
  }

  @Get('transactions')
  listTransactions(
    @CurrentUser() user: CurrentUserPayload,
    @Query() query: ListCoinTransactionsQueryDto,
  ) {
    return this.coins.listTransactions(user.id, query.limit, query.cursor);
  }
}
