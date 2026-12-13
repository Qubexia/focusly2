import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zakerly/features/ai/data/models/ai_models.dart';
import 'package:zakerly/features/ai/services/ai_pdf_builder.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    ByteData load(String path) =>
        File(path).readAsBytesSync().buffer.asByteData();
    final loader = FontLoader('ZakerlyPdf')
      ..addFont(Future.value(load('assets/fonts/Cairo-Regular.ttf')))
      ..addFont(Future.value(load('assets/fonts/Cairo-Bold.ttf')));
    await loader.load();
  });
  final labels = AiPdfLabels(
    appName: 'ذاكرلي',
    summary: 'الملخص',
    flashcards: 'بطاقات المراجعة',
    questions: 'الأسئلة',
    answer: 'الإجابة',
    answerKey: 'نموذج الإجابة',
    explanation: 'التوضيح',
    page: (n, total) => 'صفحة $n من $total',
  );

  testWidgets('builds an Arabic study pack PDF', (tester) async {
    final bytes = (await tester.runAsync(
      () => buildStudyPackPdf(
        title: 'الفيزياء',
        subtitle: 'حزمة المراجعة · 13 ديسمبر 2026',
        summary:
            'قوانين نيوتن الثلاثة تصف العلاقة بين القوة والحركة.\n\n- القانون الأول: الجسم يبقى ساكناً ما لم تؤثر عليه قوة.\n- القانون الثاني: F = m × a حيث القوة تساوي الكتلة في التسارع.\n- القانون الثالث: لكل فعل رد فعل مساوٍ له في المقدار.',
        flashcards: [
          {
            'front': 'ما هو القصور الذاتي؟',
            'back': 'ميل الجسم لمقاومة تغيير حالته الحركية.',
          },
          {'front': 'ما وحدة القوة؟', 'back': 'النيوتن (N) ويساوي 1 kg·m/s².'},
        ],
        questions: [
          {
            'question':
                'احسب القوة اللازمة لتسريع جسم كتلته 5 kg بتسارع 2 m/s².',
            'answer': 'F = 5 × 2 = 10 N',
          },
        ],
        labels: labels,
      ),
    ))!;
    expect(bytes.length, greaterThan(1000));
    final out = Platform.environment['AI_PDF_OUT'];
    if (out != null) File('$out/study_pack.pdf').writeAsBytesSync(bytes);
  });

  testWidgets('spreads a long study pack over several pages', (tester) async {
    final bytes = (await tester.runAsync(
      () => buildStudyPackPdf(
        title: 'الأحياء',
        subtitle: 'حزمة المراجعة',
        summary: List.filled(
          6,
          'البناء الضوئي عملية تستخدم فيها النباتات ضوء الشمس والماء وثاني أكسيد الكربون لإنتاج الجلوكوز والأكسجين داخل البلاستيدات الخضراء.',
        ).join('\n\n'),
        flashcards: [
          for (var i = 0; i < 14; i++)
            {
              'front': 'سؤال مراجعة رقم ${i + 1} عن البناء الضوئي؟',
              'back':
                  'إجابة مفصلة توضح الفكرة الأساسية في سطرين تقريباً لهذا السؤال.',
            },
        ],
        questions: [
          for (var i = 0; i < 8; i++)
            {
              'question': 'سؤال تدريبي رقم ${i + 1}؟',
              'answer': 'الإجابة النموذجية للسؤال.',
            },
        ],
        labels: labels,
      ),
    ))!;
    expect(_pageCount(bytes), greaterThan(1));
  });

  testWidgets('builds an exam PDF with an answer key', (tester) async {
    final bytes = (await tester.runAsync(
      () => buildExamPdf(
        title: 'امتحان قوانين نيوتن',
        subtitle: 'أسئلة امتحان · 3 أسئلة',
        questions: const [
          ExamQuestionModel(
            type: 'mcq',
            question: 'ما المعادلة الرياضية لقانون نيوتن الثاني؟',
            options: ['F = m + a', 'F = m × a', 'F = m / a', 'F = a / m'],
            answer: 'F = m × a',
            explanation: 'القوة تساوي الكتلة مضروبة في التسارع.',
          ),
          ExamQuestionModel(
            type: 'true_false',
            question: 'تتسارع الأجسام الأثقل أكثر عند نفس القوة.',
            options: ['صح', 'خطأ'],
            answer: 'خطأ',
            explanation: 'الكتلة الأكبر تعني تسارعاً أقل.',
          ),
          ExamQuestionModel(
            type: 'essay',
            question: 'اشرح قانون نيوتن الثالث مع مثال.',
            options: [],
            answer:
                'لكل فعل رد فعل مساوٍ له ومعاكس في الاتجاه، مثل اندفاع الصاروخ.',
            explanation: '',
          ),
        ],
        labels: labels,
      ),
    ))!;
    // Questions on one page, the answer key on the next.
    expect(_pageCount(bytes), 2);
    final out = Platform.environment['AI_PDF_OUT'];
    if (out != null) File('$out/exam.pdf').writeAsBytesSync(bytes);
  });
}

int _pageCount(List<int> bytes) => RegExp(
  r'/Type\s*/Page(?!s)',
).allMatches(String.fromCharCodes(bytes)).length;
