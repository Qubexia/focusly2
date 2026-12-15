import 'package:flutter/material.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/ai_artifact_model.dart';
import '../../data/models/ai_models.dart';
import '../widgets/ai_type_style.dart';
import '../widgets/math_markdown.dart';
import 'ai_quiz_page.dart';

class AiQuizResultPage extends StatelessWidget {
  const AiQuizResultPage({super.key, required this.quiz, required this.grade});

  final AiArtifactModel quiz;
  final QuizGradeModel grade;

  static const _success = Color(0xFF12B886);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final questions = quiz.quizQuestions;
    final style = AiTypeStyle.of(AiJobType.quiz);
    final isRtl = looksArabic(questions.take(3).map((q) => q.question).join(' '));
    final message = grade.percent >= 85
        ? l10n.aiQuizResultExcellent
        : grade.percent >= 60
            ? l10n.aiQuizResultGood
            : l10n.aiQuizResultKeepGoing;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aiQuizResultTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: style.gradient),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  height: 96,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: grade.total == 0 ? 0 : grade.score / grade.total,
                        strokeWidth: 9,
                        color: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
                      ),
                      Center(
                        child: Text(
                          '${grade.percent}%',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.aiQuizScore(grade.score, grade.total),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.92),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Stat(label: l10n.aiQuizCorrect, value: grade.score, color: _success),
              const SizedBox(width: 10),
              _Stat(label: l10n.aiQuizWrong, value: grade.wrong, color: AppColors.error),
              const SizedBox(width: 10),
              _Stat(label: l10n.aiQuizSkipped, value: grade.skipped, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            l10n.aiQuizReview,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final result in grade.results)
            if (result.questionIndex < questions.length)
              _ReviewCard(
                number: result.questionIndex + 1,
                question: questions[result.questionIndex],
                result: result,
                isRtl: isRtl,
              ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(builder: (_) => AiQuizPage(quiz: quiz)),
                  ),
                  icon: const Icon(Icons.replay_rounded),
                  label: Text(l10n.aiQuizRetry),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  child: Text(l10n.aiQuizDone),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.number,
    required this.question,
    required this.result,
    required this.isRtl,
  });

  final int number;
  final QuizQuestionModel question;
  final QuizAnswerResult result;
  final bool isRtl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ok = result.isCorrect;
    final badgeColor = ok
        ? AiQuizResultPage._success
        : result.selectedIndex == null
            ? Colors.grey
            : AppColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
      ),
      child: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: badgeColor,
                  child: Icon(
                    ok
                        ? Icons.check_rounded
                        : result.selectedIndex == null
                            ? Icons.remove_rounded
                            : Icons.close_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MathMarkdown(data: '**$number.** ${question.question}', isRtl: isRtl),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < question.options.length; i++)
              _ReviewOption(
                letter: optionLetter(i, isRtl),
                text: question.options[i],
                isCorrect: i == result.correctIndex,
                isWrongPick: i == result.selectedIndex && !ok,
                isRtl: isRtl,
              ),
            if (result.selectedIndex == null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.aiQuizNotAnswered,
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
              ),
            if (result.explanation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: MathMarkdown(data: result.explanation, isRtl: isRtl),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReviewOption extends StatelessWidget {
  const _ReviewOption({
    required this.letter,
    required this.text,
    required this.isCorrect,
    required this.isWrongPick,
    required this.isRtl,
  });

  final String letter;
  final String text;
  final bool isCorrect;
  final bool isWrongPick;
  final bool isRtl;

  @override
  Widget build(BuildContext context) {
    final color = isCorrect
        ? AiQuizResultPage._success
        : isWrongPick
            ? AppColors.error
            : null;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color?.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color ?? Theme.of(context).dividerColor.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          Text('$letter)', style: TextStyle(fontWeight: FontWeight.w800, color: color)),
          const SizedBox(width: 8),
          Expanded(child: MathMarkdown(data: text, isRtl: isRtl)),
          if (isCorrect) Icon(Icons.check_circle_rounded, color: color, size: 20),
          if (isWrongPick) Icon(Icons.cancel_rounded, color: color, size: 20),
        ],
      ),
    );
  }
}
