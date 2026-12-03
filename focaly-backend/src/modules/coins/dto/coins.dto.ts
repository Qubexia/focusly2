import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  IsBoolean,
  IsInt,
  IsMongoId,
  IsNotEmpty,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  NotEquals,
  ValidateIf,
} from 'class-validator';

export class ListCoinTransactionsQueryDto {
  @ApiPropertyOptional({ default: 20, maximum: 100 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100)
  limit?: number;

  @ApiPropertyOptional({ description: '`nextCursor` from the previous page' })
  @IsOptional()
  @IsMongoId()
  cursor?: string;
}

export class CreateCoinPackageDto {
  @ApiProperty({ example: 'باقة البداية' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(60)
  nameAr!: string;

  @ApiProperty({ example: 'Starter' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(60)
  nameEn!: string;

  @ApiProperty({ example: 100 })
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(1_000_000)
  coins!: number;

  @ApiProperty({ example: 5000, description: 'Smallest currency unit (piastres)' })
  @Type(() => Number)
  @IsInt()
  @Min(100)
  @Max(100_000_000)
  priceCents!: number;

  @ApiPropertyOptional({ example: 'الأكثر مبيعاً' })
  @IsOptional()
  @ValidateIf((_, value) => value !== null)
  @IsString()
  @MaxLength(30)
  badge?: string | null;

  @ApiPropertyOptional({ default: 0 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  sortOrder?: number;

  @ApiPropertyOptional({ default: true })
  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}

export class UpdateCoinPackageDto {
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(60)
  nameAr?: string;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(60)
  nameEn?: string;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(1_000_000)
  coins?: number;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(100)
  @Max(100_000_000)
  priceCents?: number;

  @IsOptional()
  @ValidateIf((_, value) => value !== null)
  @IsString()
  @MaxLength(30)
  badge?: string | null;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  sortOrder?: number;

  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}

export class AdjustCoinsDto {
  @ApiProperty({ example: 50, description: 'Positive adds, negative removes. Never below zero.' })
  @Type(() => Number)
  @IsInt()
  @NotEquals(0)
  @Min(-1_000_000)
  @Max(1_000_000)
  amount!: number;

  @ApiProperty({ example: 'Compensation for a failed payment' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(300)
  reason!: string;
}
