import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';

import { AiFeatureCosts, resolveAiFeatureCosts } from './ai-feature-costs';
import { PlatformSetting, PlatformSettingDocument } from './schemas/platform-setting.schema';

const SINGLETON_KEY = 'global';

export interface ResolvedPlatformSettings {
  premiumGatingEnabled: boolean;
  freeSubjectLimit: number;
  aiHourlyLimit: number;
  aiMonthlyLimit: number;
  maintenanceMode: boolean;
  maintenanceMessage: string | null;
  aiFeatureCosts: AiFeatureCosts;
  welcomeCoins: number;
  pointsPerSession: number;
  pointsPerChapter: number;
}

/** Effective premium pricing: database value when set, env var otherwise. */
export interface ResolvedPricing {
  monthlyCents: number;
  yearlyCents: number;
  currency: string;
  /** Where each price came from — surfaced in the admin UI so it is never a guess. */
  source: { monthly: 'database' | 'env'; yearly: 'database' | 'env'; currency: 'database' | 'env' };
}

export interface UpdatePlatformSettingsInput {
  premiumGatingEnabled?: boolean;
  freeSubjectLimit?: number;
  aiHourlyLimit?: number;
  aiMonthlyLimit?: number;
  maintenanceMode?: boolean;
  maintenanceMessage?: string | null;
  premiumMonthlyPriceCents?: number | null;
  premiumYearlyPriceCents?: number | null;
  currency?: string | null;
  aiFeatureCosts?: Partial<AiFeatureCosts>;
  welcomeCoins?: number;
  pointsPerSession?: number;
  pointsPerChapter?: number;
}

@Injectable()
export class PlatformSettingsService {
  constructor(
    @InjectModel(PlatformSetting.name)
    private readonly model: Model<PlatformSettingDocument>,
    private readonly config: ConfigService,
  ) {}

  private async getOrCreate(): Promise<PlatformSetting> {
    const doc = await this.model
      .findOneAndUpdate(
        { key: SINGLETON_KEY },
        { $setOnInsert: { key: SINGLETON_KEY } },
        { new: true, upsert: true, setDefaultsOnInsert: true },
      )
      .lean<PlatformSetting>()
      .exec();
    if (!doc) {
      throw new Error('Failed to initialise platform settings.');
    }
    return doc;
  }

  async resolve(): Promise<ResolvedPlatformSettings> {
    const doc = await this.getOrCreate();
    return {
      // Coins replaced premium: every feature is open to every account. Older
      // app builds still lock features client-side when this is true, so it is
      // reported as false whatever the stored (now unused) value says.
      premiumGatingEnabled: false,
      freeSubjectLimit: doc.freeSubjectLimit,
      aiHourlyLimit: doc.aiHourlyLimit,
      aiMonthlyLimit: doc.aiMonthlyLimit,
      maintenanceMode: doc.maintenanceMode,
      maintenanceMessage: doc.maintenanceMessage,
      aiFeatureCosts: resolveAiFeatureCosts(doc.aiFeatureCosts),
      welcomeCoins: doc.welcomeCoins ?? 0,
      pointsPerSession: doc.pointsPerSession ?? 10,
      pointsPerChapter: doc.pointsPerChapter ?? 20,
    };
  }

  /**
   * Effective premium pricing. Every payment path reads prices through here so
   * an admin price change takes effect without a redeploy, while a deployment
   * that never touches the dashboard keeps using its env vars.
   */
  async resolvePricing(): Promise<ResolvedPricing> {
    const doc = await this.getOrCreate();

    const envMonthly = this.config.get<number>('paymob.monthlyAmountCents') ?? 0;
    const envYearly = this.config.get<number>('paymob.yearlyAmountCents') ?? 0;
    const envCurrency = (this.config.get<string>('paymob.currency') ?? 'EGP').toUpperCase();

    const monthlySet = typeof doc.premiumMonthlyPriceCents === 'number';
    const yearlySet = typeof doc.premiumYearlyPriceCents === 'number';
    const currencySet = Boolean(doc.currency);

    return {
      monthlyCents: monthlySet ? doc.premiumMonthlyPriceCents! : envMonthly,
      yearlyCents: yearlySet ? doc.premiumYearlyPriceCents! : envYearly,
      currency: currencySet ? doc.currency!.toUpperCase() : envCurrency,
      source: {
        monthly: monthlySet ? 'database' : 'env',
        yearly: yearlySet ? 'database' : 'env',
        currency: currencySet ? 'database' : 'env',
      },
    };
  }

  /** Public config exposed to mobile/web clients (no secrets). */
  async publicConfig(): Promise<
    ResolvedPlatformSettings & { pricing: ResolvedPricing; updatedAt: Date | null }
  > {
    const [doc, pricing] = await Promise.all([this.getOrCreate(), this.resolvePricing()]);
    return {
      // Coins replaced premium: every feature is open to every account. Older
      // app builds still lock features client-side when this is true, so it is
      // reported as false whatever the stored (now unused) value says.
      premiumGatingEnabled: false,
      freeSubjectLimit: doc.freeSubjectLimit,
      aiHourlyLimit: doc.aiHourlyLimit,
      aiMonthlyLimit: doc.aiMonthlyLimit,
      maintenanceMode: doc.maintenanceMode,
      maintenanceMessage: doc.maintenanceMessage,
      aiFeatureCosts: resolveAiFeatureCosts(doc.aiFeatureCosts),
      welcomeCoins: doc.welcomeCoins ?? 0,
      pointsPerSession: doc.pointsPerSession ?? 10,
      pointsPerChapter: doc.pointsPerChapter ?? 20,
      pricing,
      updatedAt: doc.updatedAt ?? null,
    };
  }

  async update(
    input: UpdatePlatformSettingsInput,
  ): Promise<ResolvedPlatformSettings & { pricing: ResolvedPricing; updatedAt: Date | null }> {
    const set: Record<string, unknown> = {};
    if (input.premiumGatingEnabled !== undefined)
      set.premiumGatingEnabled = input.premiumGatingEnabled;
    if (input.freeSubjectLimit !== undefined) set.freeSubjectLimit = input.freeSubjectLimit;
    if (input.aiHourlyLimit !== undefined) set.aiHourlyLimit = input.aiHourlyLimit;
    if (input.aiMonthlyLimit !== undefined) set.aiMonthlyLimit = input.aiMonthlyLimit;
    if (input.maintenanceMode !== undefined) set.maintenanceMode = input.maintenanceMode;
    if (input.maintenanceMessage !== undefined) {
      set.maintenanceMessage =
        input.maintenanceMessage && input.maintenanceMessage.trim()
          ? input.maintenanceMessage.trim()
          : null;
    }
    // null clears the override and hands the price back to the env var.
    if (input.premiumMonthlyPriceCents !== undefined) {
      set.premiumMonthlyPriceCents = input.premiumMonthlyPriceCents;
    }
    if (input.premiumYearlyPriceCents !== undefined) {
      set.premiumYearlyPriceCents = input.premiumYearlyPriceCents;
    }
    if (input.currency !== undefined) {
      set.currency = input.currency ? input.currency.trim().toUpperCase() : null;
    }
    if (input.welcomeCoins !== undefined) set.welcomeCoins = input.welcomeCoins;
    if (input.pointsPerSession !== undefined) set.pointsPerSession = input.pointsPerSession;
    if (input.pointsPerChapter !== undefined) set.pointsPerChapter = input.pointsPerChapter;
    // Per-key $set so changing one price never wipes the others.
    for (const [feature, cost] of Object.entries(input.aiFeatureCosts ?? {})) {
      set[`aiFeatureCosts.${feature}`] = cost;
    }

    await this.model
      .findOneAndUpdate(
        { key: SINGLETON_KEY },
        { $set: set, $setOnInsert: { key: SINGLETON_KEY } },
        { new: true, upsert: true, setDefaultsOnInsert: true },
      )
      .exec();

    return this.publicConfig();
  }
}
