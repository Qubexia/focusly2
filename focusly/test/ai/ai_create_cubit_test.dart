import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zakerly/core/localization/app_l10n.dart';
import 'package:zakerly/core/services/upload_service.dart';
import 'package:zakerly/features/ai/data/models/ai_artifact_model.dart';
import 'package:zakerly/features/ai/data/models/ai_models.dart';
import 'package:zakerly/features/ai/data/repositories/ai_repository.dart';
import 'package:zakerly/features/ai/presentation/cubit/ai_create_cubit.dart';
import 'package:zakerly/features/subjects/data/repositories/subjects_repository.dart';

class _FakeAi implements AiRepository {
  _FakeAi({this.submitError, this.sourceJob});

  final DioException? submitError;
  final Map<String, dynamic>? sourceJob;
  int submits = 0;

  @override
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
    submits++;
    throw submitError!;
  }

  @override
  Future<AiJobModel> getJob(String id) async => AiJobModel.fromJson(sourceJob!);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSubjects implements SubjectsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUpload implements UploadService {
  @override
  Future<String> uploadAiFile({
    required File file,
    String? mimeType,
    void Function(int sent, int total)? onProgress,
  }) async =>
      'file-1';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DioException _error(int status, Map<String, dynamic> data) {
  final options = RequestOptions(path: '/v1/ai/jobs');
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: data),
    type: DioExceptionType.badResponse,
  );
}

AiCreateCubit _cubit(_FakeAi ai, {String? sourceJobId}) => AiCreateCubit(
      type: AiJobType.quiz,
      subjectId: 'subject-1',
      sourceJobId: sourceJobId,
      aiRepository: ai,
      subjectsRepository: _FakeSubjects(),
      uploadService: _FakeUpload(),
    );

void main() {
  test('a 402 from the server opens the not-enough-coins flow', () async {
    final ai = _FakeAi(
      submitError: _error(402, {
        'code': 'INSUFFICIENT_COINS',
        'details': {'required': 6, 'balance': 2},
      }),
    );
    final cubit = _cubit(ai, sourceJobId: 'job-1');

    await cubit.submit('');

    expect(ai.submits, 1);
    expect(cubit.state.phase, AiCreatePhase.editing);
    expect(cubit.state.insufficientCoins?.required, 6);
    expect(cubit.state.insufficientCoins?.missing, 4);
    expect(cubit.state.errorMessage, isNull);
    await cubit.close();
  });

  test('the hourly cap shows the rate-limit message', () async {
    final ai = _FakeAi(submitError: _error(429, {'code': 'AI_RATE_LIMIT'}));
    final cubit = _cubit(ai, sourceJobId: 'job-1');

    await cubit.submit('');

    expect(cubit.state.phase, AiCreatePhase.editing);
    expect(cubit.state.insufficientCoins, isNull);
    expect(cubit.state.errorMessage, AppL10n.current.aiRateLimitReached);
    await cubit.close();
  });

  test('reusing a job with a recording counts the audio surcharge', () async {
    final withAudio = _cubit(
      _FakeAi(sourceJob: {'_id': 'job-1', 'status': 'completed', 'audioKeys': ['f1']}),
      sourceJobId: 'job-1',
    );
    await withAudio.loadSourceJob();
    expect(withAudio.state.hasAudio, isTrue);
    await withAudio.close();

    final withoutAudio = _cubit(
      _FakeAi(sourceJob: {'_id': 'job-2', 'status': 'completed', 'audioKeys': []}),
      sourceJobId: 'job-2',
    );
    await withoutAudio.loadSourceJob();
    expect(withoutAudio.state.hasAudio, isFalse);
    await withoutAudio.close();
  });
}
