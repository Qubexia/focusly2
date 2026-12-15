import 'package:flutter_test/flutter_test.dart';
import 'package:zakerly/core/localization/app_l10n.dart';
import 'package:zakerly/features/children/data/child_models.dart';
import 'package:zakerly/features/children/data/children_repository.dart';
import 'package:zakerly/features/children/presentation/cubit/child_detail_cubit.dart';
import 'package:zakerly/features/children/presentation/cubit/children_cubit.dart';
import 'package:zakerly/features/schedules/data/datasources/schedules_remote_datasource.dart';
import 'package:zakerly/features/schedules/data/models/schedule_model.dart';
import 'package:zakerly/features/subjects/data/models/subject_model.dart';
import 'package:zakerly/features/subjects/data/repositories/subjects_repository.dart';

Map<String, dynamic> _overviewJson({List<String> doneToday = const []}) => {
  'child': {
    '_id': 'c1',
    'name': 'Sara',
    'grade': 'Grade 4',
    'color': '#22A06B',
  },
  'subjects': [
    {
      '_id': 'sub1',
      'name': 'Math',
      'childId': 'c1',
      'dailyTargetMinutes': 30,
      'progressPercent': 40,
      'isArchived': false,
    },
  ],
  'schedules': [
    {
      '_id': 'sch1',
      'subjectId': 'sub1',
      'title': 'Math lesson',
      'startAt': '2026-06-01T15:00:00.000Z',
      'endAt': '2026-06-01T16:00:00.000Z',
      'daysOfWeek': [1, 3],
      'entryType': 'lesson',
      'location': 'Center',
      'teacherName': 'Mr. Adel',
      'childId': 'c1',
      'reminderMinutesBefore': 15,
      'reminderEnabled': true,
      'isActive': true,
    },
  ],
  'today': {'date': '2026-06-01', 'doneScheduleIds': doneToday},
  'adherence': {
    'expected': 4,
    'completed': 3,
    'percent': 75,
    'days': [
      {'date': '2026-05-26', 'expected': 1, 'completed': 1},
    ],
  },
};

class _FakeChildren implements ChildrenRepository {
  int overviewCalls = 0;
  bool deleted = false;
  List<String> doneToday = const [];

  @override
  Future<ChildOverviewModel> getOverview(String id) async {
    overviewCalls++;
    return ChildOverviewModel.fromJson(_overviewJson(doneToday: doneToday));
  }

  @override
  Future<void> deleteChild(String id) async => deleted = true;

  @override
  Future<List<ChildModel>> getChildren() async => [
    ChildModel.fromJson(const {'_id': 'c1', 'name': 'Sara'}),
  ];

  @override
  Future<ChildModel> createChild({
    required String name,
    String? grade,
    String? color,
  }) async => ChildModel.fromJson({'_id': 'c2', 'name': name, 'grade': grade});

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSubjects implements SubjectsRepository {
  final List<Map<String, Object?>> created = [];

  @override
  Future<SubjectModel> createSubject({
    required String name,
    String? color,
    String? icon,
    required int dailyTargetMinutes,
    String? goalType,
    List<int>? goalDays,
    String? kind,
    String? description,
    String? childId,
  }) async {
    created.add({'name': name, 'childId': childId, 'color': color});
    return SubjectModel.fromJson({
      '_id': 'new',
      'name': name,
      'childId': childId,
      'dailyTargetMinutes': dailyTargetMinutes,
      'progressPercent': 0,
      'isArchived': false,
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSchedules implements SchedulesRemoteDataSource {
  final List<Map<String, Object?>> created = [];
  final List<Map<String, Object?>> completed = [];
  final List<String> deletedIds = [];

  @override
  Future<StudyScheduleModel> createSchedule({
    required String subjectId,
    required String title,
    required DateTime startAt,
    DateTime? endAt,
    required List<int> daysOfWeek,
    int reminderMinutesBefore = 15,
    bool reminderEnabled = true,
    String? entryType,
    String? location,
    String? teacherName,
  }) async {
    created.add({
      'subjectId': subjectId,
      'entryType': entryType,
      'location': location,
      'teacherName': teacherName,
      'days': daysOfWeek,
    });
    return StudyScheduleModel(
      id: 'x',
      subjectId: subjectId,
      title: title,
      startAt: startAt,
      daysOfWeek: daysOfWeek,
      reminderMinutesBefore: reminderMinutesBefore,
      reminderEnabled: reminderEnabled,
      isActive: true,
    );
  }

  @override
  Future<int> completeSchedule({
    required String id,
    required String date,
  }) async {
    completed.add({'id': id, 'date': date});
    return 0;
  }

  @override
  Future<void> deleteSchedule(String id) async => deletedIds.add(id);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('models', () {
    test('parses the overview with timetable details and follow-up', () {
      final overview = ChildOverviewModel.fromJson(
        _overviewJson(doneToday: ['sch1']),
      );
      expect(overview.child.name, 'Sara');
      expect(overview.child.initial, 'S');
      expect(overview.subjects.single.childId, 'c1');
      final entry = overview.schedules.single;
      expect(entry.isLesson, isTrue);
      expect(entry.location, 'Center');
      expect(entry.teacherName, 'Mr. Adel');
      expect(entry.childId, 'c1');
      expect(overview.adherence.percent, 75);
      expect(overview.adherence.days.single.completed, 1);
      expect(overview.doneTodayIds, {'sch1'});
    });

    test('reads schedule times in local time, not UTC', () {
      final entry = StudyScheduleModel.fromJson(const {
        '_id': 'a',
        'subjectId': 's',
        'title': 't',
        'startAt': '2026-06-01T15:00:00.000Z',
        'daysOfWeek': [1],
      });
      expect(entry.startAt.isUtc, isFalse);
      expect(entry.startAt, DateTime.utc(2026, 6, 1, 15).toLocal());
      // Older rows have no entry type: they are study sessions.
      expect(entry.entryType, 'study');
      expect(entry.location, isNull);
    });

    test('treats a missing percent as no data', () {
      final adherence = AdherenceModel.fromJson(const {
        'expected': 0,
        'completed': 0,
        'percent': null,
        'days': [],
      });
      expect(adherence.percent, isNull);
    });
  });

  group('ChildDetailCubit', () {
    late _FakeChildren children;
    late _FakeSubjects subjects;
    late _FakeSchedules schedules;
    late ChildDetailCubit cubit;

    setUp(() {
      children = _FakeChildren();
      subjects = _FakeSubjects();
      schedules = _FakeSchedules();
      cubit = ChildDetailCubit(
        childId: 'c1',
        children: children,
        subjects: subjects,
        schedules: schedules,
      );
    });

    tearDown(() => cubit.close());

    test('adds a subject that belongs to the child', () async {
      await cubit.load();
      final ok = await cubit.addSubject(name: '  Science ', color: '#123456');
      expect(ok, isTrue);
      expect(subjects.created.single, {
        'name': 'Science',
        'childId': 'c1',
        'color': '#123456',
      });
      expect(children.overviewCalls, 2); // reloaded after saving
      expect(cubit.state.feedback, AppL10n.current.childSubjectAdded);
    });

    test('adds a lesson with place and teacher', () async {
      await cubit.load();
      final ok = await cubit.addEntry(
        ChildEntryDraft(
          subjectId: 'sub1',
          title: 'Math lesson',
          startAt: DateTime(2026, 6, 1, 18),
          endAt: DateTime(2026, 6, 1, 19),
          daysOfWeek: const [1, 3],
          reminderMinutesBefore: 15,
          reminderEnabled: true,
          entryType: 'lesson',
          location: 'Center',
          teacherName: 'Mr. Adel',
        ),
      );
      expect(ok, isTrue);
      expect(schedules.created.single, {
        'subjectId': 'sub1',
        'entryType': 'lesson',
        'location': 'Center',
        'teacherName': 'Mr. Adel',
        'days': [1, 3],
      });
      expect(cubit.state.feedback, AppL10n.current.childEntryAdded);
    });

    test("marks today's session done with the local date", () async {
      await cubit.load();
      children.doneToday = ['sch1'];
      await cubit.markDone('sch1', now: DateTime(2026, 6, 1, 20, 30));
      expect(schedules.completed.single, {'id': 'sch1', 'date': '2026-06-01'});
      expect(cubit.state.overview!.doneTodayIds, {'sch1'});
    });

    test('removing the child closes the page', () async {
      await cubit.load();
      expect(await cubit.removeChild(), isTrue);
      expect(children.deleted, isTrue);
      expect(cubit.state.removed, isTrue);
    });
  });

  group('ChildrenCubit', () {
    test('loads and adds children', () async {
      final cubit = ChildrenCubit(repository: _FakeChildren());
      await cubit.load();
      expect(cubit.state.children.map((c) => c.name), ['Sara']);
      final child = await cubit.create(name: 'Omar', grade: 'Grade 2');
      expect(child?.name, 'Omar');
      expect(cubit.state.children.map((c) => c.name), ['Sara', 'Omar']);
      expect(cubit.state.feedback, AppL10n.current.childrenCreated('Omar'));
      await cubit.close();
    });
  });

  test('dayKey pads month and day', () {
    expect(dayKey(DateTime(2026, 3, 7)), '2026-03-07');
  });
}
