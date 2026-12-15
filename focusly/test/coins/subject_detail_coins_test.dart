import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zakerly/core/services/upload_service.dart';
import 'package:zakerly/features/ai/data/models/ai_artifact_model.dart';
import 'package:zakerly/features/ai/data/repositories/ai_repository.dart';
import 'package:zakerly/features/subjects/data/models/chapter_model.dart';
import 'package:zakerly/features/subjects/data/models/subject_model.dart';
import 'package:zakerly/features/subjects/data/models/subject_progress_model.dart';
import 'package:zakerly/features/subjects/data/repositories/subjects_repository.dart';
import 'package:zakerly/features/subjects/presentation/cubit/subject_detail_cubit.dart';

class _FakeSubjects implements SubjectsRepository {
  @override
  Future<SubjectModel> getSubjectById(String id) async =>
      SubjectModel.fromJson({'id': id, 'name': 'Math'});

  @override
  Future<SubjectProgressModel> getSubjectProgress(String id) async =>
      SubjectProgressModel.fromJson(const {});

  @override
  Future<List<ChapterModel>> getSubjectChapters(String id) async => const [];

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

class _FakeAi implements AiRepository {
  _FakeAi({this.submitError, this.jobStatus = 'completed'});

  final DioException? submitError;
  final String jobStatus;

  @override
  Future<String> submitJob({
    List<String> imageKeys = const [],
    List<String> pdfKeys = const [],
    String? subjectId,
    String? chapterId,
    String? language,
    String? detailLevel,
  }) async {
    if (submitError != null) throw submitError!;
    return 'job-1';
  }

  @override
  Future<AiJobModel> getJob(String id) async =>
      AiJobModel(id: id, status: jobStatus, failureReason: 'Model failed');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DioException _http(int status, Map<String, dynamic> body) {
  final options = RequestOptions(path: '/v1/ai/jobs');
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: body),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  late int walletRefreshes;

  SubjectDetailCubit build(_FakeAi ai) => SubjectDetailCubit(
        repository: _FakeSubjects(),
        aiRepository: ai,
        uploadService: _FakeUpload(),
        onWalletChanged: () => walletRefreshes++,
      );

  setUp(() => walletRefreshes = 0);

  test('a 402 on submit surfaces the shortfall instead of an error', () async {
    final cubit = build(_FakeAi(
      submitError: _http(402, {
        'code': 'INSUFFICIENT_COINS',
        'message': 'Not enough coins',
        'details': {'required': 10, 'balance': 4},
      }),
    ));
    await cubit.load('s1');
    await cubit.analyzeSubjectPdf(pdfPath: 'x.pdf');

    expect(cubit.state.feedbackType, SubjectDetailFeedbackType.insufficientCoins);
    expect(cubit.state.insufficientCoins?.required, 10);
    expect(cubit.state.insufficientCoins?.balance, 4);
    expect(cubit.state.isAnalyzingSubject, isFalse);
    expect(walletRefreshes, 1);

    cubit.clearFeedback();
    expect(cubit.state.insufficientCoins, isNull);
    await cubit.close();
  });

  test('a 402 on a chapter clears its analyzing flag', () async {
    final cubit = build(_FakeAi(
      submitError: _http(402, {
        'code': 'INSUFFICIENT_COINS',
        'details': {'required': 10, 'balance': 0},
      }),
    ));
    await cubit.load('s1');
    await cubit.analyzeChapterPdf(chapterId: 'c1', pdfPath: 'x.pdf');

    expect(cubit.state.feedbackType, SubjectDetailFeedbackType.insufficientCoins);
    expect(cubit.state.analyzingChapterIds, isEmpty);
    await cubit.close();
  });

  test('other server errors stay plain error feedback', () async {
    final cubit = build(_FakeAi(
      submitError: _http(500, {'code': 'INTERNAL', 'message': 'Boom'}),
    ));
    await cubit.load('s1');
    await cubit.analyzeSubjectPdf(pdfPath: 'x.pdf');

    expect(cubit.state.feedbackType, SubjectDetailFeedbackType.error);
    expect(cubit.state.feedbackMessage, 'Boom');
    expect(cubit.state.insufficientCoins, isNull);
    await cubit.close();
  });

  test('refreshes the wallet after the charge and after a refunded failure',
      () async {
    final cubit = build(_FakeAi(jobStatus: 'failed'));
    await cubit.load('s1');
    await cubit.analyzeSubjectPdf(pdfPath: 'x.pdf');

    expect(cubit.state.feedbackType, SubjectDetailFeedbackType.error);
    // Once when the job is charged, once when it ends (failed jobs refund).
    expect(walletRefreshes, 2);
    await cubit.close();
  });

  test('a completed job refreshes the wallet and reports success', () async {
    final cubit = build(_FakeAi());
    await cubit.load('s1');
    await cubit.analyzeSubjectPdf(pdfPath: 'x.pdf');

    expect(cubit.state.feedbackType, SubjectDetailFeedbackType.success);
    expect(walletRefreshes, 2);
    await cubit.close();
  });
}
