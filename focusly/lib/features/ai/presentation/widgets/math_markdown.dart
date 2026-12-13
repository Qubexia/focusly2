import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;

import '../../../../core/theme/app_colors.dart';

/// Markdown with LaTeX: `$...$` renders inline, `$$...$$` on its own line.
class MathMarkdown extends StatelessWidget {
  const MathMarkdown({
    super.key,
    required this.data,
    this.isRtl = false,
    this.fontSize = 15.5,
    this.color,
  });

  final String data;
  final bool isRtl;
  final double fontSize;

  /// Body text colour; defaults to the theme's.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final body = theme.textTheme.bodyLarge?.copyWith(
      height: 1.75,
      fontSize: fontSize,
      color: color,
    );
    final headingColor = isDark ? Colors.white : AppColors.textPrimaryLight;

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: MarkdownBody(
        data: data,
        selectable: false,
        softLineBreak: true,
        extensionSet: md.ExtensionSet.gitHubFlavored,
        inlineSyntaxes: [MathSyntax()],
        builders: {'math': MathBuilder(textStyle: body)},
        styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
          p: body,
          listBullet: body,
          strong: body?.copyWith(fontWeight: FontWeight.w800),
          h1: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: headingColor,
            height: 1.4,
          ),
          h2: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
            height: 1.5,
          ),
          h3: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: headingColor,
            height: 1.5,
          ),
          h2Padding: const EdgeInsets.only(top: 14, bottom: 2),
          h3Padding: const EdgeInsets.only(top: 10),
          blockSpacing: 12,
          listIndent: 22,
          horizontalRuleDecoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
              ),
            ),
          ),
          blockquoteDecoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          code: body?.copyWith(
            fontFamily: 'monospace',
            backgroundColor: AppColors.primary.withValues(alpha: 0.08),
          ),
          codeblockDecoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

/// Turns `$$tex$$` and `$tex$` into `<math display="block|inline">` elements.
class MathSyntax extends md.InlineSyntax {
  MathSyntax() : super(r'\$\$([\s\S]+?)\$\$|\$([^\$\n]+?)\$', startCharacter: 0x24);

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final display = match[1] != null;
    final tex = (match[1] ?? match[2] ?? '').trim();
    if (tex.isEmpty) return false;
    final element = md.Element.text('math', tex)
      ..attributes['display'] = display ? 'block' : 'inline';
    parser.addNode(element);
    return true;
  }
}

class MathBuilder extends MarkdownElementBuilder {
  MathBuilder({this.textStyle});

  final TextStyle? textStyle;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final tex = element.textContent;
    final display = element.attributes['display'] == 'block';
    final style = (parentStyle ?? textStyle ?? const TextStyle()).copyWith(height: 1.2);

    final math = Directionality(
      textDirection: TextDirection.ltr,
      child: Math.tex(
        tex,
        mathStyle: display ? MathStyle.display : MathStyle.text,
        textStyle: style.copyWith(fontSize: (style.fontSize ?? 15) * (display ? 1.08 : 1.0)),
        onErrorFallback: (_) => Text(tex, style: style),
      ),
    );

    if (display) {
      // The source already breaks the line before a display equation (soft
      // line breaks are kept), so it sits on its own line; wide ones scroll.
      return Text.rich(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: math),
          ),
        ),
      );
    }

    return Text.rich(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: math),
        ),
      ),
    );
  }
}

bool looksArabic(String text) => RegExp(r'[؀-ۿ]').hasMatch(text);
