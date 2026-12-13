import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { ChildrenCoreModule } from '../children/children-core.module';
import { PointsModule } from '../points/points.module';
import { SubjectsModule } from '../subjects/subjects.module';

import { ScheduleCompletion, ScheduleCompletionSchema } from './schemas/schedule-completion.schema';
import { StudySchedule, StudyScheduleSchema } from './schemas/study-schedule.schema';
import { StudySchedulesController } from './study-schedules.controller';
import { StudySchedulesRepository } from './study-schedules.repository';
import { StudySchedulesService } from './study-schedules.service';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: StudySchedule.name, schema: StudyScheduleSchema },
      { name: ScheduleCompletion.name, schema: ScheduleCompletionSchema },
    ]),
    PointsModule,
    SubjectsModule,
    ChildrenCoreModule,
  ],
  controllers: [StudySchedulesController],
  providers: [StudySchedulesService, StudySchedulesRepository],
  exports: [StudySchedulesService, StudySchedulesRepository],
})
export class StudySchedulesModule {}
