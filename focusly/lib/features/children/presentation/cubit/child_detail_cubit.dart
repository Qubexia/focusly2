import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../schedules/data/datasources/schedules_remote_datasource.dart';
import '../../../subjects/data/repositories/subjects_repository.dart';
import '../../data/child_models.dart';
import '../../data/children_repository.dart';
import 'children_cubit.dart' show errorText;

/// Details of one timetable entry, as entered in the schedule sheet.
class ChildEntryDraft {
  final String subjectId;
  final String title;
  final DateTime startAt;
  final DateTime? endAt;
  final List<int> daysOfWeek; // Dart weekdays, Mon=1..Sun=7
  final int reminderMinutesBefore;
  final bool reminderEnabled;
  final String entryType;
  final String? location;
  final String? teacherName;

  const ChildEntryDraft({
    required this.subjectId,
    required this.title,
    required this.startAt,
    this.endAt,
    required this.daysOfWeek,
    required this.reminderMinutesBefore,
    required this.reminderEnabled,
    required this.entryType,
    this.location,
    this.teacherName,
  });
}

class ChildDetailState {
  final ChildOverviewModel? overview;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final String? feedback;

  /// Set once the child was removed, so the page can close.
  final bool removed;

  const ChildDetailState({
    this.overview,
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage,
    this.feedback,
    this.removed = false,
  });

  ChildDetailState copyWith({
    ChildOverviewModel? overview,
    bool? isLoading,
    bool? isSaving,
    String? Function()? errorMessage,
    String? Function()? feedback,
    bool? removed,
  }) {
    return ChildDetailState(
      overview: overview ?? this.overview,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      feedback: feedback != null ? feedback() : this.feedback,
      removed: removed ?? this.removed,
    );
  }
}

class ChildDetailCubit extends Cubit<ChildDetailState> {
  ChildDetailCubit({
    required this.childId,
    ChildrenRepository? children,
    SubjectsRepository? subjects,
    SchedulesRemoteDataSource? schedules,
  }) : _children = children ?? ChildrenRepository(),
       _subjects = subjects ?? SubjectsRepository(),
       _schedules = schedules ?? SchedulesRemoteDataSource(),
       super(const ChildDetailState());

  final String childId;
  final ChildrenRepository _children;
  final SubjectsRepository _subjects;
  final SchedulesRemoteDataSource _schedules;

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      emit(state.copyWith(isLoading: true, errorMessage: () => null));
    }
    try {
      final overview = await _children.getOverview(childId);
      emit(
        state.copyWith(
          overview: overview,
          isLoading: false,
          errorMessage: () => null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: () => errorText(e)));
    }
  }

  void clearFeedback() => emit(state.copyWith(feedback: () => null));

  Future<bool> _run(Future<void> Function() action, String success) async {
    emit(state.copyWith(isSaving: true));
    try {
      await action();
      await load(silent: true);
      emit(state.copyWith(isSaving: false, feedback: () => success));
      return true;
    } catch (e) {
      emit(state.copyWith(isSaving: false, feedback: () => errorText(e)));
      return false;
    }
  }

  Future<bool> addSubject({required String name, String? color}) {
    return _run(
      () => _subjects.createSubject(
        name: name.trim(),
        color: color,
        dailyTargetMinutes: 30,
        childId: childId,
      ),
      AppL10n.current.childSubjectAdded,
    );
  }

  Future<bool> addEntry(ChildEntryDraft draft) {
    return _run(
      () => _schedules.createSchedule(
        subjectId: draft.subjectId,
        title: draft.title,
        startAt: draft.startAt,
        endAt: draft.endAt,
        daysOfWeek: draft.daysOfWeek,
        reminderMinutesBefore: draft.reminderMinutesBefore,
        reminderEnabled: draft.reminderEnabled,
        entryType: draft.entryType,
        location: draft.location,
        teacherName: draft.teacherName,
      ),
      AppL10n.current.childEntryAdded,
    );
  }

  Future<bool> updateEntry(String id, ChildEntryDraft draft) {
    return _run(
      () => _schedules.updateSchedule(
        id: id,
        title: draft.title,
        startAt: draft.startAt,
        endAt: draft.endAt,
        daysOfWeek: draft.daysOfWeek,
        reminderMinutesBefore: draft.reminderMinutesBefore,
        reminderEnabled: draft.reminderEnabled,
        entryType: draft.entryType,
        location: draft.location ?? '',
        teacherName: draft.teacherName ?? '',
      ),
      AppL10n.current.childEntryUpdated,
    );
  }

  Future<bool> deleteEntry(String id) {
    return _run(
      () => _schedules.deleteSchedule(id),
      AppL10n.current.childEntryDeleted,
    );
  }

  /// Marks today's session of [scheduleId] done.
  Future<bool> markDone(String scheduleId, {DateTime? now}) {
    return _run(
      () => _schedules.completeSchedule(
        id: scheduleId,
        date: dayKey(now ?? DateTime.now()),
      ),
      AppL10n.current.childMarkedDone,
    );
  }

  Future<ChildModel?> updateChild({
    required String name,
    String? grade,
    String? color,
  }) async {
    emit(state.copyWith(isSaving: true));
    try {
      final child = await _children.updateChild(
        id: childId,
        name: name,
        grade: grade ?? '',
        color: color,
      );
      final overview = state.overview;
      emit(
        state.copyWith(
          overview: overview?.copyWith(child: child),
          isSaving: false,
          feedback: () => AppL10n.current.childrenUpdated,
        ),
      );
      return child;
    } catch (e) {
      emit(state.copyWith(isSaving: false, feedback: () => errorText(e)));
      return null;
    }
  }

  Future<bool> removeChild() async {
    emit(state.copyWith(isSaving: true));
    try {
      await _children.deleteChild(childId);
      emit(state.copyWith(isSaving: false, removed: true));
      return true;
    } catch (e) {
      emit(state.copyWith(isSaving: false, feedback: () => errorText(e)));
      return false;
    }
  }
}

/// Local calendar day as 'YYYY-MM-DD'.
String dayKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
