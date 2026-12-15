import '../datasources/subjects_remote_datasource.dart';
import '../models/chapter_model.dart';
import '../models/subject_model.dart';
import '../models/subject_progress_model.dart';

class SubjectsRepository {
  final SubjectsRemoteDataSource _remoteDataSource;

  SubjectsRepository({SubjectsRemoteDataSource? remoteDataSource})
    : _remoteDataSource = remoteDataSource ?? SubjectsRemoteDataSource();

  /// [kind] is 'academic' (default), 'skill' or 'all'. Pickers that list
  /// every subject the user studies (AI, schedules, focus timer) pass 'all'.
  Future<List<SubjectModel>> getSubjects({
    bool includeArchived = false,
    String kind = 'academic',
    String? childId,
  }) {
    return _remoteDataSource.getSubjects(
      includeArchived: includeArchived,
      kind: kind,
      childId: childId,
    );
  }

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
  }) {
    return _remoteDataSource.createSubject(
      name: name,
      color: color,
      icon: icon,
      dailyTargetMinutes: dailyTargetMinutes,
      goalType: goalType,
      goalDays: goalDays,
      kind: kind,
      description: description,
      childId: childId,
    );
  }

  Future<SubjectModel> updateSubject({
    required String id,
    required String name,
    String? color,
    String? icon,
    required int dailyTargetMinutes,
    String? goalType,
    List<int>? goalDays,
    String? description,
  }) {
    return _remoteDataSource.updateSubject(
      id: id,
      name: name,
      color: color,
      icon: icon,
      dailyTargetMinutes: dailyTargetMinutes,
      goalType: goalType,
      goalDays: goalDays,
      description: description,
    );
  }

  Future<SubjectModel> getSubjectById(String id) {
    return _remoteDataSource.getSubjectById(id);
  }

  Future<SubjectProgressModel> getSubjectProgress(String id) {
    return _remoteDataSource.getSubjectProgress(id);
  }

  Future<List<ChapterModel>> getSubjectChapters(String id) {
    return _remoteDataSource.getSubjectChapters(id);
  }

  Future<ChapterModel> createChapter({
    required String subjectId,
    required String title,
    int? order,
  }) {
    return _remoteDataSource.createChapter(
      subjectId: subjectId,
      title: title,
      order: order,
    );
  }

  Future<ChapterModel> updateChapter({
    required String subjectId,
    required String chapterId,
    String? title,
    int? order,
    bool? completed,
  }) {
    return _remoteDataSource.updateChapter(
      subjectId: subjectId,
      chapterId: chapterId,
      title: title,
      order: order,
      completed: completed,
    );
  }

  Future<void> deleteSubject(String id) {
    return _remoteDataSource.deleteSubject(id);
  }
}
