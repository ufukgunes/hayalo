import 'dart:math' as math;

import 'package:lesson_core/lesson_core.dart';

/// Colours of the site's pictures: the lesson player's (lesson_painter.dart).
const String kInk = '#233142';
const String kPast = '#b8b8b8';
const String kActive = '#1f6feb';
const String kGuide = '#d6dee8';
const String kFaint = '#d9dee5';

/// One stroke to draw, in canvas units (0–1000).
class DrawnStroke {
  const DrawnStroke(this.points, this.width, this.color, {this.dashed = false});

  final List<LessonPoint> points;
  final double width;
  final String color;
  final bool dashed;
}

/// What the child sees after step [index] of [lesson]: earlier lines grey,
/// the step's own blue, helper lines pale until they are erased.
List<DrawnStroke> stepPicture(Lesson lesson, int index) {
  final steps = lesson.steps;
  // Where each step's guides disappear: the next eraseGuides step.
  int? erasedAt(int i) {
    for (var j = i + 1; j < steps.length; j++) {
      if (steps[j].mode == StepMode.eraseGuides) return j;
    }
    return null;
  }

  final before = <DrawnStroke>[];
  final now = <DrawnStroke>[]; // drawn last: on top
  for (var i = 0; i <= index; i++) {
    final current = i == index;
    final gone = erasedAt(i);
    for (final s in steps[i].strokes) {
      if (s.isGuide && gone != null && gone <= index) continue;
      (current ? now : before).add(
        DrawnStroke(
          s.points,
          s.width,
          current ? kActive : (s.isGuide ? kGuide : kPast),
          dashed: s.isGuide,
        ),
      );
    }
  }
  return [...before, ...now];
}

/// The finished drawing, without helper lines.
List<DrawnStroke> finalPicture(Lesson lesson, {String color = kInk}) => [
  for (final step in lesson.steps)
    for (final s in step.strokes)
      if (!s.isGuide) DrawnStroke(s.points, s.width, color),
];

/// The area every picture of [lesson] is cut to (all its lines, helpers
/// included, with a margin), so the steps line up with each other.
({double x, double y, double w, double h}) lessonFrame(Lesson lesson) {
  var minX = double.infinity, minY = double.infinity;
  var maxX = -double.infinity, maxY = -double.infinity;
  var wide = 0.0;
  for (final step in lesson.steps) {
    for (final s in step.strokes) {
      wide = math.max(wide, s.width);
      for (final p in s.points) {
        minX = math.min(minX, p.x);
        minY = math.min(minY, p.y);
        maxX = math.max(maxX, p.x);
        maxY = math.max(maxY, p.y);
      }
    }
  }
  if (minX > maxX) return (x: 0, y: 0, w: 1000, h: 1000);
  final margin = wide / 2 + 24;
  // A little wider than tall at most: steps sit in a grid.
  var w = maxX - minX + 2 * margin;
  var h = maxY - minY + 2 * margin;
  final cx = (minX + maxX) / 2, cy = (minY + maxY) / 2;
  if (h < w * 0.6) h = w * 0.6;
  if (w < h * 0.6) w = h * 0.6;
  return (x: cx - w / 2, y: cy - h / 2, w: w, h: h);
}

/// The smooth curve the app draws through [points] (quadratic segments
/// between midpoints, as `buildStrokePath`), as SVG path data.
String svgPathData(List<LessonPoint> points) {
  String n(double v) => v.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
  if (points.isEmpty) return '';
  final b = StringBuffer('M${n(points.first.x)} ${n(points.first.y)}');
  if (points.length == 1) {
    b.write('l0 0');
  } else if (points.length == 2) {
    b.write('L${n(points[1].x)} ${n(points[1].y)}');
  } else {
    for (var i = 1; i < points.length - 1; i++) {
      final c = points[i], m = points[i + 1];
      b.write(
        'Q${n(c.x)} ${n(c.y)} ${n((c.x + m.x) / 2)} ${n((c.y + m.y) / 2)}',
      );
    }
    b.write('L${n(points.last.x)} ${n(points.last.y)}');
  }
  return b.toString();
}

/// An inline SVG of [strokes] cut to [frame]. [label] is read out by screen
/// readers.
String svg(
  List<DrawnStroke> strokes,
  ({double x, double y, double w, double h}) frame, {
  required String label,
}) {
  String n(double v) => v.toStringAsFixed(0);
  final b = StringBuffer(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="${n(frame.x)} '
    '${n(frame.y)} ${n(frame.w)} ${n(frame.h)}" role="img" '
    'aria-label="${escapeHtml(label)}"><g fill="none" '
    'stroke-linecap="round" stroke-linejoin="round">',
  );
  for (final s in strokes) {
    final dash = s.dashed
        ? ' stroke-dasharray="${n(s.width * 2.2)} ${n(s.width * 2)}"'
        : '';
    b.write(
      '<path d="${svgPathData(s.points)}" stroke="${s.color}" '
      'stroke-width="${n(s.width)}"$dash/>',
    );
  }
  b.write('</g></svg>');
  return b.toString();
}

String escapeHtml(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
