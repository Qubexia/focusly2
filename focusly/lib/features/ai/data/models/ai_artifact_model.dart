import 'ai_models.dart';

class AiArtifactModel {
  const AiArtifactModel({
    required this.id,
    required this.subjectId,
    required this.jobId,
    required this.kind,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String subjectId;
  final String jobId;
  final String kind;
  final Map<String, dynamic> content;
  final DateTime? createdAt;

  factory AiArtifactModel.fromJson(Map<String, dynamic> json) {
    return AiArtifactModel(
      id: _id(json['id'] ?? json['_id']),
      subjectId: _id(json['subjectId']),
      jobId: _id(json['jobId']),
      kind: (json['kind'] as String?) ?? 'summary',
      content: (json['content'] as Map<String, dynamic>?) ?? {},
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)?.toLocal()
          : null,
    );
  }

  String get summaryText {
    final text = content['text'] ?? content['summary'] ?? content['body'];
    return text?.toString() ?? '';
  }

  List<Map<String, dynamic>> get flashcards {
    final raw = content['cards'] ?? content['flashcards'] ?? content['items'];
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }

  List<Map<String, dynamic>> get questions {
    final raw = content['questions'] ?? content['items'];
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }

  /// Title of a quiz / exam / explanation / solution.
  String get title => (content['title'] ?? '').toString();

  /// Markdown body of an explanation or solution.
  String get markdown => (content['markdown'] ?? '').toString();

  /// The question the student typed for explain/solve, if any.
  String get askedQuestion => (content['question'] ?? '').toString();

  /// True when the answer hit the length limit.
  bool get truncated => content['truncated'] == true;

  List<QuizQuestionModel> get quizQuestions {
    final raw = content['questions'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(QuizQuestionModel.fromJson)
        .where((q) => q.question.isNotEmpty && q.options.length >= 2)
        .toList();
  }

  List<ExamQuestionModel> get examQuestions {
    final raw = content['questions'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ExamQuestionModel.fromJson)
        .where((q) => q.question.isNotEmpty)
        .toList();
  }

  static String _id(dynamic value) => value?.toString() ?? '';
}

class AiJobModel {
  const AiJobModel({
    required this.id,
    required this.status,
    this.failureReason,
    this.subjectId,
    this.hasAudio = false,
  });

  final String id;
  final String status;
  final String? failureReason;
  final String? subjectId;

  /// The job's sources include an audio recording (costs a surcharge).
  final bool hasAudio;

  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
  bool get isProcessing =>
      status == 'processing' || status == 'queued';

  factory AiJobModel.fromJson(Map<String, dynamic> json) {
    return AiJobModel(
      id: _id(json['id'] ?? json['_id'] ?? json['jobId']),
      status: (json['status'] as String?) ?? 'queued',
      failureReason: json['failureReason'] as String?,
      subjectId: json['subjectId']?.toString(),
      hasAudio: (json['audioKeys'] as List?)?.isNotEmpty ?? false,
    );
  }

  static String _id(dynamic value) => value?.toString() ?? '';
}
