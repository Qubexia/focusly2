import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Font family bundled for PDF export (Cairo, see pubspec.yaml).
const pdfFontFamily = 'ZakerlyPdf';

/// A4 in PDF points; one logical pixel = one point.
const _pageSize = Size(595, 842);
const _margin = EdgeInsets.fromLTRB(36, 34, 36, 0);
const _footerHeight = 40.0;

double get pdfContentWidth => _pageSize.width - _margin.horizontal;
double get _contentHeight => _pageSize.height - _margin.top - _footerHeight;

/// Put in a block list to start a new page.
class PdfPageBreak extends StatelessWidget {
  const PdfPageBreak({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Lays [blocks] out on A4 pages with Flutter's own text engine (so Arabic
/// shaping, mixed numbers and diacritics come out right), then wraps each
/// page image into a PDF. A block never splits across pages.
Future<Uint8List> renderBlocksToPdf({
  required List<Widget> blocks,
  required Widget Function(int page, int total) footer,
  required TextDirection direction,
  required String title,
  double pixelRatio = 2.6,
}) async {
  Widget frame(Widget child, Size size) =>
      _PdfFrame(direction: direction, size: size, child: child);

  // 1. Measure every block at the content width. (GlobalKeys can't be used:
  // they resolve through the app's own BuildOwner, not the offscreen one.)
  final heights = List<double>.filled(blocks.length, 0);
  await _offscreen<void>(
    frame(
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < blocks.length; i++)
            _SizeProbe(
              onSize: (size) => heights[i] = size.height,
              child: blocks[i],
            ),
        ],
      ),
      Size(pdfContentWidth, 100000),
    ),
    Size(pdfContentWidth, 100000),
    (_) async {},
  );

  // 2. Fill pages greedily.
  final pages = <List<int>>[];
  var current = <int>[];
  var used = 0.0;
  for (var i = 0; i < blocks.length; i++) {
    final h = heights[i];
    if (blocks[i] is PdfPageBreak) {
      if (current.isNotEmpty) pages.add(current);
      current = <int>[];
      used = 0;
      continue;
    }
    if (current.isNotEmpty && used + h > _contentHeight) {
      pages.add(current);
      current = <int>[];
      used = 0;
    }
    current.add(i);
    used += h;
  }
  if (current.isNotEmpty) pages.add(current);

  // 3. Paint each page and add it to the document.
  final doc = pw.Document(title: title, creator: 'Zakerly');
  for (var p = 0; p < pages.length; p++) {
    final page = Container(
      color: Colors.white,
      width: _pageSize.width,
      height: _pageSize.height,
      child: Stack(
        children: [
          Padding(
            padding: _margin,
            child: SizedBox(
              height: _contentHeight,
              child: ClipRect(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final i in pages[p]) blocks[i]],
                ),
              ),
            ),
          ),
          Positioned(
            left: _margin.left,
            right: _margin.right,
            bottom: 0,
            height: _footerHeight,
            child: footer(p + 1, pages.length),
          ),
        ],
      ),
    );
    final png = await _offscreen<Uint8List>(frame(page, _pageSize), _pageSize, (
      boundary,
    ) async {
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data!.buffer.asUint8List();
    });
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.fill),
      ),
    );
  }
  return doc.save();
}

/// Builds [widget] in a detached render tree of [size] and hands its root
/// boundary to [use] once laid out and painted.
Future<T> _offscreen<T>(
  Widget widget,
  Size size,
  Future<T> Function(RenderRepaintBoundary boundary) use,
) async {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final boundary = RenderRepaintBoundary();
  final renderView = RenderView(
    view: view,
    child: RenderPositionedBox(alignment: Alignment.topLeft, child: boundary),
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(size),
      physicalConstraints: BoxConstraints.tight(size),
    ),
  );
  final pipelineOwner = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();

  final focusManager = FocusManager();
  final buildOwner = BuildOwner(focusManager: focusManager);
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: widget,
  ).attachToRenderTree(buildOwner);
  try {
    buildOwner.buildScope(root);
    buildOwner.finalizeTree();
    pipelineOwner.flushLayout();
    pipelineOwner.flushCompositingBits();
    pipelineOwner.flushPaint();
    return await use(boundary);
  } finally {
    focusManager.dispose();
  }
}

/// Reports its child's laid-out size.
class _SizeProbe extends SingleChildRenderObjectWidget {
  const _SizeProbe({required this.onSize, required Widget super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeProbe(onSize);

  @override
  void updateRenderObject(BuildContext context, _RenderSizeProbe renderObject) {
    renderObject.onSize = onSize;
  }
}

class _RenderSizeProbe extends RenderProxyBox {
  _RenderSizeProbe(this.onSize);

  ValueChanged<Size> onSize;

  @override
  void performLayout() {
    super.performLayout();
    onSize(size);
  }
}

class _PdfFrame extends StatelessWidget {
  const _PdfFrame({
    required this.direction,
    required this.size,
    required this.child,
  });

  final TextDirection direction;
  final Size size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(
      fontFamily: pdfFontFamily,
      fontSize: 11.5,
      height: 1.6,
      color: Color(0xFF1F2A37),
    );
    return MediaQuery(
      data: MediaQueryData(size: size, textScaler: TextScaler.noScaling),
      child: Directionality(
        textDirection: direction,
        child: Theme(
          data: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            fontFamily: pdfFontFamily,
            textTheme: Typography.blackMountainView.apply(
              fontFamily: pdfFontFamily,
              bodyColor: textStyle.color,
              displayColor: textStyle.color,
            ),
          ),
          child: DefaultTextStyle(
            style: textStyle,
            child: Material(color: Colors.transparent, child: child),
          ),
        ),
      ),
    );
  }
}
