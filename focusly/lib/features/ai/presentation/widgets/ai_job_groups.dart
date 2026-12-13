import '../../data/models/ai_artifact_model.dart';
import '../../data/models/ai_models.dart';

class AiJobGroup {
  const AiJobGroup({
    required this.jobId,
    required this.artifacts,
    this.createdAt,
  });

  final String jobId;
  final List<AiArtifactModel> artifacts;
  final DateTime? createdAt;

  AiJobType get type => AiJobType.ofArtifacts(artifacts);

  AiArtifactModel? get summary {
    for (final a in artifacts) {
      if (a.kind == 'summary') return a;
    }
    return null;
  }

  /// Title the model gave a quiz / exam / explanation / solution.
  String get title {
    for (final a in artifacts) {
      if (a.title.isNotEmpty) return a.title;
    }
    return '';
  }

  /// A line or two to show in the list.
  String get preview {
    switch (type) {
      case AiJobType.studyPack:
        return summary?.summaryText.trim() ?? '';
      case AiJobType.quiz:
        final questions = artifacts.first.quizQuestions;
        return questions.isEmpty ? '' : questions.first.question;
      case AiJobType.examQuestions:
        final questions = artifacts.first.examQuestions;
        return questions.isEmpty ? '' : questions.first.question;
      case AiJobType.explain:
      case AiJobType.solve:
        final artifact = artifacts.first;
        if (artifact.askedQuestion.isNotEmpty) return artifact.askedQuestion;
        return artifact.markdown
            .replaceAll(RegExp(r'[#*_`>$\\]'), '')
            .split('\n')
            .map((l) => l.trim())
            .firstWhere((l) => l.length > 10, orElse: () => '');
    }
  }
}

List<AiJobGroup> groupArtifactsByJob(List<AiArtifactModel> artifacts) {
  final map = <String, List<AiArtifactModel>>{};
  for (final artifact in artifacts) {
    final id = artifact.jobId.isNotEmpty ? artifact.jobId : artifact.id;
    map.putIfAbsent(id, () => []).add(artifact);
  }

  final groups = map.entries
      .map(
        (e) => AiJobGroup(
          jobId: e.key,
          artifacts: e.value,
          createdAt: e.value
              .map((a) => a.createdAt)
              .whereType<DateTime>()
              .fold<DateTime?>(null, (latest, dt) {
            if (latest == null || dt.isAfter(latest)) return dt;
            return latest;
          }),
        ),
      )
      .toList();

  groups.sort((a, b) {
    final at = a.createdAt;
    final bt = b.createdAt;
    if (at == null && bt == null) return 0;
    if (at == null) return 1;
    if (bt == null) return -1;
    return bt.compareTo(at);
  });

  return groups;
}
