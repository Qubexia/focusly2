import {
  BadRequestException,
  Controller,
  HttpCode,
  HttpException,
  HttpStatus,
  Post,
  UploadedFile,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { ApiConsumes, ApiTags } from '@nestjs/swagger';

import { CurrentUser, CurrentUserPayload } from '../../common/decorators/current-user.decorator';

import { AiFilesService } from './ai-files.service';
import { AiSourceKind, resolveSourceMime } from './ai-job-types';
import { AiSettingsService, MAX_AUDIO_MAX_MB } from './ai-settings.service';

const MB = 1024 * 1024;
const MAX_PDF_BYTES = 25 * MB;
const MAX_IMAGE_BYTES = 12 * MB;

/** Minimal shape of a Multer in-memory file (avoids needing @types/multer). */
interface UploadedSource {
  originalname: string;
  mimetype: string;
  size: number;
  buffer: Buffer;
}

@ApiTags('AI')
@Controller({ path: 'ai/files', version: '1' })
export class AiFilesController {
  constructor(
    private readonly aiFiles: AiFilesService,
    private readonly aiSettings: AiSettingsService,
  ) {}

  /** Uploads one AI source: a PDF, a photo of notes, or a lesson recording. */
  @Post()
  @HttpCode(HttpStatus.CREATED)
  @ApiConsumes('multipart/form-data')
  @UseInterceptors(FileInterceptor('file', { limits: { fileSize: MAX_AUDIO_MAX_MB * MB } }))
  async upload(
    @CurrentUser() user: CurrentUserPayload,
    @UploadedFile() file?: UploadedSource,
  ): Promise<{ fileId: string; kind: AiSourceKind; contentType: string; sizeBytes: number }> {
    if (!file) {
      throw new BadRequestException('No file was uploaded.');
    }
    const resolved = resolveSourceMime(file.mimetype, file.originalname);
    if (!resolved) {
      throw new BadRequestException({
        code: 'UNSUPPORTED_FILE',
        message:
          'Only PDF, image (JPG, PNG, WEBP, HEIC) and audio (MP3, M4A, WAV, OGG, AAC) files are supported.',
      });
    }

    const limit = await this.limitFor(resolved.kind);
    if (file.size > limit) {
      throw new HttpException(
        {
          code: resolved.kind === 'audio' ? 'AUDIO_TOO_LARGE' : 'FILE_TOO_LARGE',
          message: `File too large (max ${Math.round(limit / MB)} MB).`,
          maxBytes: limit,
        },
        HttpStatus.PAYLOAD_TOO_LARGE,
      );
    }

    const fileId = await this.aiFiles.store({
      userId: user.id,
      filename: file.originalname || `source.${resolved.mime.split('/')[1]}`,
      contentType: resolved.mime,
      buffer: file.buffer,
    });

    return { fileId, kind: resolved.kind, contentType: resolved.mime, sizeBytes: file.size };
  }

  private async limitFor(kind: AiSourceKind): Promise<number> {
    switch (kind) {
      case 'audio':
        return (await this.aiSettings.resolve()).audioMaxMb * MB;
      case 'image':
        return MAX_IMAGE_BYTES;
      default:
        return MAX_PDF_BYTES;
    }
  }
}
