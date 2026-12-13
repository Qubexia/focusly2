import { Injectable, NotFoundException } from '@nestjs/common';
import { EventBus } from '@nestjs/cqrs';

import { ERROR_CODES } from '../../common/dto/api-response';
import { ChapterCompletedEvent } from '../../shared/events/chapter-completed.event';
import { PointsService } from '../points/points.service';

import { ChaptersRepository } from './chapters.repository';
import { CreateChapterDto, UpdateChapterDto } from './dto';
import { SubjectsRepository } from './subjects.repository';

@Injectable()
export class ChaptersService {
  constructor(
    private readonly chaptersRepository: ChaptersRepository,
    private readonly subjectsRepository: SubjectsRepository,
    private readonly pointsService: PointsService,
    private readonly eventBus: EventBus,
  ) {}

  /** Throws NotFound unless [subjectId] belongs to [userId]. */
  private async assertOwnsSubject(userId: string, subjectId: string): Promise<void> {
    const subject = await this.subjectsRepository.findActiveById(userId, subjectId);
    if (!subject) {
      throw new NotFoundException({
        code: ERROR_CODES.NOT_FOUND,
        message: 'Subject was not found.',
      });
    }
  }

  async create(userId: string, subjectId: string, dto: CreateChapterDto) {
    await this.assertOwnsSubject(userId, subjectId);
    return this.chaptersRepository.create({
      subjectId,
      userId,
      title: dto.title,
      order: dto.order,
    });
  }

  async findAll(userId: string, subjectId: string) {
    await this.assertOwnsSubject(userId, subjectId);
    return this.chaptersRepository.findBySubject(subjectId);
  }

  /**
   * Updates a chapter. The response is the chapter plus `pointsEarned`: the
   * points added by this call (non-zero only the first time it is completed).
   */
  async update(userId: string, subjectId: string, chapterId: string, dto: UpdateChapterDto) {
    await this.assertOwnsSubject(userId, subjectId);
    const chapter = await this.chaptersRepository.findById(subjectId, chapterId);
    if (!chapter) {
      return null;
    }

    const update: Record<string, unknown> = {};
    if (dto.title !== undefined) update.title = dto.title;
    if (dto.order !== undefined) update.order = dto.order;
    if (dto.completed !== undefined) {
      update.completed = dto.completed;
      update.completedAt = dto.completed ? new Date() : null;
    }

    const updated = await this.chaptersRepository.updateById(chapterId, update);
    if (!updated) return null;

    let pointsEarned = 0;
    if (dto.completed === true && (await this.chaptersRepository.claimPoints(chapterId))) {
      pointsEarned = await this.pointsService.award(userId, 'chapter');
    }
    if (dto.completed !== undefined) {
      this.eventBus.publish(new ChapterCompletedEvent(userId, subjectId, chapterId, dto.completed));
    }
    return { ...updated.toObject(), pointsEarned };
  }
}
