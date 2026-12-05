import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { PlatformSettingsModule } from '../platform-settings/platform-settings.module';
import { User, UserSchema } from '../users/schemas/user.schema';

import { CoinPackagesRepository } from './coin-packages.repository';
import { CoinsController } from './coins.controller';
import { CoinsService } from './coins.service';
import { CoinPackage, CoinPackageSchema } from './schemas/coin-package.schema';
import { CoinTransaction, CoinTransactionSchema } from './schemas/coin-transaction.schema';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: CoinPackage.name, schema: CoinPackageSchema },
      { name: CoinTransaction.name, schema: CoinTransactionSchema },
      { name: User.name, schema: UserSchema },
    ]),
    PlatformSettingsModule,
  ],
  controllers: [CoinsController],
  providers: [CoinsService, CoinPackagesRepository],
  exports: [CoinsService, CoinPackagesRepository],
})
export class CoinsModule {}
