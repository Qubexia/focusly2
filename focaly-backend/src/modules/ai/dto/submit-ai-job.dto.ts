import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsIn,
  IsInt,
  IsMongoId,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

import { AI_JOB_TYPES, AiJobType } from '../ai-job-types';

export class SubmitAiJobDto {
  @ApiProperty({ enum: AI_JOB_TYPES, example: 'quiz' })
  @IsIn(AI_JOB_TYPES)
  type!: AiJobType;

  @ApiProperty({ example: '64afc1e2...' })
  @IsMongoId()
  subjectId!: string;

  @ApiPropertyOptional({ example: '64afc1e2...' })
  @IsOptional()
  @IsMongoId()
  chapterId?: string;

  /** Ids returned by POST /ai/files (PDF, image or audio). */
  @ApiPropertyOptional({ example: ['64b7f0c2c1a2b3d4e5f60718'] })
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(10)
  @IsString({ each: true })
  fileIds?: string[];

  /** Legacy name for GridFS PDF ids; treated like fileIds. */
  @ApiPropertyOptional()
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(10)
  @IsString({ each: true })
  pdfKeys?: string[];

  /** Reuse the sources of an earlier job of yours ("quiz me on this file"). */
  @ApiPropertyOptional({ example: '64afc1e2...' })
  @IsOptional()
  @IsMongoId()
  sourceJobId?: string;

  /** A question to explain/solve, or what to focus on. */
  @ApiPropertyOptional({ example: 'اشرح لي قانون نيوتن الثاني' })
  @IsOptional()
  @IsString()
  @MaxLength(1000)
  prompt?: string;

  @ApiPropertyOptional({ example: 'auto', description: 'auto | ar | en | fr' })
  @IsOptional()
  @IsIn(['auto', 'ar', 'en', 'fr'])
  language?: string;

  @ApiPropertyOptional({ example: 'medium', description: 'short | medium | long (study_pack)' })
  @IsOptional()
  @IsIn(['short', 'medium', 'long', 'detailed'])
  detailLevel?: string;

  @ApiPropertyOptional({ example: 10, description: 'quiz / exam_questions only' })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(3)
  @Max(25)
  questionCount?: number;
}
