import 'package:flutter/material.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../data/models/ai_models.dart';

/// Icon, colours and copy for each AI job type.
class AiTypeStyle {
  const AiTypeStyle({
    required this.icon,
    required this.color,
    required this.gradient,
  });

  final IconData icon;
  final Color color;
  final List<Color> gradient;

  static AiTypeStyle of(AiJobType type) {
    switch (type) {
      case AiJobType.studyPack:
        return const AiTypeStyle(
          icon: Icons.auto_stories_rounded,
          color: Color(0xFF0088FF),
          gradient: [Color(0xFF0088FF), Color(0xFF3D6BFF)],
        );
      case AiJobType.examQuestions:
        return const AiTypeStyle(
          icon: Icons.assignment_rounded,
          color: Color(0xFF7C4DFF),
          gradient: [Color(0xFF7C4DFF), Color(0xFF5B5BF0)],
        );
      case AiJobType.quiz:
        return const AiTypeStyle(
          icon: Icons.quiz_rounded,
          color: Color(0xFFFF8A00),
          gradient: [Color(0xFFFF9F1C), Color(0xFFFF6B3D)],
        );
      case AiJobType.explain:
        return const AiTypeStyle(
          icon: Icons.lightbulb_rounded,
          color: Color(0xFF00A86B),
          gradient: [Color(0xFF12B886), Color(0xFF0CA678)],
        );
      case AiJobType.solve:
        return const AiTypeStyle(
          icon: Icons.calculate_rounded,
          color: Color(0xFFE64980),
          gradient: [Color(0xFFF06595), Color(0xFFD6336C)],
        );
    }
  }
}

extension AiJobTypeText on AiJobType {
  String title(AppLocalizations l10n) {
    switch (this) {
      case AiJobType.studyPack:
        return l10n.aiTypeStudyPackTitle;
      case AiJobType.examQuestions:
        return l10n.aiTypeExamTitle;
      case AiJobType.quiz:
        return l10n.aiTypeQuizTitle;
      case AiJobType.explain:
        return l10n.aiTypeExplainTitle;
      case AiJobType.solve:
        return l10n.aiTypeSolveTitle;
    }
  }

  String subtitle(AppLocalizations l10n) {
    switch (this) {
      case AiJobType.studyPack:
        return l10n.aiTypeStudyPackSubtitle;
      case AiJobType.examQuestions:
        return l10n.aiTypeExamSubtitle;
      case AiJobType.quiz:
        return l10n.aiTypeQuizSubtitle;
      case AiJobType.explain:
        return l10n.aiTypeExplainSubtitle;
      case AiJobType.solve:
        return l10n.aiTypeSolveSubtitle;
    }
  }

  String working(AppLocalizations l10n) {
    switch (this) {
      case AiJobType.studyPack:
        return l10n.aiWorkingStudyPack;
      case AiJobType.examQuestions:
        return l10n.aiWorkingExam;
      case AiJobType.quiz:
        return l10n.aiWorkingQuiz;
      case AiJobType.explain:
        return l10n.aiWorkingExplain;
      case AiJobType.solve:
        return l10n.aiWorkingSolve;
    }
  }
}
