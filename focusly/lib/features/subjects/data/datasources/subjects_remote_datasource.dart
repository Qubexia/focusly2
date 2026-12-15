import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/chapter_model.dart';
import '../models/subject_model.dart';
import '../models/subject_progress_model.dart';

class SubjectsRemoteDataSource {
  final Dio _dio = ApiClient.instance;

  /// [kind] is 'academic' (the server default), 'skill' or 'all'. With
  /// [childId] the list is that child's subjects (of every kind) instead.
  Future<List<SubjectModel>> getSubjects({
    bool includeArchived = false,
    String kind = 'academic',
    String? childId,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.subjects,
      queryParameters: {
        if (includeArchived) 'includeArchived': 'true',
        if (kind != 'academic' && childId == null) 'kind': kind,
        if (childId != null) 'childId': childId,
      },
    );

    final data = response.data as List<dynamic>;
    return data
        .map((item) => SubjectModel.fromJson(item as Map<String, dynamic>))
        .toList();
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
  }) async {
    final response = await _dio.post(
      ApiEndpoints.subjects,
      data: {
        'name': name,
        if (color != null) 'color': color,
        if (icon != null) 'icon': icon,
        'dailyTargetMinutes': dailyTargetMinutes,
        if (goalType != null) 'goalType': goalType,
        if (goalDays != null) 'goalDays': goalDays,
        if (kind != null) 'kind': kind,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        if (childId != null) 'childId': childId,
      },
    );

    return SubjectModel.fromJson(response.data as Map<String, dynamic>);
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
  }) async {
    final response = await _dio.patch(
      ApiEndpoints.subjectById(id),
      data: {
        'name': name,
        if (color != null) 'color': color,
        if (icon != null) 'icon': icon,
        'dailyTargetMinutes': dailyTargetMinutes,
        if (goalType != null) 'goalType': goalType,
        if (goalDays != null) 'goalDays': goalDays,
        // An empty string clears the description on the server.
        if (description != null) 'description': description.trim(),
      },
    );

    return SubjectModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<SubjectModel> getSubjectById(String id) async {
    final response = await _dio.get(ApiEndpoints.subjectById(id));
    return SubjectModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<SubjectProgressModel> getSubjectProgress(String id) async {
    final response = await _dio.get(ApiEndpoints.subjectProgress(id));
    return SubjectProgressModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<ChapterModel>> getSubjectChapters(String id) async {
    final response = await _dio.get(ApiEndpoints.subjectChapters(id));
    final data = response.data as List<dynamic>;
    return data
        .map((item) => ChapterModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<ChapterModel> createChapter({
    required String subjectId,
    required String title,
    int? order,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.subjectChapters(subjectId),
      data: {
        'title': title,
        if (order != null) 'order': order,
      },
    );

    return ChapterModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<ChapterModel> updateChapter({
    required String subjectId,
    required String chapterId,
    String? title,
    int? order,
    bool? completed,
  }) async {
    final response = await _dio.patch(
      ApiEndpoints.subjectChapterById(subjectId, chapterId),
      data: {
        if (title != null) 'title': title,
        if (order != null) 'order': order,
        if (completed != null) 'completed': completed,
      },
    );

    return ChapterModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteSubject(String id) async {
    await _dio.delete(ApiEndpoints.subjectById(id));
  }
}
