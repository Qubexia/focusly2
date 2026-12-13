import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/models/ai_models.dart';
import '../presentation/widgets/math_markdown.dart';
import 'ai_pdf_renderer.dart';

/// Labels the PDF needs, already translated by the caller.
class AiPdfLabels {
  const AiPdfLabels({
    required this.appName,
    required this.summary,
    required this.flashcards,
    required this.questions,
    required this.answer,
    required this.answerKey,
    required this.explanation,
    required this.page,
  });

  final String appName;
  final String summary;
  final String flashcards;
  final String questions;
  final String answer;
  final String answerKey;
  final String explanation;
  final String Function(int n, int total) page;
}

const _brand = Color(0xFF0088FF);
const _muted = Color(0xFF5B6B80);
const _soft = Color(0xFFF1F7FF);
const _line = Color(0xFFD6E4F5);

bool _isArabic(String text) => RegExp(r'[؀-ۿ]').hasMatch(text);

Widget _header(String title, String subtitle, AiPdfLabels labels) {
  return Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF0088FF), Color(0xFF3D6BFF)]),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(labels.appName, style: const TextStyle(color: Colors.white, fontSize: 10)),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
        ),
        if (subtitle.isNotEmpty)
          Text(subtitle, style: const TextStyle(color: Colors.white, fontSize: 10)),
      ],
    ),
  );
}

Widget _sectionTitle(String text) {
  return Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 8),
    child: Row(
      children: [
        Container(width: 4, height: 18, color: _brand),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _brand),
        ),
      ],
    ),
  );
}

Widget _rich(String text, bool rtl, {double size = 11.5, Color? color}) =>
    MathMarkdown(data: text, isRtl: rtl, fontSize: size, color: color);

Widget _card(List<Widget> children) {
  return Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
    decoration: BoxDecoration(
      color: _soft,
      border: Border.all(color: _line),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );
}

Widget _numbered(int n, String text, bool rtl) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        margin: const EdgeInsets.only(top: 3),
        constraints: const BoxConstraints(minWidth: 20),
        height: 20,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: _brand, borderRadius: BorderRadius.circular(6)),
        child: Text(
          '$n',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontSize: 10,
            height: 1.2,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(child: _rich('**$text**', rtl, size: 12)),
    ],
  );
}

Widget _footer(int page, int total, AiPdfLabels labels) {
  return Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Text(
      '${labels.appName} · ${labels.page(page, total)}',
      style: const TextStyle(fontSize: 9, color: _muted),
    ),
  );
}

/// One block per summary line, so long summaries break cleanly across pages.
List<Widget> _summaryBlocks(String summary, bool rtl) {
  final blocks = <Widget>[];
  for (final paragraph in summary.split(RegExp(r'\n\s*\n'))) {
    final lines = paragraph.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty);
    for (final line in lines) {
      final bullet = RegExp(r'^[-•*]\s+').hasMatch(line);
      final text = line.replaceFirst(RegExp(r'^[-•*]\s+'), '');
      blocks.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: bullet
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 9),
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(color: _brand, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: _rich(text, rtl)),
                  ],
                )
              : _rich(text, rtl),
        ),
      );
    }
    blocks.add(const SizedBox(height: 6));
  }
  return blocks;
}

/// Summary, flashcards and practice questions as an A4 PDF.
Future<Uint8List> buildStudyPackPdf({
  required String title,
  required String subtitle,
  required String summary,
  required List<Map<String, dynamic>> flashcards,
  required List<Map<String, dynamic>> questions,
  required AiPdfLabels labels,
}) {
  final sample = [
    summary,
    ...flashcards.map((c) => '${c['front']}'),
    ...questions.map((q) => '${q['question']}'),
  ].join(' ');
  final rtl = _isArabic(sample);

  final blocks = <Widget>[
    _header(title, subtitle, labels),
    if (summary.trim().isNotEmpty) ...[
      _sectionTitle(labels.summary),
      ..._summaryBlocks(summary, rtl),
    ],
    if (flashcards.isNotEmpty) ...[
      _sectionTitle(labels.flashcards),
      for (var i = 0; i < flashcards.length; i++)
        _card([
          _numbered(i + 1, '${flashcards[i]['front'] ?? ''}', rtl),
          _rich('${flashcards[i]['back'] ?? ''}', rtl),
        ]),
    ],
    if (questions.isNotEmpty) ...[
      _sectionTitle(labels.questions),
      for (var i = 0; i < questions.length; i++)
        _card([
          _numbered(i + 1, '${questions[i]['question'] ?? questions[i]['prompt'] ?? ''}', rtl),
          _rich('**${labels.answer}:** ${questions[i]['answer'] ?? ''}', rtl, color: _muted),
        ]),
    ],
  ];

  return renderBlocksToPdf(
    blocks: blocks,
    footer: (page, total) => _footer(page, total, labels),
    direction: rtl ? TextDirection.rtl : TextDirection.ltr,
    title: title,
  );
}

/// Exam paper: questions first, then the answer key.
Future<Uint8List> buildExamPdf({
  required String title,
  required String subtitle,
  required List<ExamQuestionModel> questions,
  required AiPdfLabels labels,
}) {
  final rtl = _isArabic(questions.map((q) => q.question).join(' ') + title);
  const latin = ['A', 'B', 'C', 'D', 'E', 'F'];
  const arabic = ['أ', 'ب', 'ج', 'د', 'هـ', 'و'];
  final marks = rtl ? arabic : latin;

  final blocks = <Widget>[
    _header(title, subtitle, labels),
    _sectionTitle(labels.questions),
    for (var i = 0; i < questions.length; i++)
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _numbered(i + 1, questions[i].question, rtl),
            for (var j = 0; j < questions[i].options.length && j < marks.length; j++)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 18, top: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      margin: const EdgeInsets.only(top: 2),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(color: _line),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(marks[j], style: const TextStyle(fontSize: 9, height: 1.2)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: _rich(questions[i].options[j], rtl)),
                  ],
                ),
              ),
            if (questions[i].options.isEmpty)
              Container(
                margin: const EdgeInsets.only(top: 6),
                height: questions[i].type == 'essay' ? 80 : 40,
                decoration: BoxDecoration(
                  border: Border.all(color: _line),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
          ],
        ),
      ),
    const PdfPageBreak(),
    _sectionTitle(labels.answerKey),
    for (var i = 0; i < questions.length; i++)
      _card([
        _numbered(i + 1, questions[i].answer, rtl),
        if (questions[i].explanation.isNotEmpty)
          _rich('${labels.explanation}: ${questions[i].explanation}', rtl, size: 10.5, color: _muted),
      ]),
  ];

  return renderBlocksToPdf(
    blocks: blocks,
    footer: (page, total) => _footer(page, total, labels),
    direction: rtl ? TextDirection.rtl : TextDirection.ltr,
    title: title,
  );
}
