import { Module } from '@nestjs/common';

import { PlatformSettingsModule } from '../platform-settings/platform-settings.module';
import { UsersModule } from '../users/users.module';

import { PointsService } from './points.service';

@Module({
  imports: [PlatformSettingsModule, UsersModule],
  providers: [PointsService],
  exports: [PointsService],
})
export class PointsModule {}
