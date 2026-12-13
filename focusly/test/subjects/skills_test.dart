import 'package:flutter_test/flutter_test.dart';
import 'package:zakerly/core/localization/app_l10n.dart';
import 'package:zakerly/core/services/upload_service.dart';
import 'package:zakerly/features/ai/data/repositories/ai_repository.dart';
import 'package:zakerly/features/subjects/data/models/chapter_model.dart';
import 'package:zakerly/features/subjects/data/models/subject_model.dart';
import 'package:zakerly/features/subjects/data/models/subject_progress_model.dart';
import 'package:zakerly/features/subjects/data/repositories/subjects_repository.dart';
import 'package:zakerly/features/subjects/presentation/cubit/subject_detail_cubit.dart';
import 'package:zakerly/features/subjects/presentation/cubit/subjects_cubit.dart';

const _skillJson = {
  '_id': 's1',
  'name': 'Guitar',
  'kind': 'skill',
  'description': 'Play five songs',
  'dailyTargetMinutes': 30,
  'progressPercent': 0,
  'isArchived': false,
};

class _FakeSubjects implements SubjectsRepository {
  _FakeSubjects({this.pointsOnComplete = 0});

  final int pointsOnComplete;
  final List<String> requestedKinds = [];
  final List<Map<String, Object?>> created = [];

  @override
  Future<List<SubjectModel>> getSubjects({
    bool includeArchived = false,
    String kind = 'academic',
    String? childId,
  }) async {
    requestedKinds.add(kind);
    return [SubjectModel.fromJson(_skillJson)];
  }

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
    created.add({'name': name, 'kind': kind, 'description': description});
    return SubjectModel.fromJson({
      ..._skillJson,
      'name': name,
      'kind': kind,
      'description': description,
    });
  }

  @override
  Future<SubjectModel> getSubjectById(String id) async =>
      SubjectModel.fromJson(_skillJson);

  @override
  Future<SubjectProgressModel> getSubjectProgress(String id) async =>
      const SubjectProgressModel(
        progressPercent: 0,
        chaptersTotal: 1,
        chaptersCompleted: 0,
      );

  @override
  Future<List<ChapterModel>> getSubjectChapters(String id) async => [
        ChapterModel.fromJson(const {
          '_id': 'c1',
          'subjectId': 's1',
          'title': 'Chords',
          'completed': false,
        }),
      ];

  @override
  Future<ChapterModel> updateChapter({
    required String subjectId,
    required String chapterId,
    String? title,
    int? order,
    bool? completed,
  }) async =>
      ChapterModel.fromJson({
        '_id': chapterId,
        'subjectId': subjectId,
        'title': 'Chords',
        'completed': completed ?? false,
        'pointsEarned': pointsOnComplete,
      });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Unused implements AiRepository, UploadService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('models', () {
    test('a subject without kind is academic', () {
      final subject = SubjectModel.fromJson(const {
        '_id': 'a1',
        'name': 'Physics',
        'dailyTargetMinutes': 60,
        'progressPercent': 10,
        'isArchived': false,
      });
      expect(subject.kind, 'academic');
      expect(subject.isSkill, isFalse);
      expect(subject.description, isNull);
    });

    test('parses a skill with its description', () {
      final subject = SubjectModel.fromJson(_skillJson);
      expect(subject.isSkill, isTrue);
      expect(subject.description, 'Play five songs');
    });

    test('chapter pointsEarned defaults to 0', () {
      final plain = ChapterModel.fromJson(const {'_id': 'c', 'title': 't'});
      final rewarded = ChapterModel.fromJson(
        const {'_id': 'c', 'title': 't', 'pointsEarned': 20},
      );
      expect(plain.pointsEarned, 0);
      expect(rewarded.pointsEarned, 20);
    });
  });

  group('SubjectsCubit', () {
    test('a skills cubit lists and creates skills', () async {
      final repo = _FakeSubjects();
      final cubit = SubjectsCubit(repository: repo, kind: 'skill');

      await cubit.loadSubjects();
      await cubit.createSubject(
        name: 'Drawing',
        dailyTargetMinutes: 30,
        description: 'Sketch daily',
      );

      expect(repo.requestedKinds, ['skill']);
      expect(repo.created.single, {
        'name': 'Drawing',
        'kind': 'skill',
        'description': 'Sketch daily',
      });
      expect(cubit.state.feedbackMessage, AppL10n.current.skillsCreateSuccess);
    });

    test('the default cubit stays on academic subjects', () async {
      final repo = _FakeSubjects();
      final cubit = SubjectsCubit(repository: repo);

      await cubit.loadSubjects();
      await cubit.createSubject(name: 'Math', dailyTargetMinutes: 60);

      expect(repo.requestedKinds, ['academic']);
      expect(repo.created.single['kind'], isNull);
    });
  });

  group('SubjectDetailCubit points', () {
    Future<SubjectDetailCubit> loaded(_FakeSubjects repo) async {
      final cubit = SubjectDetailCubit(
        repository: repo,
        aiRepository: _Unused(),
        uploadService: _Unused(),
      );
      await cubit.load('s1');
      return cubit;
    }

    test('shows the points the server awarded for a chapter', () async {
      final cubit = await loaded(_FakeSubjects(pointsOnComplete: 20));

      await cubit.toggleChapter(cubit.state.chapters.single, true);

      expect(cubit.state.feedbackType, SubjectDetailFeedbackType.success);
      expect(cubit.state.feedbackMessage, AppL10n.current.pointsEarnedToast(20));
      expect(cubit.state.progress?.chaptersCompleted, 1);
    });

    test('says nothing when no points were awarded', () async {
      final cubit = await loaded(_FakeSubjects());

      await cubit.toggleChapter(cubit.state.chapters.single, true);

      expect(cubit.state.feedbackType, SubjectDetailFeedbackType.none);
      expect(cubit.state.feedbackMessage, isNull);
    });
  });
}
