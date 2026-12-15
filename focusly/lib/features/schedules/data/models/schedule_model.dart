
class StudyScheduleModel {
  final String id;
  final String subjectId;
  final String title;
  final DateTime startAt;
  final DateTime? endAt;
  final List<int> daysOfWeek;
  final int reminderMinutesBefore;
  final bool reminderEnabled;
  final bool isActive;

  /// 'study' (a study session) or 'lesson' (a class with a teacher).
  final String entryType;
  final String? location;
  final String? teacherName;

  /// Set when the entry belongs to one of the parent's children.
  final String? childId;

  bool get isLesson => entryType == 'lesson';

  const StudyScheduleModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.startAt,
    this.endAt,
    required this.daysOfWeek,
    required this.reminderMinutesBefore,
    required this.reminderEnabled,
    required this.isActive,
    this.entryType = 'study',
    this.location,
    this.teacherName,
    this.childId,
  });

  /// Minutes past midnight of [startAt]. A schedule is a weekly rule, so its
  /// date part is whenever the rule was created — only the time of day orders
  /// the sessions of a single day.
  int get startMinuteOfDay => startAt.hour * 60 + startAt.minute;

  factory StudyScheduleModel.fromJson(Map<String, dynamic> json) {
    return StudyScheduleModel(
      id: _stringifyId(json['id'] ?? json['_id']),
      subjectId: _stringifyId(json['subjectId']),
      title: _stringifyId(json['title']),
      startAt: _parseDate(json['startAt']),
      endAt: json['endAt'] != null ? _parseDate(json['endAt']) : null,
      daysOfWeek: _asIntList(json['daysOfWeek']),
      reminderMinutesBefore: _asInt(json['reminderMinutesBefore'], fallback: 15),
      reminderEnabled: (json['reminderEnabled'] ?? true) as bool,
      isActive: (json['isActive'] ?? true) as bool,
      entryType: json['entryType'] == 'lesson' ? 'lesson' : 'study',
      location: _nullableString(json['location']),
      teacherName: _nullableString(json['teacherName']),
      childId: _nullableString(json['childId']),
    );
  }

  static String _stringifyId(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString();
    return text.isEmpty ? null : text;
  }

  /// The API sends UTC instants; the app works with the device's wall clock.
  static DateTime _parseDate(dynamic value) {
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed.toLocal();
    }
    return DateTime.now();
  }

  static List<int> _asIntList(dynamic value) {
    if (value is List) {
      return value.map((e) => _asInt(e, fallback: 0)).toList();
    }
    return [];
  }

  static int _asInt(dynamic value, {required int fallback}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }
}
