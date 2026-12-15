import { Type } from 'class-transformer';
import {
  IsBoolean,
  IsObject,
  ValidateNested,
  IsInt,
  IsOptional,
  IsString,
  Length,
  Max,
  MaxLength,
  Min,
  ValidateIf,
} from 'class-validator';

const MAX_COST = 10_000;

/** Coins per AI feature. Omitted keys keep their current price; 0 makes it free. */
export class AiFeatureCostsDto {
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(MAX_COST)
  study_pack?: number;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(MAX_COST)
  exam_questions?: number;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(MAX_COST)
  quiz?: number;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(MAX_COST)
  explain?: number;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(MAX_COST)
  solve?: number;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(MAX_COST)
  audio_surcharge?: number;
}

export class UpdatePlatformSettingsDto {
  @IsOptional()
  @IsBoolean()
  premiumGatingEnabled?: boolean;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(100)
  freeSubjectLimit?: number;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(1000)
  aiHourlyLimit?: number;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(10000)
  aiMonthlyLimit?: number;

  @IsOptional()
  @IsBoolean()
  maintenanceMode?: boolean;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  maintenanceMessage?: string | null;

  /** Premium monthly price in the smallest currency unit. null → use the env var. */
  @IsOptional()
  @ValidateIf((_, value) => value !== null)
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(100_000_000)
  premiumMonthlyPriceCents?: number | null;

  @IsOptional()
  @ValidateIf((_, value) => value !== null)
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(100_000_000)
  premiumYearlyPriceCents?: number | null;

  /** ISO-4217 code, e.g. EGP. null → use the env var. */
  @IsOptional()
  @ValidateIf((_, value) => value !== null)
  @IsString()
  @Length(3, 3)
  currency?: string | null;

  @IsOptional()
  @IsObject()
  @ValidateNested()
  @Type(() => AiFeatureCostsDto)
  aiFeatureCosts?: AiFeatureCostsDto;

  /** Coins every account receives once. */
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(100_000)
  welcomeCoins?: number;

  /** Points for completing a scheduled study session. */
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(10_000)
  pointsPerSession?: number;

  /** Points for completing a chapter / lesson (once per chapter). */
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(10_000)
  pointsPerChapter?: number;
}
