import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { ArrayMaxSize, IsArray, IsInt, IsOptional, Max, Min } from 'class-validator';

export class SubmitQuizAttemptDto {
  /** Selected option index per question, in order; -1 = skipped. */
  @ApiProperty({ example: [0, 2, -1, 1] })
  @IsArray()
  @ArrayMaxSize(50)
  @IsInt({ each: true })
  @Min(-1, { each: true })
  @Max(10, { each: true })
  answers!: number[];

  @ApiPropertyOptional({ example: 95 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(86_400)
  durationSec?: number;
}
