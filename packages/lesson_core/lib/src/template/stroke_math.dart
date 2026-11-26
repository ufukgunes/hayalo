import 'dart:math' as math;

import '../model/geometry.dart';

/// Densified version of the midpoint-quadratic curve the renderer draws
/// through [points] (see `buildStrokePath`), for code that cannot use
/// `dart:ui` paths.
List<LessonPoint> smoothStroke(List<LessonPoint> points, {int perSegment = 6}) {
  if (points.length < 3) return List.of(points);
  final out = <LessonPoint>[points.first];
  var cur = points.first;
  for (var i = 1; i < points.length - 1; i++) {
    final c = points[i];
    final n = points[i + 1];
    final end = LessonPoint((c.x + n.x) / 2, (c.y + n.y) / 2);
    for (var s = 1; s <= perSegment; s++) {
      final t = s / perSegment;
      final a = (1 - t) * (1 - t);
      final b = 2 * (1 - t) * t;
      final d = t * t;
      out.add(
        LessonPoint(
          a * cur.x + b * c.x + d * end.x,
          a * cur.y + b * c.y + d * end.y,
        ),
      );
    }
    cur = end;
  }
  out.add(points.last);
  return out;
}

/// Ramer–Douglas–Peucker simplification: drops points that deviate less than
/// [tolerance] canvas units from the simplified line. Endpoints are kept.
List<LessonPoint> simplifyStroke(
  List<LessonPoint> points, {
  double tolerance = 1.5,
}) {
  if (points.length < 3) return List.of(points);
  final keep = List<bool>.filled(points.length, false);
  keep[0] = keep[points.length - 1] = true;
  final stack = <(int, int)>[(0, points.length - 1)];
  while (stack.isNotEmpty) {
    final (a, b) = stack.removeLast();
    var worst = 0.0;
    var index = -1;
    for (var i = a + 1; i < b; i++) {
      final d = _segmentDistance(points[i], points[a], points[b]);
      if (d > worst) {
        worst = d;
        index = i;
      }
    }
    if (index >= 0 && worst > tolerance) {
      keep[index] = true;
      stack
        ..add((a, index))
        ..add((index, b));
    }
  }
  return [
    for (var i = 0; i < points.length; i++)
      if (keep[i]) points[i],
  ];
}

double _segmentDistance(LessonPoint p, LessonPoint a, LessonPoint b) {
  final dx = b.x - a.x;
  final dy = b.y - a.y;
  final len2 = dx * dx + dy * dy;
  if (len2 == 0) {
    return math.sqrt(math.pow(p.x - a.x, 2) + math.pow(p.y - a.y, 2));
  }
  final t = (((p.x - a.x) * dx + (p.y - a.y) * dy) / len2).clamp(0.0, 1.0);
  final cx = a.x + t * dx;
  final cy = a.y + t * dy;
  return math.sqrt(math.pow(p.x - cx, 2) + math.pow(p.y - cy, 2));
}

/// Rounds coordinates to [decimals] places and clamps them into the canvas,
/// so exported lesson files stay small and always validate.
List<LessonPoint> quantizeStroke(List<LessonPoint> points, {int decimals = 0}) {
  final k = math.pow(10, decimals).toDouble();
  double q(double v) => ((v.clamp(0.0, kCanvasSize)) * k).roundToDouble() / k;
  final out = <LessonPoint>[];
  for (final p in points) {
    final r = LessonPoint(q(p.x), q(p.y));
    if (out.isEmpty || out.last != r) out.add(r);
  }
  return out;
}
