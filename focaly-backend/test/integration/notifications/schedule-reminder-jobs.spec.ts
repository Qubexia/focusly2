import { MongoMemoryServer } from 'mongodb-memory-server';
import mongoose, { Model, Types } from 'mongoose';

import { NotificationJobsRepository } from '../../../src/modules/notifications/notification-jobs.repository';
import {
  NotificationJob,
  NotificationJobDocument,
  NotificationJobSchema,
} from '../../../src/modules/notifications/schemas/notification-job.schema';

/**
 * Real MongoDB: the API and the worker both run the reminder crons, so "one
 * reminder per session" rests on the unique index and the atomic claim.
 */
describe('Schedule reminder jobs (real MongoDB)', () => {
  let mongod: MongoMemoryServer;
  let model: Model<NotificationJobDocument>;
  let jobs: NotificationJobsRepository;
  const userId = new Types.ObjectId().toHexString();

  beforeAll(async () => {
    mongod = await MongoMemoryServer.create();
    await mongoose.connect(mongod.getUri());
    model = mongoose.model(
      NotificationJob.name,
      NotificationJobSchema,
    ) as unknown as Model<NotificationJobDocument>;
    await model.createIndexes();
    jobs = new NotificationJobsRepository(model);
  }, 120_000);

  afterAll(async () => {
    await mongoose.disconnect();
    await mongod.stop();
  });

  const job = (refType: string, refId: string) => ({
    userId,
    refType,
    refId,
    category: 'reminder',
    scheduledAt: new Date(),
    title: 't',
    body: 'b',
  });

  it('allows one pending reminder per schedule', async () => {
    const refId = new Types.ObjectId().toHexString();
    await jobs.create(job('study_schedule', refId));
    await expect(jobs.create(job('study_schedule', refId))).rejects.toMatchObject({ code: 11000 });

    // Once queued or cancelled, the next one can be planned.
    await jobs.cancelByRef('study_schedule', refId);
    await expect(jobs.create(job('study_schedule', refId))).resolves.toBeDefined();
  });

  it('leaves planned items free to have several pending jobs', async () => {
    const refId = new Types.ObjectId().toHexString();
    await jobs.create(job('planned_item', refId));
    await expect(jobs.create(job('planned_item', refId))).resolves.toBeDefined();
  });

  it('lets exactly one caller claim a pending job', async () => {
    const created = await jobs.create(job('study_schedule', new Types.ObjectId().toHexString()));
    const id = String(created._id);
    const results = await Promise.all(Array.from({ length: 10 }, () => jobs.claimPending(id)));
    expect(results.filter(Boolean)).toHaveLength(1);
  });

  it('lists schedules that still have a pending reminder', async () => {
    const refId = new Types.ObjectId().toHexString();
    await model.deleteMany({});
    await jobs.create(job('study_schedule', refId));
    const pending = await jobs.pendingRefIds('study_schedule');
    expect([...pending]).toEqual([refId]);
  });
});
