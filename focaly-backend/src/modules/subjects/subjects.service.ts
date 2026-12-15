import { Injectable, NotFoundException } from '@nestjs/common';
import { EventBus } from '@nestjs/cqrs';

import { ERROR_CODES } from '../../common/dto/api-response';
import { ChildrenRepository } from '../children/children.repository';
import { UsersRepository } from '../users/users.repository';

import { ChaptersRepository } from './chapters.repository';
import { CreateSubjectDto, UpdateSubjectDto } from './dto';
import { SubjectKindFilter, SubjectsRepository } from './subjects.repository';

@Injectable()
export class SubjectsService {
  constructor(
    private readonly subjectsRepository: SubjectsRepository,
    private readonly chaptersRepository: ChaptersRepository,
    private readonly eventBus: EventBus,
    private readonly usersRepository: UsersRepository,
    private readonly childrenRepository: ChildrenRepository,
  ) {}

  /** Throws NotFound unless [childId] is one of the user's children. */
  private async assertOwnsChild(userId: string, childId: string): Promise<void> {
    const child = await this.childrenRepository.findOwned(userId, childId);
    if (!child) {
      throw new NotFoundException({
        code: ERROR_CODES.NOT_FOUND,
        message: 'Child was not found.',
      });
    }
  }

  async create(userId: string, dto: CreateSubjectDto) {
    const user = await this.usersRepository.findActiveById(userId);
    if (!user) {
      throw new NotFoundException({
        code: ERROR_CODES.NOT_FOUND,
        message: 'User was not found.',
      });
    }

    if (dto.childId) await this.assertOwnsChild(userId, dto.childId);

    return this.subjectsRepository.create({
      userId,
      ...dto,
      childId: dto.childId ?? null,
      description: dto.description?.trim() || null,
    });
  }

  async findAll(
    userId: string,
    includeArchived = false,
    kind: SubjectKindFilter = 'academic',
    childId?: string,
  ) {
    if (childId) await this.assertOwnsChild(userId, childId);
    return this.subjectsRepository.findAllByUser(userId, includeArchived, kind, childId ?? null);
  }

  async findOne(userId: string, id: string) {
    const subject = await this.subjectsRepository.findActiveById(userId, id);
    if (!subject) {
      throw new NotFoundException({
        code: ERROR_CODES.NOT_FOUND,
        message: 'Subject was not found.',
      });
    }
    return subject;
  }

  async update(userId: string, id: string, dto: UpdateSubjectDto) {
    const subject = await this.subjectsRepository.findActiveById(userId, id);
    if (!subject) {
      throw new NotFoundException({
        code: ERROR_CODES.NOT_FOUND,
        message: 'Subject was not found.',
      });
    }

    const updated = await this.subjectsRepository.updateById(id, {
      $set: {
        ...(dto.name !== undefined && { name: dto.name }),
        ...(dto.color !== undefined && { color: dto.color }),
        ...(dto.icon !== undefined && { icon: dto.icon }),
        ...(dto.dailyTargetMinutes !== undefined && { dailyTargetMinutes: dto.dailyTargetMinutes }),
        ...(dto.goalType !== undefined && { goalType: dto.goalType }),
        ...(dto.goalDays !== undefined && { goalDays: dto.goalDays }),
        ...(dto.isArchived !== undefined && { isArchived: dto.isArchived }),
        ...(dto.kind !== undefined && { kind: dto.kind }),
        ...(dto.description !== undefined && { description: dto.description.trim() || null }),
      },
    });
    if (!updated) {
      throw new NotFoundException({
        code: ERROR_CODES.NOT_FOUND,
        message: 'Subject was not found.',
      });
    }
    return updated;
  }

  async remove(userId: string, id: string): Promise<void> {
    const subject = await this.subjectsRepository.findActiveById(userId, id);
    if (!subject) {
      throw new NotFoundException({
        code: ERROR_CODES.NOT_FOUND,
        message: 'Subject was not found.',
      });
    }

    await this.chaptersRepository.deleteBySubject(id);
    await this.subjectsRepository.softDelete(id);
  }

  async getProgress(userId: string, subjectId: string) {
    await this.findOne(userId, subjectId);
    const stats = await this.chaptersRepository.getStats(subjectId);
    return {
      progressPercent: stats.total > 0 ? Math.round((stats.completed / stats.total) * 100) : 0,
      chaptersTotal: stats.total,
      chaptersCompleted: stats.completed,
    };
  }
}
