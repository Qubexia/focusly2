import { Type } from 'class-transformer';
import {
  IsBoolean,
  IsInt,
  IsNumber,
  IsObject,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

export class UpdateAiSettingsDto {
  @IsOptional()
  @IsBoolean()
  enabled?: boolean;

  /** New OpenAI API key. Send an empty string to clear it (fall back to env). */
  @IsOptional()
  @IsString()
  @MaxLength(200)
  apiKey?: string;

  /**
   * OpenAI-compatible base URL (e.g. https://openrouter.ai/api/v1).
   * Send an empty string to clear it (fall back to env / official OpenAI).
   */
  @IsOptional()
  @IsString()
  @MaxLength(300)
  baseUrl?: string;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  model?: string;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  @Min(0)
  @Max(2)
  temperature?: number;

  @IsOptional()
  @IsString()
  @MaxLength(2000)
  systemPrompt?: string;

  /** Extra instructions per job type, e.g. { quiz: "..." }. Empty string clears one. */
  @IsOptional()
  @IsObject()
  promptOverrides?: Record<string, string>;

  /** Largest audio upload accepted, in MB (1–50). */
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(50)
  audioMaxMb?: number;
}

export class TestAiConnectionDto {
  @IsOptional()
  @IsString()
  @MaxLength(200)
  apiKey?: string;
}
