import 'dart:math' as math;
import 'dart:typed_data';

import '../model/anim_spec.dart';
import '../model/geometry.dart';
import 'affine2.dart';
import 'drawing_mesh.dart';

/// A lesson region (e.g. the tail) bound to the vertices of one drawing.
class RegionBinding {
  RegionBinding._(this.region, this.pivotX, this.pivotY, this.weights);

  /// Maps [region] from lesson canvas space onto [mesh] using [toTemplate]
  /// (texture pixels → 0–1000 lesson canvas). Returns `null` when no vertex
  /// falls inside the region, e.g. for a badly aligned drawing.
  static RegionBinding? bind(
    AnimRegion region,
    DrawingMesh mesh,
    Affine2 toTemplate,
  ) {
    final bounds = BBox.around(region.polygon)!;
    final pivot =
        region.pivot ??
        LessonPoint(
          (bounds.left + bounds.right) / 2,
          (bounds.top + bounds.bottom) / 2,
        );
    // Farthest polygon corner from the pivot: full motion happens there.
    var reach = 1.0;
    for (final p in region.polygon) {
      reach = math.max(
        reach,
        math.sqrt(math.pow(p.x - pivot.x, 2) + math.pow(p.y - pivot.y, 2)),
      );
    }

    final weights = Float32List(mesh.vertexCount);
    var any = false;
    for (var i = 0; i < mesh.vertexCount; i++) {
      final (tx, ty) = toTemplate.apply(mesh.rest[i * 2], mesh.rest[i * 2 + 1]);
      if (!_inside(region.polygon, tx, ty)) continue;
      final d =
          math.sqrt(math.pow(tx - pivot.x, 2) + math.pow(ty - pivot.y, 2)) /
          reach;
      // Smoothstep: nothing moves at the pivot, so the region stays attached.
      final t = d.clamp(0.0, 1.0);
      weights[i] = t * t * (3 - 2 * t);
      any = true;
    }
    if (!any) return null;
    final (px, py) = toTemplate.inverse().apply(pivot.x, pivot.y);
    return RegionBinding._(region, px, py, weights);
  }

  final AnimRegion region;

  /// Pivot in texture pixels.
  final double pivotX;
  final double pivotY;

  /// Per-vertex influence, 0 (rigid body) – 1 (full region motion).
  final Float32List weights;

  static bool _inside(List<LessonPoint> poly, double x, double y) {
    var inside = false;
    for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
      final a = poly[i];
      final b = poly[j];
      if ((a.y > y) != (b.y > y) &&
          x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x) {
        inside = !inside;
      }
    }
    return inside;
  }
}

/// Where each vertex sits along the drawing's head→tail axis.
class BodyAxis {
  BodyAxis._(this.u, this.normalX, this.normalY, this.thickness);

  /// Texture-aligned axis for drawings whose orientation is unknown: head
  /// left, tail right, wave moving the body up and down.
  factory BodyAxis.horizontal(DrawingMesh mesh) {
    final u = Float32List(mesh.vertexCount);
    for (var i = 0; i < u.length; i++) {
      u[i] = mesh.rest[i * 2] / mesh.width;
    }
    return BodyAxis._(u, 0, 1, mesh.height);
  }

  /// Axis taken from the lesson: [toTemplate] maps texture pixels to the
  /// 0–1000 canvas, where the body runs left→right across [templateBox]. A
  /// drawing rotated on the paper then still waves along its own body.
  factory BodyAxis.fromTemplate(
    DrawingMesh mesh,
    Affine2 toTemplate,
    BBox templateBox,
  ) {
    final u = Float32List(mesh.vertexCount);
    for (var i = 0; i < u.length; i++) {
      final (tx, _) = toTemplate.apply(mesh.rest[i * 2], mesh.rest[i * 2 + 1]);
      u[i] = ((tx - templateBox.left) / templateBox.width).clamp(0.0, 1.0);
    }
    // Template "down" (0, 1) expressed in texture space.
    final inv = toTemplate.inverse();
    final len = math.sqrt(inv.b * inv.b + inv.e * inv.e);
    if (len < 1e-9) return BodyAxis.horizontal(mesh);
    return BodyAxis._(u, inv.b / len, inv.e / len, templateBox.height * len);
  }

  /// 0 at the head, 1 at the tail, per vertex.
  final Float32List u;

  /// Unit direction (texture space) the wave displaces vertices along.
  final double normalX;
  final double normalY;

  /// Body thickness in texture pixels; amplitude is a fraction of it.
  final double thickness;
}

/// `swim` preset: a sine wave travelling along the body, stronger toward the
/// tail, plus optional flapping regions. No rig needed.
class SwimDeformer {
  SwimDeformer(
    this.mesh, {
    this.params = const AnimParams(),
    this.regions = const [],
    this.tailHeavy = true,
    BodyAxis? axis,
  }) : axis = axis ?? BodyAxis.horizontal(mesh);

  final DrawingMesh mesh;
  final AnimParams params;

  /// Flapping regions; empty for the whole-body tier.
  final List<RegionBinding> regions;

  /// Wave grows from the head to the tail. Disable when the drawing's
  /// orientation is unknown, so both ends move equally.
  final bool tailHeavy;

  final BodyAxis axis;

  // Frequencies are multiples of 0.5 Hz so the motion loops every 2 s.

  /// Wave cycles visible along the body at once.
  static const double _waves = 0.9;

  /// Tail swing at the default amplitude, radians.
  static const double _flapAngle = 0.38;

  /// Writes deformed positions for time [seconds] into [out] (same layout as
  /// [DrawingMesh.rest]).
  void apply(double seconds, Float32List out) {
    final rest = mesh.rest;
    final amp = params.amplitude * axis.thickness;
    final time = seconds * params.speed;
    final bob = amp * 0.2 * math.sin(2 * math.pi * 0.5 * time);
    final flapScale = params.amplitude / 0.08;

    for (var i = 0; i < mesh.vertexCount; i++) {
      var x = rest[i * 2];
      var y = rest[i * 2 + 1];

      for (final r in regions) {
        final w = r.weights[i];
        if (w == 0) continue;
        final motion = switch (r.region.motion) {
          RegionMotion.flap => math.sin(2 * math.pi * 1.5 * time),
          RegionMotion.swing => math.sin(2 * math.pi * time),
          RegionMotion.bob => 0.0,
        };
        final angle = _flapAngle * flapScale * motion * w;
        final dx = x - r.pivotX;
        final dy = y - r.pivotY;
        final c = math.cos(angle);
        final s = math.sin(angle);
        x = r.pivotX + dx * c - dy * s;
        y = r.pivotY + dx * s + dy * c;
        if (r.region.motion == RegionMotion.bob) {
          y += amp * 0.5 * w * math.sin(2 * math.pi * time);
        }
      }

      final u = axis.u[i];
      final envelope = tailHeavy ? 0.12 + 0.88 * u * u : 0.55;
      final wave = math.sin(2 * math.pi * (_waves * u - time));
      final offset = amp * envelope * wave;
      out[i * 2] = x + axis.normalX * offset;
      out[i * 2 + 1] = y + axis.normalY * offset + bob;
    }
  }
}
