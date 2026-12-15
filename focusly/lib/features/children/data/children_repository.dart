import 'package:dio/dio.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import 'child_models.dart';

class ChildrenRepository {
  ChildrenRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance;

  final Dio _dio;

  Future<List<ChildModel>> getChildren() async {
    final response = await _dio.get(ApiEndpoints.children);
    final data = response.data as List<dynamic>? ?? const [];
    return data
        .map((c) => ChildModel.fromJson(c as Map<String, dynamic>))
        .toList();
  }

  Future<ChildModel> createChild({
    required String name,
    String? grade,
    String? color,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.children,
      data: {
        'name': name.trim(),
        if (grade != null && grade.trim().isNotEmpty) 'grade': grade.trim(),
        if (color != null) 'color': color,
      },
    );
    return ChildModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// An empty [grade] clears it.
  Future<ChildModel> updateChild({
    required String id,
    String? name,
    String? grade,
    String? color,
  }) async {
    final response = await _dio.patch(
      ApiEndpoints.childById(id),
      data: {
        if (name != null) 'name': name.trim(),
        if (grade != null) 'grade': grade.trim(),
        if (color != null) 'color': color,
      },
    );
    return ChildModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// Archives the child with their subjects and stops their sessions.
  Future<void> deleteChild(String id) async {
    await _dio.delete(ApiEndpoints.childById(id));
  }

  Future<ChildOverviewModel> getOverview(String id) async {
    final response = await _dio.get(ApiEndpoints.childOverview(id));
    return ChildOverviewModel.fromJson(response.data as Map<String, dynamic>);
  }
}
