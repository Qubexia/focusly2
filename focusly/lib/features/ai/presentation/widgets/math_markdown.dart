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
  MathSyntax()
    : super(r'\$\$([\s\S]+?)\$\$|\$([^\$\n]+?)\$', startCharacter: 0x24);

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
    final style = (parentStyle ?? textStyle ?? const TextStyle()).copyWith(
      height: 1.2,
    );

    final math = Directionality(
      textDirection: TextDirection.ltr,
      child: Math.tex(
        tex,
        mathStyle: display ? MathStyle.display : MathStyle.text,
        textStyle: style.copyWith(
          fontSize: (style.fontSize ?? 15) * (display ? 1.08 : 1.0),
        ),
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
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: math,
            ),
          ),
        ),
      );
    }

    // Simple inline maths becomes ordinary text. Flutter places several
    // WidgetSpans on a right-to-left line in reverse order, which would swap
    // the letters in "$a$ و $b$"; text follows the normal bidi rules.
    final plain = texToPlainText(tex);
    if (plain != null) {
      return Text.rich(
        TextSpan(text: '\u2066$plain\u2069', style: parentStyle ?? textStyle),
      );
    }

    return Text.rich(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: math,
          ),
        ),
      ),
    );
  }
}

bool looksArabic(String text) => RegExp(r'[؀-ۿ]').hasMatch(text);

const _texSymbols = <String, String>{
  'times': '×',
  'cdot': '·',
  'div': '÷',
  'pm': '±',
  'mp': '∓',
  'le': '≤',
  'leq': '≤',
  'ge': '≥',
  'geq': '≥',
  'ne': '≠',
  'neq': '≠',
  'approx': '≈',
  'equiv': '≡',
  'propto': '∝',
  'infty': '∞',
  'sim': '∼',
  'to': '→',
  'rightarrow': '→',
  'leftarrow': '←',
  'Rightarrow': '⇒',
  'leftrightarrow': '↔',
  'Leftrightarrow': '⇔',
  'degree': '°',
  'circ': '°',
  'angle': '∠',
  'perp': '⊥',
  'parallel': '∥',
  'triangle': '△',
  'in': '∈',
  'notin': '∉',
  'cup': '∪',
  'cap': '∩',
  'subset': '⊂',
  'emptyset': '∅',
  'forall': '∀',
  'exists': '∃',
  'partial': '∂',
  'sum': '∑',
  'prod': '∏',
  'int': '∫',
  'nabla': '∇',
  'ldots': '…',
  'cdots': '⋯',
  'dots': '…',
  'prime': '′',
  '%': '%',
  '\$': '\$',
  '#': '#',
  '&': '&',
  '{': '{',
  '}': '}',
  ',': ' ',
  ';': ' ',
  ':': ' ',
  '!': '',
  'quad': ' ',
  'qquad': '  ',
  ' ': ' ',
  'alpha': 'α',
  'beta': 'β',
  'gamma': 'γ',
  'delta': 'δ',
  'epsilon': 'ε',
  'varepsilon': 'ε',
  'zeta': 'ζ',
  'eta': 'η',
  'theta': 'θ',
  'iota': 'ι',
  'kappa': 'κ',
  'lambda': 'λ',
  'mu': 'μ',
  'nu': 'ν',
  'xi': 'ξ',
  'pi': 'π',
  'rho': 'ρ',
  'sigma': 'σ',
  'tau': 'τ',
  'phi': 'φ',
  'varphi': 'φ',
  'chi': 'χ',
  'psi': 'ψ',
  'omega': 'ω',
  'Gamma': 'Γ',
  'Delta': 'Δ',
  'Theta': 'Θ',
  'Lambda': 'Λ',
  'Pi': 'Π',
  'Sigma': 'Σ',
  'Phi': 'Φ',
  'Psi': 'Ψ',
  'Omega': 'Ω',
  'sin': 'sin',
  'cos': 'cos',
  'tan': 'tan',
  'log': 'log',
  'ln': 'ln',
  'lim': 'lim',
  'max': 'max',
  'min': 'min',
};

const _superscripts = <String, String>{
  '0': '⁰',
  '1': '¹',
  '2': '²',
  '3': '³',
  '4': '⁴',
  '5': '⁵',
  '6': '⁶',
  '7': '⁷',
  '8': '⁸',
  '9': '⁹',
  '+': '⁺',
  '-': '⁻',
  '=': '⁼',
  '(': '⁽',
  ')': '⁾',
  'n': 'ⁿ',
  '°': '°',
  '′': '′',
};

const _subscripts = <String, String>{
  '0': '₀',
  '1': '₁',
  '2': '₂',
  '3': '₃',
  '4': '₄',
  '5': '₅',
  '6': '₆',
  '7': '₇',
  '8': '₈',
  '9': '₉',
  '+': '₊',
  '-': '₋',
  '=': '₌',
  '(': '₍',
  ')': '₎',
};

/// Renders simple TeX as plain Unicode text ("c^2 = 25" → "c² = 25",
/// "\frac{1}{2}" → "1/2"), or returns null when it needs real typesetting.
String? texToPlainText(String tex) {
  final out = _TexPlain(tex.trim()).run();
  if (out == null || out.trim().isEmpty) return null;
  return out.replaceAll(RegExp(r' {2,}'), ' ').trim();
}

class _TexPlain {
  _TexPlain(this.src);

  final String src;
  int i = 0;

  String? run() {
    final out = _sequence(untilBrace: false);
    return i == src.length ? out : null;
  }

  /// Reads until the end (or a closing brace when inside a group).
  String? _sequence({required bool untilBrace}) {
    final buffer = StringBuffer();
    while (i < src.length) {
      final ch = src[i];
      if (ch == '}') {
        if (!untilBrace) return null;
        return buffer.toString();
      }
      final atom = _atom();
      if (atom == null) return null;
      if (i < src.length && (src[i] == '^' || src[i] == '_')) {
        final isSup = src[i] == '^';
        i++;
        final script = _argument();
        if (script == null) return null;
        final mapped = _mapScript(script, isSup ? _superscripts : _subscripts);
        if (mapped == null) return null;
        buffer
          ..write(atom)
          ..write(mapped);
        continue;
      }
      buffer.write(atom);
    }
    return untilBrace ? null : buffer.toString();
  }

  String? _mapScript(String script, Map<String, String> table) {
    final out = StringBuffer();
    for (final rune in script.runes) {
      final mapped = table[String.fromCharCode(rune)];
      if (mapped == null) return null;
      out.write(mapped);
    }
    return out.toString();
  }

  /// One unit: a character, a {group} or a command.
  String? _atom() {
    final ch = src[i];
    if (ch == '{') {
      i++;
      final inner = _sequence(untilBrace: true);
      if (inner == null || i >= src.length) return null;
      i++; // closing brace
      return inner;
    }
    if (ch == '\\') return _command();
    if (ch == '^' || ch == '_' || ch == '&') return null;
    i++;
    if (ch == '-') return '−';
    if (ch == '*') return '×';
    return ch;
  }

  /// A superscript / subscript argument: one character or a {group}.
  String? _argument() {
    while (i < src.length && src[i] == ' ') {
      i++;
    }
    if (i >= src.length) return null;
    if (src[i] == '{') {
      i++;
      final inner = _sequence(untilBrace: true);
      if (inner == null || i >= src.length) return null;
      i++;
      return inner.replaceAll('−', '-');
    }
    if (src[i] == '\\') {
      final command = _command();
      return command;
    }
    return src[i++];
  }

  String? _command() {
    i++; // backslash
    if (i >= src.length) return null;
    final start = i;
    if (RegExp(r'[A-Za-z]').hasMatch(src[i])) {
      while (i < src.length && RegExp(r'[A-Za-z]').hasMatch(src[i])) {
        i++;
      }
    } else {
      i++;
    }
    final name = src.substring(start, i);
    switch (name) {
      case 'text':
      case 'mathrm':
      case 'textbf':
      case 'mathbf':
      case 'operatorname':
        return _group();
      case 'left':
      case 'right':
        if (i >= src.length) return null;
        final delimiter = src[i++];
        return delimiter == '.' ? '' : delimiter;
      case 'sqrt':
        final body = _group();
        if (body == null) return null;
        return body.runes.length == 1 ? '√$body' : '√($body)';
      case 'frac':
      case 'dfrac':
      case 'tfrac':
        final top = _group();
        final bottom = _group();
        if (top == null || bottom == null) return null;
        String wrap(String part) =>
            RegExp(r'^[\w.]+$').hasMatch(part) ? part : '($part)';
        return '${wrap(top)}/${wrap(bottom)}';
      default:
        final symbol = _texSymbols[name];
        // TeX drops the space after a letter such as \Delta ("\Delta v").
        if (symbol != null && RegExp(r'^[α-ωΑ-Ω]$').hasMatch(symbol)) {
          while (i < src.length && src[i] == ' ') {
            i++;
          }
        }
        return symbol;
    }
  }

  String? _group() {
    while (i < src.length && src[i] == ' ') {
      i++;
    }
    if (i >= src.length || src[i] != '{') return null;
    i++;
    final inner = _sequence(untilBrace: true);
    if (inner == null || i >= src.length) return null;
    i++;
    return inner;
  }
}
