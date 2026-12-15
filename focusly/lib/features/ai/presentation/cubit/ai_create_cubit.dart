import 'dart:io';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:zakerly/core/localization/app_l10n.dart';
import '../../../../core/services/upload_service.dart';
import '../../../coins/data/models/coin_models.dart';
import '../../../subjects/data/models/subject_model.dart';
import '../../../subjects/data/repositories/subjects_repository.dart';
import '../../data/models/ai_artifact_model.dart';
import '../../data/models/ai_models.dart';
import '../../data/repositories/ai_repository.dart';

enum AiCreatePhase { editing, uploading, generating, done, failed }

class AiCreateState extends Equatable {
  const AiCreateState({
    required this.type,
    this.subjects = const [],
    this.subjectId,
    this.sources = const [],
    this.sourceJobId,
    this.sourceHasAudio = false,
    this.language = 'auto',
    this.detailLevel = 'medium',
    this.questionCount = 10,
    this.isLoadingSubjects = true,
    this.phase = AiCreatePhase.editing,
    this.uploadIndex = 0,
    this.uploadProgress = 0,
    this.errorMessage,
    this.insufficientCoins,
    this.result = const [],
  });

  final AiJobType type;
  final List<SubjectModel> subjects;
  final String? subjectId;
  final List<AiSourceFile> sources;

  /// Reuse the files of an earlier job ("quiz me on this file").
  final String? sourceJobId;

  /// The reused job has a recording, so the server adds the audio surcharge.
  final bool sourceHasAudio;
  final String language;
  final String detailLevel;
  final int questionCount;
  final bool isLoadingSubjects;
  final AiCreatePhase phase;

  /// 1-based index of the file being uploaded, and its progress (0..1).
  final int uploadIndex;
  final double uploadProgress;
  final String? errorMessage;
  final InsufficientCoins? insufficientCoins;
  final List<AiArtifactModel> result;

  bool get hasAudio => sourceHasAudio || sources.any((s) => s.kind == AiSourceKind.audio);
  bool get isBusy =>
      phase == AiCreatePhase.uploading || phase == AiCreatePhase.generating;

  AiCreateState copyWith({
    List<SubjectModel>? subjects,
    String? subjectId,
    List<AiSourceFile>? sources,
    bool? sourceHasAudio,
    String? language,
    String? detailLevel,
    int? questionCount,
    bool? isLoadingSubjects,
    AiCreatePhase? phase,
    int? uploadIndex,
    double? uploadProgress,
    String? errorMessage,
    InsufficientCoins? insufficientCoins,
    List<AiArtifactModel>? result,
    bool clearError = false,
  }) {
    return AiCreateState(
      type: type,
      subjects: subjects ?? this.subjects,
      subjectId: subjectId ?? this.subjectId,
      sources: sources ?? this.sources,
      sourceJobId: sourceJobId,
      sourceHasAudio: sourceHasAudio ?? this.sourceHasAudio,
      language: language ?? this.language,
      detailLevel: detailLevel ?? this.detailLevel,
      questionCount: questionCount ?? this.questionCount,
      isLoadingSubjects: isLoadingSubjects ?? this.isLoadingSubjects,
      phase: phase ?? this.phase,
      uploadIndex: uploadIndex ?? this.uploadIndex,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      insufficientCoins: clearError ? null : (insufficientCoins ?? this.insufficientCoins),
      result: result ?? this.result,
    );
  }

  @override
  List<Object?> get props => [
        type,
        subjects,
        subjectId,
        sources,
        sourceJobId,
        sourceHasAudio,
        language,
        detailLevel,
        questionCount,
        isLoadingSubjects,
        phase,
        uploadIndex,
        uploadProgress,
        errorMessage,
        insufficientCoins,
        result,
      ];
}

/// Drives the "create" screen: pick material → upload → start job → wait.
class AiCreateCubit extends Cubit<AiCreateState> {
  AiCreateCubit({
    required AiJobType type,
    String? subjectId,
    String? sourceJobId,
    AiRepository? aiRepository,
    SubjectsRepository? subjectsRepository,
    UploadService? uploadService,
    void Function()? onWalletChanged,
  })  : _ai = aiRepository ?? AiRepository(),
        _subjects = subjectsRepository ?? SubjectsRepository(),
        _uploads = uploadService ?? UploadService(),
        _onWalletChanged = onWalletChanged,
        super(AiCreateState(type: type, subjectId: subjectId, sourceJobId: sourceJobId));

  final AiRepository _ai;
  final SubjectsRepository _subjects;
  final UploadService _uploads;
  final void Function()? _onWalletChanged;

  static const maxSources = 10;

  Future<void> loadSubjects() async {
    try {
      final subjects = await _subjects.getSubjects(kind: 'all');
      final keep = subjects.any((s) => s.id == state.subjectId);
      emit(state.copyWith(
        subjects: subjects,
        subjectId: keep ? state.subjectId : (subjects.isNotEmpty ? subjects.first.id : null),
        isLoadingSubjects: false,
      ));
    } catch (_) {
      emit(state.copyWith(
        isLoadingSubjects: false,
        errorMessage: AppL10n.current.aiLoadSubjectsFailed,
      ));
    }
  }

  /// Looks up the reused job so the shown cost matches what will be charged.
  Future<void> loadSourceJob() async {
    final id = state.sourceJobId;
    if (id == null) return;
    try {
      final job = await _ai.getJob(id);
      if (!isClosed) emit(state.copyWith(sourceHasAudio: job.hasAudio));
    } catch (_) {
      // The server still charges correctly; only the preview would be off.
    }
  }

  void selectSubject(String id) => emit(state.copyWith(subjectId: id));
  void setLanguage(String value) => emit(state.copyWith(language: value));
  void setDetailLevel(String value) => emit(state.copyWith(detailLevel: value));
  void setQuestionCount(int value) => emit(state.copyWith(questionCount: value));

  /// Adds picked files, skipping duplicates and anything past the limit.
  void addSources(List<AiSourceFile> files) {
    final existing = state.sources.map((s) => s.path).toSet();
    final merged = [
      ...state.sources,
      ...files.where((f) => !existing.contains(f.path)),
    ].take(maxSources).toList();
    emit(state.copyWith(sources: merged, clearError: true));
  }

  void removeSource(AiSourceFile file) {
    emit(state.copyWith(
      sources: state.sources.where((s) => s.path != file.path).toList(),
    ));
  }

  void clearMessages() => emit(state.copyWith(clearError: true));

  void backToEditing() =>
      emit(state.copyWith(phase: AiCreatePhase.editing, clearError: true));

  Future<void> submit(String prompt) async {
    final subjectId = state.subjectId;
    if (subjectId == null || state.isBusy) return;

    emit(state.copyWith(
      phase: AiCreatePhase.uploading,
      uploadIndex: 0,
      uploadProgress: 0,
      clearError: true,
    ));

    try {
      final fileIds = <String>[];
      for (var i = 0; i < state.sources.length; i++) {
        final source = state.sources[i];
        emit(state.copyWith(uploadIndex: i + 1, uploadProgress: 0));
        final id = await _uploads.uploadAiFile(
          file: File(source.path),
          onProgress: (sent, total) {
            if (total > 0 && !isClosed) {
              emit(state.copyWith(uploadProgress: sent / total));
            }
          },
        );
        fileIds.add(id);
      }

      emit(state.copyWith(phase: AiCreatePhase.generating));
      final ticket = await _ai.submitAiJob(
        type: state.type,
        subjectId: subjectId,
        fileIds: fileIds,
        sourceJobId: state.sourceJobId,
        prompt: prompt,
        language: state.language,
        detailLevel: state.detailLevel,
        questionCount: state.questionCount,
      );
      _onWalletChanged?.call();

      await _waitForJob(ticket.jobId);
      final artifacts = await _ai.getArtifacts(subjectId: subjectId);
      final mine = artifacts.where((a) => a.jobId == ticket.jobId).toList();
      if (mine.isEmpty) {
        throw _JobFailure(AppL10n.current.aiErrorJobFailed);
      }
      if (!isClosed) emit(state.copyWith(phase: AiCreatePhase.done, result: mine));
    } on DioException catch (e) {
      if (isClosed) return;
      final shortfall = InsufficientCoins.fromResponse(
        e.response?.statusCode,
        e.response?.data,
      );
      emit(state.copyWith(
        phase: AiCreatePhase.editing,
        insufficientCoins: shortfall,
        errorMessage: shortfall == null ? _messageFor(e) : null,
      ));
    } on _JobFailure catch (e) {
      if (!isClosed) {
        emit(state.copyWith(phase: AiCreatePhase.failed, errorMessage: e.message));
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(
          phase: AiCreatePhase.failed,
          errorMessage: AppL10n.current.aiErrorJobFailed,
        ));
      }
    } finally {
      _onWalletChanged?.call();
    }
  }

  /// Polls the job for up to ~5 minutes.
  Future<void> _waitForJob(String jobId) async {
    for (var attempt = 0; attempt < 150; attempt++) {
      await Future<void>.delayed(const Duration(seconds: 2));
      if (isClosed) return;
      final job = await _ai.getJob(jobId);
      if (job.isCompleted) return;
      if (job.isFailed) throw _JobFailure(AppL10n.current.aiErrorJobFailed);
    }
    throw _JobFailure(AppL10n.current.aiErrorTimedOut);
  }

  String _messageFor(DioException e) {
    final l10n = AppL10n.current;
    final status = e.response?.statusCode;
    final data = e.response?.data;
    final code = data is Map ? (data['code'] ?? data['error']) : null;
    if (status == 413 || code == 'AUDIO_TOO_LARGE' || code == 'FILE_TOO_LARGE') {
      return l10n.aiErrorFileTooLarge;
    }
    if (code == 'UNSUPPORTED_FILE') return l10n.aiErrorUnsupportedFile;
    if (code == 'NO_SOURCE') {
      return state.type.allowsTextOnly ? l10n.aiErrorNoSourceOrQuestion : l10n.aiErrorNoSource;
    }
    if (code == 'AI_RATE_LIMIT' || status == 429) return l10n.aiRateLimitReached;
    if (code == 'AI_UNAVAILABLE' || status == 503) return l10n.aiErrorUnavailable;
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return l10n.aiErrorConnection;
    }
    return l10n.commonError;
  }
}

class _JobFailure implements Exception {
  const _JobFailure(this.message);
  final String message;
}
