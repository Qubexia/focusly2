import '../datasources/ai_remote_datasource.dart';
import '../models/ai_artifact_model.dart';
import '../models/ai_models.dart';

class AiRepository {
  AiRepository({AiRemoteDataSource? remote})
      : _remote = remote ?? AiRemoteDataSource();

  final AiRemoteDataSource _remote;

  Future<String> submitJob({
    List<String> imageKeys = const [],
    List<String> pdfKeys = const [],
    String? subjectId,
    String? chapterId,
    String? language,
    String? detailLevel,
  }) async {
    final result = await _remote.submitJob(
      imageKeys: imageKeys,
      pdfKeys: pdfKeys,
      subjectId: subjectId,
      chapterId: chapterId,
      language: language,
      detailLevel: detailLevel,
    );
    return (result['jobId'] ?? result['id'] ?? '').toString();
  }

  Future<AiJobModel> getJob(String id) => _remote.getJob(id);

  Future<List<AiArtifactModel>> getArtifacts({
    String? subjectId,
    String? chapterId,
  }) {
    return _remote.getArtifacts(subjectId: subjectId, chapterId: chapterId);
  }

  Future<void> deleteJobArtifacts(String jobId) {
    return _remote.deleteJobArtifacts(jobId);
  }

  Future<AiJobTicket> submitAiJob({
    required AiJobType type,
    required String subjectId,
    List<String> fileIds = const [],
    String? sourceJobId,
    String? prompt,
    String? language,
    String? detailLevel,
    int? questionCount,
  }) {
    return _remote.submitAiJob(
      type: type,
      subjectId: subjectId,
      fileIds: fileIds,
      sourceJobId: sourceJobId,
      prompt: prompt,
      language: language,
      detailLevel: detailLevel,
      questionCount: questionCount,
    );
  }

  Future<QuizGradeModel> submitQuizAttempt({
    required String artifactId,
    required List<int?> answers,
    int? durationSec,
  }) {
    return _remote.submitQuizAttempt(
      artifactId: artifactId,
      answers: answers,
      durationSec: durationSec,
    );
  }

  Future<List<QuizAttemptSummary>> getQuizAttempts(String artifactId) {
    return _remote.getQuizAttempts(artifactId);
  }
}
