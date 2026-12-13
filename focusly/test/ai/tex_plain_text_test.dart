import 'package:flutter_test/flutter_test.dart';
import 'package:zakerly/features/ai/presentation/widgets/math_markdown.dart';

void main() {
  test('simple TeX becomes plain text', () {
    expect(texToPlainText('a'), 'a');
    expect(texToPlainText('a = 3'), 'a = 3');
    expect(texToPlainText('c^2 = 25'), 'c² = 25');
    expect(texToPlainText('a^2 + b^2 = c^2'), 'a² + b² = c²');
    expect(texToPlainText(r'3 \times 3 = 9'), '3 × 3 = 9');
    expect(texToPlainText(r'\frac{1}{2}'), '1/2');
    expect(texToPlainText(r'\frac{a+b}{2}'), '(a+b)/2');
    expect(texToPlainText(r'\sqrt{25} = 5'), '√(25) = 5');
    expect(texToPlainText(r'\sqrt{x}'), '√x');
    expect(texToPlainText('x_1 - x_2'), 'x₁ − x₂');
    expect(texToPlainText(r'10^{-3}'), '10⁻³');
    expect(texToPlainText(r'90^\circ'), '90°');
    expect(texToPlainText(r'\Delta v = 5\,\text{m/s}'), 'Δv = 5 m/s');
    expect(texToPlainText(r'F = ma'), 'F = ma');
    expect(texToPlainText(r'\left( x \right)'), '( x )');
  });

  test('complex TeX keeps real typesetting', () {
    expect(texToPlainText(r'x^{ab}'), isNull);
    expect(texToPlainText(r'v_{max}'), isNull);
    expect(texToPlainText(r'\begin{matrix} 1 \end{matrix}'), isNull);
    expect(texToPlainText(r'\overline{AB}'), isNull);
    expect(texToPlainText('a & b'), isNull);
    expect(texToPlainText('{a'), isNull);
    expect(texToPlainText('a}'), isNull);
  });
}
