import { ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsArray,
  IsBoolean,
  IsIn,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

export class UpdateSubjectDto {
  @ApiPropertyOptional({ example: 'Physics 101' })
  @IsOptional()
  @IsString()
  name?: string;

  @ApiPropertyOptional({ example: '#FF5733' })
  @IsOptional()
  @IsString()
  color?: string;

  @ApiPropertyOptional({ example: 'book' })
  @IsOptional()
  @IsString()
  icon?: string;

  @ApiPropertyOptional({ example: 60 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  @Max(1440)
  dailyTargetMinutes?: number;

  @ApiPropertyOptional({ example: 'daily', enum: ['daily', 'weekly'] })
  @IsOptional()
  @IsIn(['daily', 'weekly'])
  goalType?: 'daily' | 'weekly';

  @ApiPropertyOptional({ example: [0, 1, 2], description: 'Days of week 0=Sun..6=Sat' })
  @IsOptional()
  @IsArray()
  @IsInt({ each: true })
  @Min(0, { each: true })
  @Max(6, { each: true })
  goalDays?: number[];

  @ApiPropertyOptional({ example: false })
  @IsOptional()
  @IsBoolean()
  isArchived?: boolean;

  @ApiPropertyOptional({ example: 'skill', enum: ['academic', 'skill'] })
  @IsOptional()
  @IsIn(['academic', 'skill'])
  kind?: 'academic' | 'skill';

  @ApiPropertyOptional({ example: 'Learn to read music and play simple songs.' })
  @IsOptional()
  @IsString()
  @MaxLength(1000)
  description?: string;
}
