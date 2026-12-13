import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/ai_artifact_model.dart';
import '../models/ai_models.dart';

class AiRemoteDataSource {
  final Dio _dio = ApiClient.instance;

  Future<Map<String, dynamic>> submitJob({
    List<String> imageKeys = const [],
    List<String> pdfKeys = const [],
    String? subjectId,
    String? chapterId,
    String? language,
    String? detailLevel,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.aiNotesJobs,
      data: {
        if (imageKeys.isNotEmpty) 'imageKeys': imageKeys,
        if (pdfKeys.isNotEmpty) 'pdfKeys': pdfKeys,
        if (subjectId != null) 'subjectId': subjectId,
        if (chapterId != null) 'chapterId': chapterId,
        if (language != null) 'language': language,
        if (detailLevel != null) 'detailLevel': detailLevel,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<AiJobModel> getJob(String id) async {
    final response = await _dio.get(ApiEndpoints.aiNotesJobById(id));
    return AiJobModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<AiArtifactModel>> getArtifacts({
    String? subjectId,
    String? chapterId,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.aiArtifacts,
      queryParameters: {
        if (subjectId != null) 'subjectId': subjectId,
        if (chapterId != null) 'chapterId': chapterId,
      },
    );
    final data = response.data as List<dynamic>;
    return data
        .map(
          (item) => AiArtifactModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> deleteJobArtifacts(String jobId) async {
    await _dio.delete(ApiEndpoints.aiArtifactsJobById(jobId));
  }

  /// Starts any AI job (study_pack, exam_questions, quiz, explain, solve).
  Future<AiJobTicket> submitAiJob({
    required AiJobType type,
    required String subjectId,
    List<String> fileIds = const [],
    String? sourceJobId,
    String? prompt,
    String? language,
    String? detailLevel,
    int? questionCount,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.aiJobs,
      data: {
        'type': type.key,
        'subjectId': subjectId,
        if (fileIds.isNotEmpty) 'fileIds': fileIds,
        if (sourceJobId != null) 'sourceJobId': sourceJobId,
        if (prompt != null && prompt.trim().isNotEmpty) 'prompt': prompt.trim(),
        if (language != null) 'language': language,
        if (detailLevel != null && type == AiJobType.studyPack)
          'detailLevel': detailLevel,
        if (questionCount != null && type.hasQuestionCount)
          'questionCount': questionCount,
      },
    );
    return AiJobTicket.fromJson(response.data as Map<String, dynamic>);
  }

  Future<QuizGradeModel> submitQuizAttempt({
    required String artifactId,
    required List<int?> answers,
    int? durationSec,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.aiQuizAttempts(artifactId),
      data: {
        'answers': answers.map((a) => a ?? -1).toList(),
        if (durationSec != null) 'durationSec': durationSec,
      },
    );
    return QuizGradeModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<QuizAttemptSummary>> getQuizAttempts(String artifactId) async {
    final response = await _dio.get(ApiEndpoints.aiQuizAttempts(artifactId));
    final data = response.data;
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(QuizAttemptSummary.fromJson)
        .toList();
  }
}
