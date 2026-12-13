import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { ChildrenRepository } from './children.repository';
import { Child, ChildSchema } from './schemas/child.schema';

/**
 * Child storage only. Subjects and schedules import this to check that a child
 * belongs to the caller; the API module builds on it without a cycle.
 */
@Module({
  imports: [MongooseModule.forFeature([{ name: Child.name, schema: ChildSchema }])],
  providers: [ChildrenRepository],
  exports: [ChildrenRepository],
})
export class ChildrenCoreModule {}
