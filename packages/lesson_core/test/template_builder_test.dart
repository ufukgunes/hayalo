import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_core.dart';

LessonStep stepOf(List<Stroke> strokes) => LessonStep(
  id: 's',
  instruction: const LocalizedText({'en': 'x'}),
  durationMs: 1,
  strokes: strokes,
);

List<LessonPoint> circle(
  double cx,
  double cy,
  double r, {
  double from = 0,
  double to = 360,
  int n = 40,
}) => [
  for (var i = 0; i <= n; i++)
    LessonPoint(
      cx + r * math.cos((from + (to - from) * i / n) * math.pi / 180),
      cy + r * math.sin((from + (to - from) * i / n) * math.pi / 180),
    ),
];

double area(List<LessonPoint> poly) {
  var a = 0.0;
  for (var i = 0; i < poly.length; i++) {
    final p = poly[i];
    final q = poly[(i + 1) % poly.length];
    a += p.x * q.y - q.x * p.y;
  }
  return a.abs() / 2;
}

bool inside(List<LessonPoint> poly, double x, double y) {
  var c = false;
  for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    final a = poly[i];
    final b = poly[j];
    if ((a.y > y) != (b.y > y) &&
        x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x) {
      c = !c;
    }
  }
  return c;
}

void main() {
  test('closed circle becomes one filled disc', () {
    final t = buildTemplate([
      stepOf([Stroke(points: circle(500, 500, 200), width: 8)]),
    ]);
    expect(t.silhouette, hasLength(1));
    // Disc of radius 200 plus half the stroke width.
    final expected = math.pi * 204 * 204;
    expect(area(t.silhouette.single), closeTo(expected, expected * 0.04));
    expect(inside(t.silhouette.single, 500, 500), isTrue);
    expect(t.bbox.left, closeTo(296, 2));
    expect(t.bbox.right, closeTo(704, 2));
  });

  test('small gap in the outline is bridged, large one is not', () {
    final small = buildTemplate([
      stepOf([Stroke(points: circle(500, 500, 200, to: 355), width: 8)]),
    ]);
    expect(inside(small.silhouette.first, 500, 500), isTrue);

    final large = buildTemplate([
      stepOf([Stroke(points: circle(500, 500, 200, to: 270), width: 8)]),
    ]);
    expect(inside(large.silhouette.first, 500, 500), isFalse);
  });

  test('guides are ignored; separate shapes give separate polygons', () {
    final t = buildTemplate([
      stepOf([
        const Stroke(
          points: [LessonPoint(0, 500), LessonPoint(1000, 500)],
          width: 4,
          kind: StrokeKind.guide,
        ),
        Stroke(points: circle(250, 250, 120), width: 8),
        Stroke(points: circle(750, 750, 60), width: 8),
      ]),
    ]);
    expect(t.silhouette, hasLength(2));
    // Largest first.
    expect(area(t.silhouette[0]), greaterThan(area(t.silhouette[1])));
    expect(t.bbox.left, greaterThan(100));
  });

  test('no line strokes gives the whole canvas and no silhouette', () {
    final t = buildTemplate(const []);
    expect(t.silhouette, isEmpty);
    expect(t.bbox, const BBox(0, 0, 1000, 1000));
  });

  test('fish lesson: one body silhouette that validates', () {
    final lesson = decodeLesson(
      File('../../content/lessons/sea/fish_01/lesson.json').readAsStringSync(),
    ).value!;
    final t = buildTemplate(lesson.steps);
    expect(t.silhouette, hasLength(1));
    final poly = t.silhouette.single;
    expect(inside(poly, 480, 500), isTrue, reason: 'body centre');
    expect(inside(poly, 830, 500), isTrue, reason: 'tail');
    expect(inside(poly, 480, 280), isTrue, reason: 'top fin');
    expect(inside(poly, 800, 330), isFalse, reason: 'above the tail');
    expect(poly.length, lessThan(160));

    final json = lesson.toJson()..['template'] = t.toJson();
    final again = decodeLesson(encodeContentJson(json));
    expect(again.issues, isEmpty);
  });

  test('simplify keeps corners and endpoints', () {
    final line = [
      for (var i = 0; i <= 100; i++)
        LessonPoint(i.toDouble(), i < 50 ? 0 : 0.4),
    ];
    expect(simplifyStroke(line), [line.first, line.last]);
    final corner = [
      const LessonPoint(0, 0),
      const LessonPoint(50, 0.2),
      const LessonPoint(100, 0),
      const LessonPoint(100, 100),
    ];
    expect(simplifyStroke(corner), [corner[0], corner[2], corner[3]]);
  });

  test('quantize clamps, rounds and drops duplicates', () {
    expect(
      quantizeStroke(const [
        LessonPoint(-4, 10.4),
        LessonPoint(0.2, 10.1),
        LessonPoint(1200, 999.6),
      ]),
      const [LessonPoint(0, 10), LessonPoint(1000, 1000)],
    );
  });

  test('content JSON keeps point pairs on one line', () {
    final s = encodeContentJson({
      'points': [
        [1, 2],
        [3.5, -4],
      ],
      'bbox': [1, 2, 3, 4],
    });
    expect(s, contains('[1, 2],\n'));
    expect(s, contains('[3.5, -4]'));
    expect(s.endsWith('}\n'), isTrue);
  });
}
