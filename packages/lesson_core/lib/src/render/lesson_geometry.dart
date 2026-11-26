import 'dart:ui';

import '../model/geometry.dart';
import '../model/lesson.dart';

/// Pre-built paths for one stroke, in lesson canvas units.
class StrokeGeometry {
  StrokeGeometry._(this.stroke, this.path, this._metrics, this.length);

  factory StrokeGeometry(Stroke stroke) {
    final path = buildStrokePath(stroke.points);
    final metrics = path.computeMetrics().toList(growable: false);
    final length = metrics.fold<double>(0, (sum, m) => sum + m.length);
    return StrokeGeometry._(stroke, path, metrics, length);
  }

  final Stroke stroke;
  final Path path;
  final List<PathMetric> _metrics;

  /// Arc length of the path. Zero for a single-point stroke (a dot).
  final double length;

  bool get isDot => length == 0;

  /// Length used for timing; dots still take a moment to "draw".
  double get timedLength => isDot ? stroke.width : length;

  /// The first [distance] units of the path.
  Path partial(double distance) {
    if (distance >= length) return path;
    final out = Path();
    var remaining = distance;
    for (final m in _metrics) {
      if (remaining <= 0) break;
      out.addPath(
        m.extractPath(0, remaining < m.length ? remaining : m.length),
        Offset.zero,
      );
      remaining -= m.length;
    }
    return out;
  }
}

class StepGeometry {
  StepGeometry(this.step, {this.guidesErasedAt})
    : strokes = [for (final s in step.strokes) StrokeGeometry(s)] {
    length = strokes.fold<double>(0, (sum, s) => sum + s.timedLength);
  }

  final LessonStep step;
  final List<StrokeGeometry> strokes;
  late final double length;

  /// Index of the `eraseGuides` step that removes this step's guide strokes,
  /// or `null` if none follows.
  final int? guidesErasedAt;
}

/// Geometry for a whole lesson. Build once per lesson and reuse across frames.
class LessonGeometry {
  LessonGeometry(this.lesson) : steps = _build(lesson.steps);

  final Lesson lesson;
  final List<StepGeometry> steps;

  static List<StepGeometry> _build(List<LessonStep> steps) {
    final out = List<StepGeometry?>.filled(steps.length, null);
    int? nextErase;
    for (var i = steps.length - 1; i >= 0; i--) {
      out[i] = StepGeometry(steps[i], guidesErasedAt: nextErase);
      if (steps[i].mode == StepMode.eraseGuides) nextErase = i;
    }
    return [for (final g in out) g!];
  }
}

/// Smooth path through [points] using quadratic segments between midpoints.
/// Endpoints are kept exactly, so closed shapes stay closed.
Path buildStrokePath(List<LessonPoint> points) {
  final path = Path();
  if (points.isEmpty) return path;
  final first = points.first;
  path.moveTo(first.x, first.y);
  if (points.length == 1) return path;
  if (points.length == 2) {
    path.lineTo(points[1].x, points[1].y);
    return path;
  }
  for (var i = 1; i < points.length - 1; i++) {
    final c = points[i];
    final n = points[i + 1];
    path.quadraticBezierTo(c.x, c.y, (c.x + n.x) / 2, (c.y + n.y) / 2);
  }
  final last = points.last;
  path.lineTo(last.x, last.y);
  return path;
}
