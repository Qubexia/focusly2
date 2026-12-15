import 'package:flutter/widgets.dart' show StringCharacters;

import '../../schedules/data/models/schedule_model.dart';
import '../../subjects/data/models/subject_model.dart';

/// A child profile inside the parent's account (children have no login).
class ChildModel {
  final String id;
  final String name;
  final String? grade;
  final String? color;

  const ChildModel({
    required this.id,
    required this.name,
    this.grade,
    this.color,
  });

  /// First letter for the avatar.
  String get initial {
    final trimmed = name.trim();
    return trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase();
  }

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: _string(json['id'] ?? json['_id']) ?? '',
      name: _string(json['name']) ?? '',
      grade: _string(json['grade']),
      color: _string(json['color']),
    );
  }
}

class AdherenceDayModel {
  final String date;
  final int expected;
  final int completed;

  const AdherenceDayModel({
    required this.date,
    required this.expected,
    required this.completed,
  });

  factory AdherenceDayModel.fromJson(Map<String, dynamic> json) {
    return AdherenceDayModel(
      date: _string(json['date']) ?? '',
      expected: _int(json['expected']),
      completed: _int(json['completed']),
    );
  }
}

/// How well the timetable was kept over the last 7 days.
class AdherenceModel {
  final int expected;
  final int completed;

  /// `null` when no session was due.
  final int? percent;
  final List<AdherenceDayModel> days;

  const AdherenceModel({
    required this.expected,
    required this.completed,
    required this.percent,
    required this.days,
  });

  static const empty = AdherenceModel(
    expected: 0,
    completed: 0,
    percent: null,
    days: [],
  );

  factory AdherenceModel.fromJson(Map<String, dynamic> json) {
    final percent = json['percent'];
    return AdherenceModel(
      expected: _int(json['expected']),
      completed: _int(json['completed']),
      percent: percent is num ? percent.toInt() : null,
      days: (json['days'] as List<dynamic>? ?? const [])
          .map((d) => AdherenceDayModel.fromJson(d as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Everything the child page shows, in one request.
class ChildOverviewModel {
  final ChildModel child;
  final List<SubjectModel> subjects;
  final List<StudyScheduleModel> schedules;
  final AdherenceModel adherence;

  /// Schedules already marked done today (server's calendar day).
  final Set<String> doneTodayIds;

  const ChildOverviewModel({
    required this.child,
    required this.subjects,
    required this.schedules,
    required this.adherence,
    required this.doneTodayIds,
  });

  ChildOverviewModel copyWith({
    ChildModel? child,
    List<SubjectModel>? subjects,
    List<StudyScheduleModel>? schedules,
    AdherenceModel? adherence,
    Set<String>? doneTodayIds,
  }) {
    return ChildOverviewModel(
      child: child ?? this.child,
      subjects: subjects ?? this.subjects,
      schedules: schedules ?? this.schedules,
      adherence: adherence ?? this.adherence,
      doneTodayIds: doneTodayIds ?? this.doneTodayIds,
    );
  }

  factory ChildOverviewModel.fromJson(Map<String, dynamic> json) {
    final today = json['today'];
    final done = today is Map ? today['doneScheduleIds'] : null;
    final adherence = json['adherence'];
    return ChildOverviewModel(
      child: ChildModel.fromJson(json['child'] as Map<String, dynamic>),
      subjects: (json['subjects'] as List<dynamic>? ?? const [])
          .map((s) => SubjectModel.fromJson(s as Map<String, dynamic>))
          .toList(),
      schedules: (json['schedules'] as List<dynamic>? ?? const [])
          .map((s) => StudyScheduleModel.fromJson(s as Map<String, dynamic>))
          .toList(),
      adherence: adherence is Map<String, dynamic>
          ? AdherenceModel.fromJson(adherence)
          : AdherenceModel.empty,
      doneTodayIds: done is List
          ? done.map((e) => e.toString()).toSet()
          : <String>{},
    );
  }
}

String? _string(dynamic value) {
  if (value == null) return null;
  final text = value.toString();
  return text.isEmpty ? null : text;
}

int _int(dynamic value) => value is num ? value.toInt() : 0;
