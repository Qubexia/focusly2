import 'ai_artifact_model.dart';

/// What the AI studio can make. Keys match the backend job types and the
/// coin feature names.
enum AiJobType {
  studyPack('study_pack'),
  examQuestions('exam_questions'),
  quiz('quiz'),
  explain('explain'),
  solve('solve');

  const AiJobType(this.key);

  final String key;

  /// explain/solve can work from a typed question with no file.
  bool get allowsTextOnly => this == explain || this == solve;

  bool get hasQuestionCount => this == quiz || this == examQuestions;

  static AiJobType? fromKey(String? key) {
    for (final type in values) {
      if (type.key == key) return type;
    }
    return null;
  }

  /// The type of job that produced a group of artifacts.
  static AiJobType ofArtifacts(List<AiArtifactModel> artifacts) {
    for (final artifact in artifacts) {
      switch (artifact.kind) {
        case 'exam_questions':
          return examQuestions;
        case 'quiz':
          return quiz;
        case 'explanation':
          return explain;
        case 'solution':
          return solve;
      }
    }
    return studyPack;
  }
}

enum AiSourceKind { pdf, image, audio }

/// A file the student picked as material for an AI job.
class AiSourceFile {
  const AiSourceFile({
    required this.path,
    required this.name,
    required this.kind,
    required this.sizeBytes,
  });

  final String path;
  final String name;
  final AiSourceKind kind;
  final int sizeBytes;

  static const audioExtensions = ['mp3', 'm4a', 'wav', 'ogg', 'oga', 'opus', 'aac', 'flac'];
  static const imageExtensions = ['jpg', 'jpeg', 'png', 'webp', 'heic', 'heif'];

  static AiSourceKind? kindForName(String name) {
    final ext = name.toLowerCase().split('.').last;
    if (ext == 'pdf') return AiSourceKind.pdf;
    if (imageExtensions.contains(ext)) return AiSourceKind.image;
    if (audioExtensions.contains(ext)) return AiSourceKind.audio;
    return null;
  }
}

class QuizQuestionModel {
  const QuizQuestionModel({required this.question, required this.options});

  final String question;
  final List<String> options;

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) {
    final options = json['options'];
    return QuizQuestionModel(
      question: (json['question'] ?? '').toString(),
      options: options is List ? options.map((o) => o.toString()).toList() : const [],
    );
  }
}

class ExamQuestionModel {
  const ExamQuestionModel({
    required this.type,
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
  });

  /// mcq | true_false | short_answer | essay
  final String type;
  final String question;
  final List<String> options;
  final String answer;
  final String explanation;

  /// Index of the option that matches the model answer, or -1.
  int get correctOptionIndex {
    final target = answer.trim().toLowerCase();
    return options.indexWhere((option) => option.trim().toLowerCase() == target);
  }

  factory ExamQuestionModel.fromJson(Map<String, dynamic> json) {
    final options = json['options'];
    return ExamQuestionModel(
      type: (json['type'] ?? 'short_answer').toString(),
      question: (json['question'] ?? '').toString(),
      options: options is List ? options.map((o) => o.toString()).toList() : const [],
      answer: (json['answer'] ?? '').toString(),
      explanation: (json['explanation'] ?? '').toString(),
    );
  }
}

class QuizAnswerResult {
  const QuizAnswerResult({
    required this.questionIndex,
    required this.selectedIndex,
    required this.correctIndex,
    required this.isCorrect,
    required this.explanation,
  });

  final int questionIndex;
  final int? selectedIndex;
  final int correctIndex;
  final bool isCorrect;
  final String explanation;

  factory QuizAnswerResult.fromJson(Map<String, dynamic> json) {
    return QuizAnswerResult(
      questionIndex: (json['questionIndex'] as num?)?.toInt() ?? 0,
      selectedIndex: (json['selectedIndex'] as num?)?.toInt(),
      correctIndex: (json['correctIndex'] as num?)?.toInt() ?? -1,
      isCorrect: json['isCorrect'] == true,
      explanation: (json['explanation'] ?? '').toString(),
    );
  }
}

/// The server's grade for one quiz attempt.
class QuizGradeModel {
  const QuizGradeModel({
    required this.score,
    required this.total,
    required this.percent,
    required this.results,
  });

  final int score;
  final int total;
  final int percent;
  final List<QuizAnswerResult> results;

  int get skipped => results.where((r) => r.selectedIndex == null).length;
  int get wrong => total - score - skipped;

  factory QuizGradeModel.fromJson(Map<String, dynamic> json) {
    final results = json['results'];
    return QuizGradeModel(
      score: (json['score'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      percent: (json['percent'] as num?)?.toInt() ?? 0,
      results: results is List
          ? results
              .whereType<Map<String, dynamic>>()
              .map(QuizAnswerResult.fromJson)
              .toList()
          : const [],
    );
  }
}

class QuizAttemptSummary {
  const QuizAttemptSummary({
    required this.score,
    required this.total,
    required this.percent,
    this.createdAt,
  });

  final int score;
  final int total;
  final int percent;
  final DateTime? createdAt;

  factory QuizAttemptSummary.fromJson(Map<String, dynamic> json) {
    return QuizAttemptSummary(
      score: (json['score'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      percent: (json['percent'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString())?.toLocal(),
    );
  }
}

/// Response of POST /ai/jobs.
class AiJobTicket {
  const AiJobTicket({required this.jobId, required this.coinCost, this.balance});

  final String jobId;
  final int coinCost;
  final int? balance;

  factory AiJobTicket.fromJson(Map<String, dynamic> json) {
    return AiJobTicket(
      jobId: (json['jobId'] ?? json['id'] ?? '').toString(),
      coinCost: (json['coinCost'] as num?)?.toInt() ?? 0,
      balance: (json['balance'] as num?)?.toInt(),
    );
  }
}
