import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../data/child_models.dart';
import '../../data/children_repository.dart';

class ChildrenState {
  final List<ChildModel> children;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;

  /// One-shot message for a snackbar; cleared with [ChildrenCubit.clearFeedback].
  final String? feedback;

  const ChildrenState({
    this.children = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage,
    this.feedback,
  });

  ChildrenState copyWith({
    List<ChildModel>? children,
    bool? isLoading,
    bool? isSaving,
    String? Function()? errorMessage,
    String? Function()? feedback,
  }) {
    return ChildrenState(
      children: children ?? this.children,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      feedback: feedback != null ? feedback() : this.feedback,
    );
  }
}

class ChildrenCubit extends Cubit<ChildrenState> {
  ChildrenCubit({ChildrenRepository? repository})
    : _repository = repository ?? ChildrenRepository(),
      super(const ChildrenState());

  final ChildrenRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, errorMessage: () => null));
    try {
      final children = await _repository.getChildren();
      emit(state.copyWith(children: children, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: () => errorText(e)));
    }
  }

  Future<ChildModel?> create({
    required String name,
    String? grade,
    String? color,
  }) async {
    emit(state.copyWith(isSaving: true));
    try {
      final child = await _repository.createChild(
        name: name,
        grade: grade,
        color: color,
      );
      emit(
        state.copyWith(
          children: [...state.children, child],
          isSaving: false,
          feedback: () => AppL10n.current.childrenCreated(child.name),
        ),
      );
      return child;
    } catch (e) {
      emit(state.copyWith(isSaving: false, feedback: () => errorText(e)));
      return null;
    }
  }

  void clearFeedback() => emit(state.copyWith(feedback: () => null));

  /// Called when a child page reports an edit or a removal.
  void replace(ChildModel child) {
    emit(
      state.copyWith(
        children: [
          for (final c in state.children) c.id == child.id ? child : c,
        ],
      ),
    );
  }

  void removeLocal(String id) {
    emit(
      state.copyWith(
        children: state.children.where((c) => c.id != id).toList(),
      ),
    );
  }
}

/// Server message when there is one, otherwise a generic error.
String errorText(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) return message;
      if (message is List && message.isNotEmpty) return message.join('\n');
    }
  }
  return AppL10n.current.commonError;
}
