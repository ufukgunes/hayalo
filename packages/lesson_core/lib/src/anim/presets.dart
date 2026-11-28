import 'dart:math' as math;
import 'dart:typed_data';

import '../model/anim_spec.dart';
import '../model/geometry.dart';
import 'affine2.dart';
import 'deformer.dart';
import 'drawing_mesh.dart';
import 'swim.dart';

/// Builds the deformer for [preset] on one drawing.
///
/// [toTemplate] (texture pixels → 0–1000 lesson canvas) is only known for a
/// drawing that aligned with its lesson; with it the [regions] move on their
/// own and `swim` follows the drawn body. Without it the preset is applied to
/// the whole body (SPEC §5 step 9).
DrawingDeformer buildDeformer({
  required DrawingMesh mesh,
  required AnimPreset preset,
  AnimParams params = const AnimParams(),
  List<AnimRegion> regions = const [],
  Affine2? toTemplate,
  BBox? templateBox,
}) {
  final bindings = <RegionBinding>[];
  if (toTemplate != null && preset != AnimPreset.sticker) {
    for (final region in regions) {
      final b = RegionBinding.bind(region, mesh, toTemplate);
      if (b != null) bindings.add(b);
    }
  }
  switch (preset) {
    case AnimPreset.swim:
      return SwimDeformer(
        mesh,
        params: params,
        regions: bindings,
        tailHeavy: toTemplate != null,
        axis: toTemplate != null && templateBox != null
            ? BodyAxis.fromTemplate(mesh, toTemplate, templateBox)
            : null,
      );
    case AnimPreset.hop:
      return HopDeformer(mesh, params: params, regions: bindings);
    case AnimPreset.sticker:
      return StickerDeformer(mesh, params: params);
    case AnimPreset.walk:
      return WalkDeformer(mesh, params: params, regions: bindings);
    case AnimPreset.fly:
      return FlyDeformer(mesh, params: params, regions: bindings);
    case AnimPreset.wiggle:
      return WiggleDeformer(mesh, params: params, regions: bindings);
    case AnimPreset.spin:
      return SpinDeformer(mesh, params: params, regions: bindings);
  }
}

/// `hop` preset: squash on the ground, stretch in the air, once a second.
class HopDeformer implements DrawingDeformer {
  HopDeformer(
    this.mesh, {
    this.params = const AnimParams(),
    this.regions = const [],
  });

  final DrawingMesh mesh;
  final AnimParams params;
  final List<RegionBinding> regions;

  /// Share of each hop spent on the ground.
  static const double _contact = 0.3;

  @override
  void apply(double seconds, Float32List out) {
    final rest = mesh.rest;
    final time = seconds * params.speed;
    final k = params.amplitude / 0.08;
    final amp = params.amplitude * mesh.height;
    final ground = mesh.height;
    final cx = mesh.width / 2;

    final p = time - time.floorToDouble();
    double sx;
    double sy;
    var lift = 0.0;
    if (p < _contact) {
      final s = math.sin(math.pi * p / _contact);
      sy = 1 - 0.16 * k * s;
      sx = 1 + 0.11 * k * s;
    } else {
      final q = (p - _contact) / (1 - _contact);
      final s = math.sin(math.pi * q);
      lift = amp * 2.2 * 4 * q * (1 - q);
      sy = 1 + 0.07 * k * s;
      sx = 1 - 0.05 * k * s;
    }

    for (var i = 0; i < mesh.vertexCount; i++) {
      var x = rest[i * 2];
      var y = rest[i * 2 + 1];
      for (final r in regions) {
        (x, y) = r.move(i, x, y, time, k, amp);
      }
      out[i * 2] = cx + (x - cx) * sx;
      out[i * 2 + 1] = ground - (ground - y) * sy - lift;
    }
  }
}

/// `wiggle` preset: the drawing stands on its base and wobbles like jelly.
/// Works for any drawing, so it is the default for free drawings.
class WiggleDeformer implements DrawingDeformer {
  WiggleDeformer(
    this.mesh, {
    this.params = const AnimParams(),
    this.regions = const [],
  });

  final DrawingMesh mesh;
  final AnimParams params;
  final List<RegionBinding> regions;

  @override
  void apply(double seconds, Float32List out) {
    final rest = mesh.rest;
    final time = seconds * params.speed;
    final k = params.amplitude / 0.08;
    final amp = params.amplitude * mesh.height;
    final ground = mesh.height;
    final cx = mesh.width / 2;
    final sway = params.amplitude * mesh.width;

    final breathe = math.sin(2 * math.pi * 2 * time);
    final sy = 1 + 0.035 * k * breathe;
    final sx = 1 - 0.025 * k * breathe;
    final lean = math.sin(2 * math.pi * time);

    for (var i = 0; i < mesh.vertexCount; i++) {
      var x = rest[i * 2];
      var y = rest[i * 2 + 1];
      for (final r in regions) {
        (x, y) = r.move(i, x, y, time, k, amp);
      }
      // 0 at the base, 1 at the top: the base stays put.
      final h = ((ground - y) / mesh.height).clamp(0.0, 1.0);
      final ripple = math.sin(2 * math.pi * (2 * time - 1.5 * h));
      final dx = sway * (math.pow(h, 1.5) * lean + 0.22 * h * ripple);
      out[i * 2] = cx + (x - cx) * sx + dx;
      out[i * 2 + 1] = ground - (ground - y) * sy;
    }
  }
}

/// `spin` preset: one whole turn per loop around the drawing's middle, with
/// a little twinkle in size (suns, stars, wheels). Regions move first, in
/// the drawing's own frame.
class SpinDeformer implements DrawingDeformer {
  SpinDeformer(
    this.mesh, {
    this.params = const AnimParams(),
    this.regions = const [],
  });

  final DrawingMesh mesh;
  final AnimParams params;
  final List<RegionBinding> regions;

  @override
  void apply(double seconds, Float32List out) {
    final rest = mesh.rest;
    final time = seconds * params.speed;
    final k = params.amplitude / 0.08;
    final amp = params.amplitude * mesh.height;
    final angle = 2 * math.pi * time / kAnimLoopSeconds;
    final scale = 1 + 0.04 * k * math.sin(2 * math.pi * 2 * time);
    final c = math.cos(angle) * scale;
    final s = math.sin(angle) * scale;
    final px = mesh.width / 2;
    final py = mesh.height / 2;
    for (var i = 0; i < mesh.vertexCount; i++) {
      var x = rest[i * 2];
      var y = rest[i * 2 + 1];
      for (final r in regions) {
        (x, y) = r.move(i, x, y, time, k, amp);
      }
      final dx = x - px;
      final dy = y - py;
      out[i * 2] = px + dx * c - dy * s;
      out[i * 2 + 1] = py + dx * s + dy * c;
    }
  }
}

/// `sticker` fallback: the picture is not deformed, it only rocks gently
/// around its base. Safe for any texture, even a whole sheet of paper.
class StickerDeformer implements DrawingDeformer {
  StickerDeformer(this.mesh, {this.params = const AnimParams()});

  final DrawingMesh mesh;
  final AnimParams params;

  @override
  void apply(double seconds, Float32List out) {
    final rest = mesh.rest;
    final time = seconds * params.speed;
    final angle = 0.05 * math.sin(2 * math.pi * 0.5 * time);
    final scale = 1 + 0.012 * math.sin(2 * math.pi * time);
    final c = math.cos(angle) * scale;
    final s = math.sin(angle) * scale;
    final px = mesh.width / 2;
    final py = mesh.height;
    for (var i = 0; i < mesh.vertexCount; i++) {
      final dx = rest[i * 2] - px;
      final dy = rest[i * 2 + 1] - py;
      out[i * 2] = px + dx * c - dy * s;
      out[i * 2 + 1] = py + dx * s + dy * c;
    }
  }
}

/// `walk` preset: legs (regions) swing around their pivots while the body
/// waddles from foot to foot and bobs once per step, two steps a second.
/// Without regions the waddle alone still reads as walking.
class WalkDeformer implements DrawingDeformer {
  WalkDeformer(
    this.mesh, {
    this.params = const AnimParams(),
    this.regions = const [],
  });

  final DrawingMesh mesh;
  final AnimParams params;
  final List<RegionBinding> regions;

  @override
  void apply(double seconds, Float32List out) {
    final rest = mesh.rest;
    final time = seconds * params.speed;
    final k = params.amplitude / 0.08;
    final amp = params.amplitude * mesh.height;
    final ground = mesh.height;
    final cx = mesh.width / 2;

    // Lifted at mid-step, down when a foot lands (twice per second).
    final bob = amp * 0.45 * math.sin(math.pi * 2 * time).abs();
    final rock = 0.07 * k * math.sin(2 * math.pi * time);
    final c = math.cos(rock);
    final s = math.sin(rock);

    for (var i = 0; i < mesh.vertexCount; i++) {
      var x = rest[i * 2];
      var y = rest[i * 2 + 1];
      for (final r in regions) {
        (x, y) = r.move(i, x, y, time, k, amp);
      }
      final dx = x - cx;
      final dy = y - ground;
      out[i * 2] = cx + dx * c - dy * s;
      out[i * 2 + 1] = ground + dx * s + dy * c - bob;
    }
  }
}

/// `fly` preset: wings (regions) flap while the body glides up and down and
/// tilts into the glide. Without regions the body beats gently instead.
class FlyDeformer implements DrawingDeformer {
  FlyDeformer(
    this.mesh, {
    this.params = const AnimParams(),
    this.regions = const [],
  });

  final DrawingMesh mesh;
  final AnimParams params;
  final List<RegionBinding> regions;

  @override
  void apply(double seconds, Float32List out) {
    final rest = mesh.rest;
    final time = seconds * params.speed;
    final k = params.amplitude / 0.08;
    final amp = params.amplitude * mesh.height;
    final cx = mesh.width / 2;
    final cy = mesh.height / 2;

    final glide = amp * 1.2 * math.sin(2 * math.pi * 0.5 * time);
    final tilt = 0.08 * k * math.cos(2 * math.pi * 0.5 * time);
    final c = math.cos(tilt);
    final s = math.sin(tilt);
    // Without wings of its own the whole body "beats" like one.
    final beat = regions.isEmpty
        ? 0.06 * k * math.sin(2 * math.pi * 1.5 * time)
        : 0.0;

    for (var i = 0; i < mesh.vertexCount; i++) {
      var x = rest[i * 2];
      var y = rest[i * 2 + 1];
      for (final r in regions) {
        (x, y) = r.move(i, x, y, time, k, amp);
      }
      final dx = (x - cx) * (1 + beat * 0.5);
      final dy = (y - cy) * (1 - beat);
      out[i * 2] = cx + dx * c - dy * s;
      out[i * 2 + 1] = cy + dx * s + dy * c - glide;
    }
  }
}
