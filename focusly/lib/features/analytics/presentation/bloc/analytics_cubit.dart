import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zakerly/core/localization/app_l10n.dart';
import '../../data/models/analytics_performance_model.dart';
import '../../data/models/analytics_summary_model.dart';
import '../../data/repositories/analytics_repository.dart';
import 'analytics_state.dart';

class AnalyticsCubit extends Cubit<AnalyticsState> {
  AnalyticsCubit({AnalyticsRepository? repository})
      : _repository = repository ?? AnalyticsRepository(),
        super(const AnalyticsState());

  final AnalyticsRepository _repository;

  Future<void> loadAnalytics({
    AnalyticsDateRange? range,
    DateTime? from,
    DateTime? to,
  }) async {
    final newRange = range ?? state.dateRange;
    final resolvedRange = _resolveDateRange(
      range: newRange,
      from: from ?? state.fromDate,
      to: to ?? state.toDate,
    );
    final finalFrom = resolvedRange.$1;
    final finalTo = resolvedRange.$2;

    emit(state.copyWith(
      isLoading: true,
      clearError: true,
      dateRange: newRange,
      fromDate: finalFrom,
      toDate: finalTo,
    ));

    final fromStr = _formatDate(finalFrom);
    final toStr = _formatDate(finalTo);

    try {
      final results = await Future.wait([
        _repository.getSummary(from: fromStr, to: toStr),
        _repository.getBySubject(from: fromStr, to: toStr),
        _repository.getPerformance(from: fromStr, to: toStr),
      ]);

      final summary = results[0] as AnalyticsSummaryModel;
      final performance =
          (results[2] as AnalyticsPerformanceModel).mergeWithSummary(
        focusMinutes: summary.totalFocusMinutes,
        sessions: summary.totalSessions,
        tasksCompleted: summary.totalTasksCompleted,
        streakDays: summary.streak,
      );

      emit(state.copyWith(
        isLoading: false,
        summary: summary,
        bySubject: results[1] as dynamic,
        performance: performance,
      ));
    } on DioException catch (e) {
      final message = _extractMessage(e);
      emit(state.copyWith(
        isLoading: false,
        errorMessage: message,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: AppL10n.current.analyticsLoadFailed,
      ));
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  (DateTime, DateTime) _resolveDateRange({
    required AnalyticsDateRange range,
    DateTime? from,
    DateTime? to,
  }) {
    if (range == AnalyticsDateRange.custom && from != null && to != null) {
      return (from, to);
    }

    // Ranges are the user's own calendar days — converting to UTC first would
    // shift "today" by a day for anyone east of Greenwich late at night.
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day);

    switch (range) {
      case AnalyticsDateRange.week:
        return (_startOfCurrentWeek(end), end);
      case AnalyticsDateRange.month:
        return (DateTime(end.year, end.month, 1), end);
      case AnalyticsDateRange.year:
        return (DateTime(end.year, 1, 1), end);
      case AnalyticsDateRange.custom:
        return (from ?? _startOfCurrentWeek(end), to ?? end);
    }
  }

  DateTime _startOfCurrentWeek(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final daysSinceSunday = startOfDay.weekday % 7;
    return startOfDay.subtract(Duration(days: daysSinceSunday));
  }

  String _extractMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      return (data['message'] as String?) ?? AppL10n.current.commonError;
    }
    return AppL10n.current.commonError;
  }
}
