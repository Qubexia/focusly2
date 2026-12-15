import 'package:flutter/material.dart';

import '../../data/models/ai_artifact_model.dart';
import '../../data/models/ai_models.dart';
import 'ai_answer_page.dart';
import 'ai_artifact_viewer_page.dart';
import 'ai_exam_page.dart';
import 'ai_quiz_page.dart';

/// Opens the right screen for the artifacts of one job.
Future<void> openAiResult(
  BuildContext context,
  List<AiArtifactModel> artifacts, {
  bool replace = false,
  String? subjectName,
}) {
  final type = AiJobType.ofArtifacts(artifacts);
  final Widget page;
  switch (type) {
    case AiJobType.quiz:
      page = AiQuizPage(quiz: artifacts.firstWhere((a) => a.kind == 'quiz'));
    case AiJobType.examQuestions:
      page = AiExamPage(
        exam: artifacts.firstWhere((a) => a.kind == 'exam_questions'),
      );
    case AiJobType.explain:
    case AiJobType.solve:
      page = AiAnswerPage(
        artifact: artifacts.firstWhere(
          (a) => a.kind == 'explanation' || a.kind == 'solution',
        ),
      );
    case AiJobType.studyPack:
      page = AiArtifactViewerPage(artifacts: artifacts, subjectName: subjectName);
  }
  final route = MaterialPageRoute<void>(builder: (_) => page);
  final navigator = Navigator.of(context);
  return replace ? navigator.pushReplacement(route) : navigator.push(route);
}
