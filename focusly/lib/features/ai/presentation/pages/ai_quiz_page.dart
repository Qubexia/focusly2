import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/ai_artifact_model.dart';
import '../../data/models/ai_models.dart';
import '../../data/repositories/ai_repository.dart';
import '../widgets/ai_type_style.dart';
import '../widgets/math_markdown.dart';
import 'ai_quiz_result_page.dart';

/// One question at a time; answers are graded by the server on submit.
class AiQuizPage extends StatefulWidget {
  const AiQuizPage({super.key, required this.quiz, this.repository});

  final AiArtifactModel quiz;
  final AiRepository? repository;

  @override
  State<AiQuizPage> createState() => _AiQuizPageState();
}

class _AiQuizPageState extends State<AiQuizPage> {
  late final List<QuizQuestionModel> _questions = widget.quiz.quizQuestions;
  late final List<int?> _answers = List<int?>.filled(_questions.length, null);
  late final AiRepository _repository = widget.repository ?? AiRepository();
  final PageController _pages = PageController();
  final DateTime _startedAt = DateTime.now();
  int _index = 0;
  bool _submitting = false;

  bool get _isRtl => looksArabic(
        _questions.take(3).map((q) => '${q.question} ${q.options.join(' ')}').join(' '),
      );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= _questions.length) return;
    _pages.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final unanswered = _answers.where((a) => a == null).length;
    if (unanswered > 0) {
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.aiQuizUnansweredTitle),
          content: Text(l10n.aiQuizUnansweredBody(unanswered)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.aiQuizKeepAnswering),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.aiQuizSubmit),
            ),
          ],
        ),
      );
      if (go != true || !mounted) return;
    }

    setState(() => _submitting = true);
    try {
      final grade = await _repository.submitQuizAttempt(
        artifactId: widget.quiz.id,
        answers: _answers,
        durationSec: DateTime.now().difference(_startedAt).inSeconds,
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => AiQuizResultPage(quiz: widget.quiz, grade: grade),
        ),
      );
    } on DioException catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.aiQuizSubmitFailed),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = AiTypeStyle.of(AiJobType.quiz);
    final title = widget.quiz.title.isNotEmpty ? widget.quiz.title : l10n.aiTypeQuizTitle;

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(child: Text(l10n.aiQuizEmpty)),
      );
    }

    final isLast = _index == _questions.length - 1;
    final answeredCount = _answers.where((a) => a != null).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Row(
              children: [
                Text(
                  l10n.aiQuizProgress(_index + 1, _questions.length),
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Text(
                  l10n.aiQuizAnsweredCount(answeredCount, _questions.length),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (_index + 1) / _questions.length,
                minHeight: 8,
                color: style.color,
                backgroundColor: style.color.withValues(alpha: 0.14),
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: _questions.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => _QuestionView(
                question: _questions[i],
                selected: _answers[i],
                accent: style.color,
                isRtl: _isRtl,
                onSelect: (choice) => setState(() => _answers[i] = choice),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _index == 0 || _submitting ? null : () => _goTo(_index - 1),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      child: Text(l10n.aiQuizPrevious),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _submitting
                          ? null
                          : isLast
                              ? _submit
                              : () => _goTo(_index + 1),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: style.color,
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                            )
                          : Text(isLast ? l10n.aiQuizSubmit : l10n.aiQuizNext),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.question,
    required this.selected,
    required this.accent,
    required this.isRtl,
    required this.onSelect,
  });

  final QuizQuestionModel question;
  final int? selected;
  final Color accent;
  final bool isRtl;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.16 : 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: MathMarkdown(data: question.question, isRtl: isRtl),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < question.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OptionTile(
                letter: optionLetter(i, isRtl),
                text: question.options[i],
                selected: selected == i,
                accent: accent,
                isRtl: isRtl,
                onTap: () => onSelect(i),
              ),
            ),
        ],
      ),
    );
  }
}

String optionLetter(int index, bool arabic) {
  const latin = ['A', 'B', 'C', 'D', 'E', 'F'];
  const ar = ['أ', 'ب', 'ج', 'د', 'هـ', 'و'];
  final list = arabic ? ar : latin;
  return index < list.length ? list[index] : '${index + 1}';
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.letter,
    required this.text,
    required this.selected,
    required this.accent,
    required this.isRtl,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final Color accent;
  final bool isRtl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = selected ? accent : theme.dividerColor.withValues(alpha: 0.7);
    return Material(
      color: selected ? accent.withValues(alpha: 0.12) : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: selected ? 2 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? accent : accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  letter,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : accent,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: MathMarkdown(data: text, isRtl: isRtl)),
            ],
          ),
        ),
      ),
    );
  }
}
