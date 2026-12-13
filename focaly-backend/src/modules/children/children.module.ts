import { Module } from '@nestjs/common';
import { CqrsModule } from '@nestjs/cqrs';

import { StudySchedulesModule } from '../study-schedules/study-schedules.module';
import { SubjectsModule } from '../subjects/subjects.module';
import { UsersModule } from '../users/users.module';

import { ChildrenCoreModule } from './children-core.module';
import { ChildrenController } from './children.controller';
import { ChildrenService } from './children.service';

/** "Follow your children": child profiles managed from the parent's account. */
@Module({
  imports: [CqrsModule, ChildrenCoreModule, SubjectsModule, StudySchedulesModule, UsersModule],
  controllers: [ChildrenController],
  providers: [ChildrenService],
})
export class ChildrenModule {}
