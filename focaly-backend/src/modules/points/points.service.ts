import { Injectable, Logger } from '@nestjs/common';

import { PlatformSettingsService } from '../platform-settings/platform-settings.service';
import { UsersRepository } from '../users/users.repository';

export type PointsReason = 'session' | 'chapter';

/**
 * Adds study points to a user's total. Callers decide *whether* an action
 * earns points (and guard against awarding twice); this only resolves how
 * many points the action is worth and records them.
 */
@Injectable()
export class PointsService {
  private readonly logger = new Logger(PointsService.name);

  constructor(
    private readonly platformSettings: PlatformSettingsService,
    private readonly usersRepository: UsersRepository,
  ) {}

  /** Points currently configured for [reason]. */
  async valueFor(reason: PointsReason): Promise<number> {
    const settings = await this.platformSettings.resolve();
    return reason === 'session' ? settings.pointsPerSession : settings.pointsPerChapter;
  }

  /** Awards the configured points for [reason] and returns how many were added. */
  async award(userId: string, reason: PointsReason): Promise<number> {
    const points = await this.valueFor(reason);
    if (points <= 0) return 0;
    try {
      await this.usersRepository.updateOne({ _id: userId }, { $inc: { totalPoints: points } });
      return points;
    } catch (err) {
      // Points are a reward on top of the real action; never fail it.
      this.logger.warn(`Failed to award ${reason} points to ${userId}: ${String(err)}`);
      return 0;
    }
  }
}
