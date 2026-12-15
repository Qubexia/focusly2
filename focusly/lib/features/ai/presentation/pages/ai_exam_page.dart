import 'package:flutter/material.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/ai_artifact_model.dart';
import '../../data/models/ai_models.dart';
import '../../services/ai_pdf_exporter.dart';
import '../widgets/ai_type_style.dart';
import '../widgets/math_markdown.dart';
import 'ai_create_page.dart';
import 'ai_quiz_page.dart' show optionLetter;

/// Exam questions with model answers the student reveals one by one.
class AiExamPage extends StatefulWidget {
  const AiExamPage({super.key, required this.exam});

  final AiArtifactModel exam;

  @override
  State<AiExamPage> createState() => _AiExamPageState();
}

class _AiExamPageState extends State<AiExamPage> {
  late final List<ExamQuestionModel> _questions = widget.exam.examQuestions;
  final Set<int> _revealed = {};
  bool _exporting = false;

  bool get _allRevealed => _revealed.length == _questions.length;

  Future<void> _exportPdf() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);
    try {
      await AiPdfExporter.shareExam(context, widget.exam);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.aiPdfFailed)));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = AiTypeStyle.of(AiJobType.examQuestions);
    final title = widget.exam.title.isNotEmpty ? widget.exam.title : l10n.aiTypeExamTitle;
    final isRtl = looksArabic(_questions.take(3).map((q) => q.question).join(' ') + title);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiTypeExamTitle),
        actions: [
          IconButton(
            tooltip: l10n.aiDownloadPdf,
            onPressed: _exporting || _questions.isEmpty ? null : _exportPdf,
            icon: _exporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
          ),
        ],
      ),
      body: _questions.isEmpty
          ? Center(child: Text(l10n.aiQuizEmpty))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: style.gradient),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Directionality(
                    textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
                    child: Row(
                      children: [
                        Icon(style.icon, color: Colors.white, size: 34),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.aiQuestionsCount(_questions.length),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() {
                          if (_allRevealed) {
                            _revealed.clear();
                          } else {
                            _revealed.addAll(List.generate(_questions.length, (i) => i));
                          }
                        }),
                        icon: Icon(
                          _allRevealed ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        ),
                        label: Text(_allRevealed ? l10n.aiExamHideAnswers : l10n.aiExamShowAnswers),
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AiCreatePage(
                              type: AiJobType.quiz,
                              subjectId: widget.exam.subjectId,
                              sourceJobId: widget.exam.jobId,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.quiz_outlined),
                        label: Text(l10n.aiQuizMeOnThis),
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < _questions.length; i++)
                  _ExamCard(
                    number: i + 1,
                    question: _questions[i],
                    revealed: _revealed.contains(i),
                    accent: style.color,
                    isRtl: isRtl,
                    onToggle: () => setState(() {
                      if (!_revealed.remove(i)) _revealed.add(i);
                    }),
                  ),
              ],
            ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({
    required this.number,
    required this.question,
    required this.revealed,
    required this.accent,
    required this.isRtl,
    required this.onToggle,
  });

  final int number;
  final ExamQuestionModel question;
  final bool revealed;
  final Color accent;
  final bool isRtl;
  final VoidCallback onToggle;

  String _typeLabel(AppLocalizations l10n) {
    switch (question.type) {
      case 'mcq':
        return l10n.aiExamTypeMcq;
      case 'true_false':
        return l10n.aiExamTypeTrueFalse;
      case 'essay':
        return l10n.aiExamTypeEssay;
      default:
        return l10n.aiExamTypeShort;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final correct = question.correctOptionIndex;
    const success = Color(0xFF12B886);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.6)),
      ),
      child: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$number',
                    style: TextStyle(color: accent, fontWeight: FontWeight.w900),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _typeLabel(l10n),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            MathMarkdown(data: question.question, isRtl: isRtl),
            if (question.options.isNotEmpty) const SizedBox(height: 10),
            for (var i = 0; i < question.options.length; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: revealed && i == correct ? success.withValues(alpha: 0.1) : null,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: revealed && i == correct
                        ? success
                        : theme.dividerColor.withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      '${optionLetter(i, isRtl)})',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: MathMarkdown(data: question.options[i], isRtl: isRtl)),
                    if (revealed && i == correct)
                      const Icon(Icons.check_circle_rounded, color: success, size: 20),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 200),
              crossFadeState: revealed ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              firstChild: Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: onToggle,
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: Text(l10n.aiExamShowAnswer),
                ),
              ),
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: success.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.aiExamModelAnswer,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: success,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        MathMarkdown(data: question.answer, isRtl: isRtl),
                        if (question.explanation.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          MathMarkdown(data: question.explanation, isRtl: isRtl),
                        ],
                      ],
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: onToggle,
                      icon: const Icon(Icons.visibility_off_outlined, size: 18),
                      label: Text(l10n.aiExamHideAnswer),
                      style: TextButton.styleFrom(foregroundColor: AppColors.textSecondaryLight),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
