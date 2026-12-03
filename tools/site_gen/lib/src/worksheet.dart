import 'dart:math' as math;
import 'dart:typed_data';

import 'package:lesson_core/lesson_core.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'copy.dart';
import 'drawing.dart';

/// Fonts embedded in the worksheets (`fonts/`): Roboto (Apache 2.0) for the
/// Latin languages; for the others a Noto Sans cut down to the site's
/// characters (OFL, `fonts/make_fonts.py`), with Roboto behind it.
class WorksheetFonts {
  WorksheetFonts(
    ByteData regular,
    ByteData bold, {
    Map<String, (ByteData, ByteData)> scripts = const {},
  }) : regular = pw.Font.ttf(regular),
       bold = pw.Font.ttf(bold),
       _latin = _characters(regular),
       _scripts = {
         for (final MapEntry(key: lang, value: (r, b)) in scripts.entries)
           lang: (pw.Font.ttf(r), pw.Font.ttf(b), _characters(r)),
       };

  final pw.Font regular;
  final pw.Font bold;
  final Set<int> _latin;
  final Map<String, (pw.Font, pw.Font, Set<int>)> _scripts;

  static Set<int> _characters(ByteData font) =>
      TtfParser(font).charToGlyphIndexMap.keys.toSet();

  pw.ThemeData theme(String lang) {
    final script = _scripts[lang];
    if (script == null) return pw.ThemeData.withFont(base: regular, bold: bold);
    return pw.ThemeData.withFont(
      base: script.$1,
      bold: script.$2,
      fontFallback: [regular],
    );
  }

  /// The characters of [texts] that no font of [lang] can print.
  List<String> missing(String lang, Iterable<String> texts) {
    final script = _scripts[lang]?.$3 ?? const <int>{};
    final out = <int>{};
    for (final text in texts) {
      for (final rune in text.runes) {
        if (rune > 0x20 && !script.contains(rune) && !_latin.contains(rune)) {
          out.add(rune);
        }
      }
    }
    return [for (final rune in out) String.fromCharCode(rune)];
  }
}

/// Every text a worksheet for [lesson] prints.
Iterable<String> worksheetTexts(Lesson lesson, SiteCopy copy) sync* {
  final title = lesson.title.resolve(copy.lang);
  yield copy.howTo(title);
  yield title;
  for (final (i, step) in lesson.steps.indexed) {
    yield '${i + 1}. ${_stepText(step, copy)}';
  }
  yield copy.traceIt;
  yield copy.drawIt;
  yield 'Hayalo · ${copy.tagline}';
}

String _stepText(LessonStep step, SiteCopy copy) {
  final text = step.instruction.resolve(copy.lang);
  return text.isNotEmpty ? text : _hint(step, copy);
}

const int _stepsPerPage = 12;
const PdfColor _ink = PdfColor.fromInt(0xFF233142);
const PdfColor _sea = PdfColor.fromInt(0xFF219EBC);
const PdfColor _line = PdfColor.fromInt(0xFFCFD6DE);

/// A printable A4 worksheet for [lesson] in [copy]'s language: the steps,
/// then a page with the drawing faint enough to trace over and an empty
/// frame to draw it alone.
Future<Uint8List> worksheetPdf(
  Lesson lesson,
  SiteCopy copy,
  WorksheetFonts fonts,
) async {
  final title = lesson.title.resolve(copy.lang);
  final frame = lessonFrame(lesson);
  final doc = pw.Document(
    title: copy.howTo(title),
    author: 'Güneş Labs',
    creator: 'Hayalo',
    producer: 'Hayalo site_gen',
    theme: fonts.theme(copy.lang),
  );
  final dir = copy.rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr;
  // pw.Row lays out left to right whatever the language.
  List<pw.Widget> inOrder(List<pw.Widget> row) =>
      copy.rtl ? row.reversed.toList() : row;

  pw.Widget header(String text) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.end,
    children: inOrder([
      pw.Expanded(
        child: pw.Text(
          text,
          textDirection: dir,
          style: pw.TextStyle(
            fontSize: 22,
            fontWeight: pw.FontWeight.bold,
            color: _ink,
          ),
        ),
      ),
      pw.Text(
        'Hayalo',
        style: pw.TextStyle(
          font: fonts.bold, // the same in every language
          fontSize: 14,
          fontWeight: pw.FontWeight.bold,
          color: _sea,
        ),
      ),
    ]),
  );

  pw.Widget footer() => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 8),
    child: pw.Text(
      'Hayalo · ${copy.tagline}',
      textDirection: dir,
      style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
    ),
  );

  pw.Widget stepCell(int i) {
    return pw.Container(
      margin: const pw.EdgeInsets.all(5),
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _line, width: 0.8),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _picture(stepPicture(lesson, i), frame, height: 108),
          pw.SizedBox(height: 4),
          pw.Text(
            '${i + 1}. ${_stepText(lesson.steps[i], copy)}',
            textDirection: dir,
            style: const pw.TextStyle(fontSize: 9.5, color: _ink),
          ),
        ],
      ),
    );
  }

  for (var start = 0; start < lesson.steps.length; start += _stepsPerPage) {
    final end = math.min(start + _stepsPerPage, lesson.steps.length);
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            header(copy.howTo(title)),
            pw.SizedBox(height: 12),
            for (var row = start; row < end; row += 3)
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: inOrder([
                  for (var i = row; i < row + 3; i++)
                    pw.Expanded(child: i < end ? stepCell(i) : pw.SizedBox()),
                ]),
              ),
            pw.Spacer(),
            footer(),
          ],
        ),
      ),
    );
  }

  // Trace it, then draw it alone.
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) {
        pw.Widget box(String label, pw.Widget child) => pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                label,
                textDirection: dir,
                style: pw.TextStyle(
                  fontSize: 15,
                  fontWeight: pw.FontWeight.bold,
                  color: _sea,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: _line, width: 1.2),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(12),
                    ),
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        );
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            header(title),
            pw.SizedBox(height: 12),
            box(
              copy.traceIt,
              pw.LayoutBuilder(
                builder: (context, constraints) => _picture(
                  finalPicture(lesson, color: kFaint),
                  frame,
                  height: constraints!.maxHeight,
                  widthScale: 1.4,
                ),
              ),
            ),
            pw.SizedBox(height: 14),
            box(copy.drawIt, pw.SizedBox.expand()),
            footer(),
          ],
        );
      },
    ),
  );
  return doc.save();
}

String _hint(LessonStep step, SiteCopy copy) => switch (step.mode) {
  StepMode.eraseGuides => copy.eraseHint,
  StepMode.freeform => copy.freeHint,
  StepMode.draw => '',
};

PdfColor _color(String hex) =>
    PdfColor.fromInt(0xFF000000 | int.parse(hex.substring(1), radix: 16));

/// [strokes] fitted into a box [height] points tall, as wide as it gets.
pw.Widget _picture(
  List<DrawnStroke> strokes,
  ({double x, double y, double w, double h}) frame, {
  required double height,
  double widthScale = 1,
}) => pw.LayoutBuilder(
  builder: (context, constraints) {
    final width = constraints!.maxWidth;
    return pw.CustomPaint(
      size: PdfPoint(width, height),
      painter: (canvas, size) {
        final s = math.min(size.x / frame.w, size.y / frame.h);
        final ox = (size.x - frame.w * s) / 2;
        final oy = (size.y - frame.h * s) / 2;
        double px(double x) => (x - frame.x) * s + ox;
        double py(double y) => size.y - ((y - frame.y) * s + oy);
        canvas
          ..setLineCap(PdfLineCap.round)
          ..setLineJoin(PdfLineJoin.round);
        for (final stroke in strokes) {
          final points = stroke.points;
          if (points.isEmpty) continue;
          canvas
            ..setStrokeColor(_color(stroke.color))
            ..setLineWidth(math.max(0.6, stroke.width * s * widthScale))
            ..setLineDashPattern(
              stroke.dashed
                  ? [stroke.width * s * 2.2, stroke.width * s * 2]
                  : const [],
            )
            ..moveTo(px(points.first.x), py(points.first.y));
          if (points.length == 1) {
            canvas.lineTo(px(points.first.x), py(points.first.y));
          } else if (points.length == 2) {
            canvas.lineTo(px(points[1].x), py(points[1].y));
          } else {
            // Quadratic segments between midpoints, as cubic Béziers.
            var x0 = points.first.x, y0 = points.first.y;
            for (var i = 1; i < points.length - 1; i++) {
              final c = points[i], n = points[i + 1];
              final x = (c.x + n.x) / 2, y = (c.y + n.y) / 2;
              canvas.curveTo(
                px(x0 + 2 / 3 * (c.x - x0)),
                py(y0 + 2 / 3 * (c.y - y0)),
                px(x + 2 / 3 * (c.x - x)),
                py(y + 2 / 3 * (c.y - y)),
                px(x),
                py(y),
              );
              x0 = x;
              y0 = y;
            }
            canvas.lineTo(px(points.last.x), py(points.last.y));
          }
          canvas.strokePath();
        }
      },
    );
  },
);
