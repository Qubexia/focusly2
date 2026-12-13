import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../data/models/ai_artifact_model.dart';
import '../../data/models/ai_models.dart';
import '../widgets/ai_type_style.dart';
import '../widgets/math_markdown.dart';

/// Explanation or step-by-step solution, rendered as Markdown with LaTeX.
class AiAnswerPage extends StatelessWidget {
  const AiAnswerPage({super.key, required this.artifact});

  final AiArtifactModel artifact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final type = artifact.kind == 'solution' ? AiJobType.solve : AiJobType.explain;
    final style = AiTypeStyle.of(type);
    final title = artifact.title.isNotEmpty ? artifact.title : type.title(l10n);
    final isRtl = looksArabic('${artifact.title} ${artifact.markdown}');

    return Scaffold(
      appBar: AppBar(
        title: Text(type.title(l10n)),
        actions: [
          IconButton(
            tooltip: l10n.aiCopyText,
            icon: const Icon(Icons.copy_rounded),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: '$title\n\n${artifact.markdown}'));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.aiCopied)),
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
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
                  Icon(style.icon, color: Colors.white, size: 32),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // AI answers can be wrong; the plan requires a permanent notice here.
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E0),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF5C26B)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: Color(0xFFB7791F),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.aiAnswerDisclaimer,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF7A4E0B),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (artifact.askedQuestion.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: style.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Directionality(
                textDirection: looksArabic(artifact.askedQuestion)
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.aiYourQuestion,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: style.color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(artifact.askedQuestion, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
            ),
            child: MathMarkdown(data: artifact.markdown, isRtl: isRtl),
          ),
          if (artifact.truncated) ...[
            const SizedBox(height: 10),
            Text(l10n.aiAnswerTruncated, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
