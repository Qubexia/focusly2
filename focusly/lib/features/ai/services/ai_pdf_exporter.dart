import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../data/models/ai_artifact_model.dart';
import '../data/models/ai_models.dart';
import 'ai_pdf_builder.dart';

/// Builds the PDF on the device and opens the system share/save sheet.
class AiPdfExporter {
  AiPdfExporter._();

  static AiPdfLabels _labels(AppLocalizations l10n) => AiPdfLabels(
        appName: l10n.aiBrandName,
        summary: l10n.aiPdfSummary,
        flashcards: l10n.aiPdfFlashcards,
        questions: l10n.aiPdfQuestions,
        answer: l10n.aiPdfAnswer,
        answerKey: l10n.aiPdfAnswerKey,
        explanation: l10n.aiPdfExplanation,
        page: (n, total) => l10n.aiPdfPage(n, total),
      );

  static String _fileName(String base) {
    final stamp = DateFormat('yyyyMMdd-HHmm').format(DateTime.now());
    final safe = base.replaceAll(RegExp(r'[\\/:*?"<>|\n]+'), ' ').trim();
    return '${safe.isEmpty ? 'zakerly' : safe} $stamp.pdf';
  }

  static Future<void> shareStudyPack(
    BuildContext context,
    List<AiArtifactModel> artifacts, {
    String? subjectName,
  }) async {
    final l10n = AppLocalizations.of(context);
    AiArtifactModel? byKind(String kind) {
      for (final a in artifacts) {
        if (a.kind == kind) return a;
      }
      return null;
    }

    final title = subjectName?.isNotEmpty == true ? subjectName! : l10n.aiStudyPack;
    final bytes = await buildStudyPackPdf(
      title: title,
      subtitle: '${l10n.aiStudyPack} · ${DateFormat.yMMMd(l10n.localeName).format(DateTime.now())}',
      summary: byKind('summary')?.summaryText ?? '',
      flashcards: byKind('flashcards')?.flashcards ?? const [],
      questions: byKind('questions')?.questions ?? const [],
      labels: _labels(l10n),
    );
    await Printing.sharePdf(bytes: bytes, filename: _fileName(title));
  }

  static Future<void> shareExam(BuildContext context, AiArtifactModel exam) async {
    final l10n = AppLocalizations.of(context);
    final title = exam.title.isNotEmpty ? exam.title : l10n.aiTypeExamTitle;
    final List<ExamQuestionModel> questions = exam.examQuestions;
    final bytes = await buildExamPdf(
      title: title,
      subtitle: '${l10n.aiTypeExamTitle} · ${l10n.aiQuestionsCount(questions.length)}',
      questions: questions,
      labels: _labels(l10n),
    );
    await Printing.sharePdf(bytes: bytes, filename: _fileName(title));
  }
}
