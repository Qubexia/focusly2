import { MongoMemoryServer } from 'mongodb-memory-server';
import mongoose, { Model, Types } from 'mongoose';

import {
  ScheduleCompletion,
  ScheduleCompletionDocument,
  ScheduleCompletionSchema,
} from '../../../src/modules/study-schedules/schemas/schedule-completion.schema';
import {
  StudySchedule,
  StudyScheduleDocument,
  StudyScheduleSchema,
} from '../../../src/modules/study-schedules/schemas/study-schedule.schema';
import { StudySchedulesRepository } from '../../../src/modules/study-schedules/study-schedules.repository';
import { ChaptersRepository } from '../../../src/modules/subjects/chapters.repository';
import {
  Chapter,
  ChapterDocument,
  ChapterSchema,
} from '../../../src/modules/subjects/schemas/chapter.schema';
import {
  Subject,
  SubjectDocument,
  SubjectSchema,
} from '../../../src/modules/subjects/schemas/subject.schema';
import { SubjectsRepository } from '../../../src/modules/subjects/subjects.repository';

/**
 * Real MongoDB: "points are awarded at most once" depends on the atomicity of
 * the update/upsert calls themselves, which mocks cannot prove.
 */
describe('Study points idempotency and skill filter (real MongoDB)', () => {
  let mongod: MongoMemoryServer;
  let subjectModel: Model<SubjectDocument>;
  let chapterModel: Model<ChapterDocument>;
  let completionModel: Model<ScheduleCompletionDocument>;
  let chapters: ChaptersRepository;
  let subjects: SubjectsRepository;
  let schedules: StudySchedulesRepository;
  const userId = new Types.ObjectId().toHexString();

  beforeAll(async () => {
    mongod = await MongoMemoryServer.create();
    await mongoose.connect(mongod.getUri());
    subjectModel = mongoose.model(Subject.name, SubjectSchema) as unknown as Model<SubjectDocument>;
    chapterModel = mongoose.model(Chapter.name, ChapterSchema) as unknown as Model<ChapterDocument>;
    completionModel = mongoose.model(
      ScheduleCompletion.name,
      ScheduleCompletionSchema,
    ) as unknown as Model<ScheduleCompletionDocument>;
    const scheduleModel = mongoose.model(
      StudySchedule.name,
      StudyScheduleSchema,
    ) as unknown as Model<StudyScheduleDocument>;
    await completionModel.syncIndexes();
    chapters = new ChaptersRepository(chapterModel);
    subjects = new SubjectsRepository(subjectModel);
    schedules = new StudySchedulesRepository(scheduleModel, completionModel);
  });

  afterAll(async () => {
    await mongoose.disconnect();
    await mongod.stop();
  });

  beforeEach(async () => {
    await Promise.all([
      subjectModel.deleteMany({}),
      chapterModel.deleteMany({}),
      completionModel.deleteMany({}),
    ]);
  });

  it('lets exactly one of many concurrent claims win for a completed chapter', async () => {
    const ch = await chapterModel.create({
      subjectId: new Types.ObjectId(),
      userId,
      title: 'Lesson 1',
      completed: true,
    });

    const results = await Promise.all(
      Array.from({ length: 10 }, () => chapters.claimPoints(String(ch._id))),
    );

    expect(results.filter(Boolean)).toHaveLength(1);
    // Un-tick and re-tick: still claimed.
    await chapters.updateById(String(ch._id), { completed: false });
    await chapters.updateById(String(ch._id), { completed: true });
    await expect(chapters.claimPoints(String(ch._id))).resolves.toBe(false);
  });

  it('never claims points for a chapter that is not completed', async () => {
    const ch = await chapterModel.create({
      subjectId: new Types.ObjectId(),
      userId,
      title: 'Lesson 2',
    });
    await expect(chapters.claimPoints(String(ch._id))).resolves.toBe(false);
  });

  it('reports a schedule day as new exactly once, even under concurrency', async () => {
    const scheduleId = new Types.ObjectId().toHexString();

    const results = await Promise.all(
      Array.from({ length: 10 }, () =>
        schedules.upsertCompletion(userId, scheduleId, '2026-12-13'),
      ),
    );

    expect(results.filter(Boolean)).toHaveLength(1);
    await expect(schedules.upsertCompletion(userId, scheduleId, '2026-12-13')).resolves.toBe(false);
    await expect(schedules.upsertCompletion(userId, scheduleId, '2026-12-14')).resolves.toBe(true);
    expect(await completionModel.countDocuments({})).toBe(2);
  });

  it('keeps skill courses out of the default subject list', async () => {
    await subjectModel.create({ userId, name: 'Physics' });
    await subjectModel.create({ userId, name: 'Guitar', kind: 'skill', description: 'Chords' });
    // A document written before `kind` existed.
    await subjectModel.collection.insertOne({
      userId: new Types.ObjectId(userId),
      name: 'Legacy math',
      isArchived: false,
      createdAt: new Date(),
    });

    const names = async (kind?: 'academic' | 'skill' | 'all') =>
      (await subjects.findAllByUser(userId, false, kind)).map((s) => s.name).sort();

    expect(await names()).toEqual(['Legacy math', 'Physics']);
    expect(await names('skill')).toEqual(['Guitar']);
    expect(await names('all')).toEqual(['Guitar', 'Legacy math', 'Physics']);
  });
});
