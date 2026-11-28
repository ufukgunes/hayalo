import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../model/geometry.dart';
import '../model/lesson.dart';
import 'lesson_geometry.dart';

/// What to show: steps before [step] are complete (drawn in the "past" color),
/// [step] is drawn up to [progress] in the "active" color, later steps hidden.
@immutable
class LessonFrame {
  const LessonFrame({required this.step, this.progress = 1});

  /// Every step fully drawn in the active color.
  const LessonFrame.finished() : step = -1, progress = 1;

  final int step;

  /// 0–1 along the step's total stroke length.
  final double progress;

  bool get isFinished => step < 0;

  @override
  bool operator ==(Object other) =>
      other is LessonFrame && other.step == step && other.progress == progress;

  @override
  int get hashCode => Object.hash(step, progress);

  @override
  String toString() => 'LessonFrame(step: $step, progress: $progress)';
}

/// Progress (0–1) of a step after [elapsedMs] at playback [speed].
double stepProgress({
  required int elapsedMs,
  required int durationMs,
  double speed = 1,
}) {
  if (durationMs <= 0) return 1;
  return (elapsedMs * speed / durationMs).clamp(0.0, 1.0);
}

@immutable
class LessonPaintStyle {
  const LessonPaintStyle({
    this.pastColor = const Color(0xFFB8B8B8),
    this.activeColor = const Color(0xFF1F6FEB),
    this.guideColor = const Color(0xFFD6DEE8),
    this.widthScale = 1,
    this.mirrored = false,
    this.fitToLines = false,
  });

  final Color pastColor;
  final Color activeColor;

  /// Color of finished guide (helper) strokes.
  final Color guideColor;

  /// Multiplier on every stroke width (e.g. thicker lines for the AR overlay).
  final double widthScale;

  /// Flip horizontally (left-handed mode): the drawing direction mirrors so
  /// the drawing hand does not cover or smudge earlier lines.
  final bool mirrored;

  /// Show only the part of the canvas the lesson's lines use (with a margin),
  /// so a small drawing fills the space; otherwise the whole 1000×1000
  /// canvas, as on paper (trace mode).
  final bool fitToLines;

  @override
  bool operator ==(Object other) =>
      other is LessonPaintStyle &&
      other.pastColor == pastColor &&
      other.activeColor == activeColor &&
      other.guideColor == guideColor &&
      other.widthScale == widthScale &&
      other.mirrored == mirrored &&
      other.fitToLines == fitToLines;

  @override
  int get hashCode => Object.hash(
    pastColor,
    activeColor,
    guideColor,
    widthScale,
    mirrored,
    fitToLines,
  );
}

/// Opacity of guide strokes drawn while their own step is active.
const double _activeGuideOpacity = 0.55;

/// Paints a lesson at a given [frame], fitting the 1000×1000 canvas (or only
/// its lines, [LessonPaintStyle.fitToLines]) into the center of the
/// available size.
class LessonPainter extends CustomPainter {
  LessonPainter({
    required this.geometry,
    required this.frame,
    this.style = const LessonPaintStyle(),
  });

  final LessonGeometry geometry;
  final LessonFrame frame;
  final LessonPaintStyle style;

  /// The part of the canvas to show (see [LessonPaintStyle.fitToLines]).
  Rect _viewport() {
    const full = Rect.fromLTWH(0, 0, kCanvasSize, kCanvasSize);
    if (!style.fitToLines) return full;
    Rect? lines;
    for (final step in geometry.steps) {
      for (final g in step.strokes) {
        final b = g.path.getBounds().inflate(g.stroke.width / 2);
        lines = lines == null ? b : lines.expandToInclude(b);
      }
    }
    if (lines == null || lines.isEmpty) return full;
    final margin = math.max(lines.width, lines.height) * 0.08;
    return lines.inflate(margin).intersect(full);
  }

  @override
  void paint(Canvas canvas, Size size) {
    var view = _viewport();
    if (style.mirrored) {
      view = Rect.fromLTRB(
        kCanvasSize - view.right,
        view.top,
        kCanvasSize - view.left,
        view.bottom,
      );
    }
    final scale = math.min(size.width / view.width, size.height / view.height);
    if (scale <= 0 || !scale.isFinite || geometry.steps.isEmpty) return;
    canvas.save();
    canvas.translate(
      size.width / 2 - view.center.dx * scale,
      size.height / 2 - view.center.dy * scale,
    );
    canvas.scale(scale);
    if (style.mirrored) {
      canvas.translate(kCanvasSize, 0);
      canvas.scale(-1, 1);
    }

    final steps = geometry.steps;
    if (frame.isFinished) {
      // Final drawing: guides are never part of it.
      for (final s in steps) {
        _paintStep(canvas, s, s.length, style.activeColor, null);
      }
    } else {
      final current = frame.step.clamp(0, steps.length - 1);
      final progress = frame.progress.clamp(0.0, 1.0);
      for (var i = 0; i < current; i++) {
        final opacity = _guideOpacity(steps[i], current, progress);
        _paintStep(
          canvas,
          steps[i],
          steps[i].length,
          style.pastColor,
          opacity <= 0
              ? null
              : style.guideColor.withValues(
                  alpha: style.guideColor.a * opacity,
                ),
        );
      }
      final s = steps[current];
      _paintStep(
        canvas,
        s,
        s.length * progress,
        style.activeColor,
        style.activeColor.withValues(
          alpha: style.activeColor.a * _activeGuideOpacity,
        ),
      );
    }
    canvas.restore();
  }

  /// Guides fade out while their erasing step plays, then stay hidden.
  double _guideOpacity(StepGeometry step, int current, double progress) {
    final erase = step.guidesErasedAt;
    if (erase == null || current < erase) return 1;
    if (current == erase) return 1 - progress;
    return 0;
  }

  /// Draws the first [distance] units of [step]. Guide strokes use
  /// [guideColor] and are skipped (but still timed) when it is `null`.
  void _paintStep(
    Canvas canvas,
    StepGeometry step,
    double distance,
    Color lineColor,
    Color? guideColor,
  ) {
    var remaining = distance;
    for (final g in step.strokes) {
      if (remaining <= 0) return;
      final color = g.stroke.isGuide ? guideColor : lineColor;
      if (color != null) {
        final paint = _paintFor(g.stroke, color);
        if (g.isDot) {
          final p = g.stroke.points.first;
          canvas.drawCircle(
            Offset(p.x, p.y),
            paint.strokeWidth / 2,
            paint..style = PaintingStyle.fill,
          );
        } else {
          canvas.drawPath(g.partial(remaining), paint);
        }
      }
      remaining -= g.timedLength;
    }
  }

  Paint _paintFor(Stroke stroke, Color color) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true
      ..strokeWidth = stroke.width * style.widthScale;
    switch (stroke.tool) {
      case StrokeTool.pencil:
        paint.color = color;
      case StrokeTool.marker:
        paint.color = color.withValues(alpha: color.a * 0.85);
    }
    return paint;
  }

  @override
  bool shouldRepaint(LessonPainter oldDelegate) =>
      oldDelegate.geometry != geometry ||
      oldDelegate.frame != frame ||
      oldDelegate.style != style;
}
