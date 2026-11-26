import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_core.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;
import 'package:paper_pipeline/paper_pipeline.dart';

/// Runs the pipeline over every photo in `test_assets/photos` and checks the
/// SPEC §5 acceptance criteria against the manifest's ground truth.
///
/// Debug images and `report.json` are written to `build/photo_set/`.
void main() {
  const photosDir = '../../test_assets/photos';
  final outDir = Directory('build/photo_set')..createSync(recursive: true);
  final manifest =
      jsonDecode(File('$photosDir/manifest.json').readAsStringSync())
          as Map<String, Object?>;
  final photos = (manifest['photos']! as List<Object?>)
      .cast<Map<String, Object?>>();
  final lesson = decodeLesson(
    File('../../content/lessons/sea/fish_01/lesson.json').readAsStringSync(),
  ).value!;

  test('pipeline over the photo set', () {
    final template = TemplateMask.fromLesson(lesson);
    cv.imwrite('${outDir.path}/_template.png', template.mask);

    final rows = <Map<String, Object?>>[];
    for (final photo in photos) {
      final file = photo['file']! as String;
      final name = file.replaceAll('.jpg', '');
      final image = cv.imread('$photosDir/$file');
      expect(image.isEmpty, isFalse, reason: file);

      final total = Stopwatch()..start();
      final r = runPipeline(image, template: template);
      total.stop();

      cv.imwrite('${outDir.path}/${name}_rect.jpg', r.rectified);
      cv.imwrite('${outDir.path}/${name}_mask.png', r.mask);
      cv.imwrite('${outDir.path}/${name}_tex.png', r.texture);

      final gtCorners = _points(photo['paperCorners']);
      final diag = math.sqrt(image.cols * image.cols + image.rows * image.rows);
      final cornerErr =
          gtCorners
              .map(
                (g) => r.paperCorners
                    .map((c) => _dist(g, (c.x, c.y)))
                    .reduce(math.min),
              )
              .reduce((a, b) => a + b) /
          4 /
          diag;

      // Where the main drawing should be on the rectified paper.
      final gtBox = _bbox([
        for (final p in _points(photo['drawingQuad']))
          _project(r.homography, p),
      ]);
      final t = r.textureRect;
      final subjectIou = _rectIou(gtBox, (
        t.x.toDouble(),
        t.y.toDouble(),
        (t.x + t.width).toDouble(),
        (t.y + t.height).toDouble(),
      ));

      rows.add({
        'file': name,
        'paper': r.paperMethod,
        'cornerErrPct': _round(cornerErr * 100, 2),
        'subjectIou': _round(subjectIou, 2),
        'inkRatioPct': _round(r.inkRatio * 100, 2),
        'fill': r.fillMethod,
        'ruling': r.rulingRemoved,
        'align': r.alignment?.method,
        'iou': r.alignment == null ? null : _round(r.alignment!.iou, 2),
        'candidates': r.alignment?.candidates.map(
          (k, v) => MapEntry(k, _round(v, 2)),
        ),
        'tier': r.tier.name,
        'offTemplate': photo['offTemplate'],
        'ms': total.elapsedMilliseconds,
        'timings': r.timingsMs,
      });
    }

    File(
      '${outDir.path}/report.json',
    ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(rows));

    // ignore: avoid_print
    print(_table(rows));

    final n = rows.length;
    int count(bool Function(Map<String, Object?>) f) => rows.where(f).length;
    final regions = count((r) => r['tier'] == 'regions');
    final animated = count((r) => r['tier'] != 'sticker');
    final subjectOk = count((r) => (r['subjectIou']! as double) >= 0.6);
    // ignore: avoid_print
    print(
      'regions $regions/$n, animated $animated/$n, '
      'subject isolated $subjectOk/$n',
    );

    expect(n, greaterThanOrEqualTo(20));
    // SPEC §5: >= 70 % region presets, >= 90 % at least whole-body.
    expect(regions / n, greaterThanOrEqualTo(0.7));
    expect(animated / n, greaterThanOrEqualTo(0.9));
  });
}

List<(double, double)> _points(Object? json) => [
  for (final p in (json! as List<Object?>).cast<List<Object?>>())
    ((p[0]! as num).toDouble(), (p[1]! as num).toDouble()),
];

double _dist((double, double) a, (double, double) b) =>
    math.sqrt(math.pow(a.$1 - b.$1, 2) + math.pow(a.$2 - b.$2, 2));

(double, double) _project(cv.Mat h, (double, double) p) {
  double m(int r, int c) => h.at<double>(r, c);
  final w = m(2, 0) * p.$1 + m(2, 1) * p.$2 + m(2, 2);
  return (
    (m(0, 0) * p.$1 + m(0, 1) * p.$2 + m(0, 2)) / w,
    (m(1, 0) * p.$1 + m(1, 1) * p.$2 + m(1, 2)) / w,
  );
}

(double, double, double, double) _bbox(List<(double, double)> pts) => (
  pts.map((p) => p.$1).reduce(math.min),
  pts.map((p) => p.$2).reduce(math.min),
  pts.map((p) => p.$1).reduce(math.max),
  pts.map((p) => p.$2).reduce(math.max),
);

double _rectIou(
  (double, double, double, double) a,
  (double, double, double, double) b,
) {
  final w = math.min(a.$3, b.$3) - math.max(a.$1, b.$1);
  final h = math.min(a.$4, b.$4) - math.max(a.$2, b.$2);
  if (w <= 0 || h <= 0) return 0;
  final inter = w * h;
  final union =
      (a.$3 - a.$1) * (a.$4 - a.$2) + (b.$3 - b.$1) * (b.$4 - b.$2) - inter;
  return inter / union;
}

double _round(double v, int digits) {
  final k = math.pow(10, digits);
  return (v * k).round() / k;
}

String _table(List<Map<String, Object?>> rows) {
  const cols = [
    'file',
    'paper',
    'cornerErrPct',
    'subjectIou',
    'inkRatioPct',
    'fill',
    'align',
    'iou',
    'tier',
    'ms',
  ];
  final widths = {
    for (final c in cols)
      c: [c.length, ...rows.map((r) => '${r[c]}'.length)].reduce(math.max),
  };
  String line(String Function(String) cell) =>
      cols.map((c) => cell(c).padRight(widths[c]!)).join('  ');
  return [
    line((c) => c),
    ...rows.map((r) => line((c) => '${r[c]}')),
  ].join('\n');
}
