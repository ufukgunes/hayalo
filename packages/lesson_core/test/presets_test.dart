import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_core.dart';

/// A 200×100 texture that is fully opaque.
DrawingMesh solidMesh() => DrawingMesh.fromAlpha(
  alpha: Uint8List(200 * 100)..fillRange(0, 200 * 100, 255),
  width: 200,
  height: 100,
);

Float32List frame(DrawingDeformer d, DrawingMesh mesh, double t) {
  final out = Float32List(mesh.rest.length);
  d.apply(t, out);
  return out;
}

double maxMove(Float32List a, Float32List b) {
  var m = 0.0;
  for (var i = 0; i < a.length; i++) {
    m = math.max(m, (a[i] - b[i]).abs());
  }
  return m;
}

double maxY(Float32List p) {
  var m = double.negativeInfinity;
  for (var i = 1; i < p.length; i += 2) {
    m = math.max(m, p[i]);
  }
  return m;
}

void main() {
  final mesh = solidMesh();
  const tail = AnimRegion(
    id: 'tail',
    polygon: [
      LessonPoint(700, 0),
      LessonPoint(1000, 0),
      LessonPoint(1000, 1000),
      LessonPoint(700, 1000),
    ],
    motion: RegionMotion.flap,
    pivot: LessonPoint(700, 500),
  );
  // Texture 200×100 → canvas 1000×500, placed at y 250.
  const toTemplate = Affine2(5, 0, 0, 0, 5, 250);

  test('every preset moves and loops every two seconds', () {
    for (final preset in AnimPreset.values) {
      final d = buildDeformer(mesh: mesh, preset: preset);
      final a = frame(d, mesh, 0.37);
      expect(
        maxMove(a, frame(d, mesh, 0.37 + kAnimLoopSeconds)),
        lessThan(1e-3),
        reason: '$preset must loop',
      );
      expect(
        maxMove(a, frame(d, mesh, 0.9)),
        greaterThan(0.3),
        reason: '$preset must move',
      );
      for (final v in a) {
        expect(v.isFinite, isTrue, reason: '$preset');
      }
    }
  });

  test('presets pick their own deformer', () {
    DrawingDeformer of(AnimPreset p) => buildDeformer(mesh: mesh, preset: p);
    expect(of(AnimPreset.swim), isA<SwimDeformer>());
    expect(of(AnimPreset.hop), isA<HopDeformer>());
    expect(of(AnimPreset.wiggle), isA<WiggleDeformer>());
    expect(of(AnimPreset.sticker), isA<StickerDeformer>());
    expect(of(AnimPreset.walk), isA<WalkDeformer>());
    expect(of(AnimPreset.fly), isA<FlyDeformer>());
    expect(of(AnimPreset.spin), isA<SpinDeformer>());
  });

  test('spin turns once per loop around the middle', () {
    final d = SpinDeformer(mesh);
    final rest = mesh.rest;
    final quarter = frame(d, mesh, kAnimLoopSeconds / 4);
    final cx = mesh.width / 2;
    final cy = mesh.height / 2;
    for (var i = 0; i < mesh.vertexCount; i++) {
      // A quarter turn clockwise on screen: (dx, dy) → (−dy, dx).
      final dx = rest[i * 2] - cx;
      final dy = rest[i * 2 + 1] - cy;
      expect(quarter[i * 2], closeTo(cx - dy, 1e-3));
      expect(quarter[i * 2 + 1], closeTo(cy + dx, 1e-3));
    }
  });

  test('hop never sinks below the ground and leaves it in the air', () {
    final d = HopDeformer(mesh);
    var highest = 0.0;
    for (var t = 0.0; t < 1; t += 0.02) {
      final bottom = maxY(frame(d, mesh, t));
      expect(bottom, lessThanOrEqualTo(mesh.height + 1e-3));
      highest = math.max(highest, mesh.height - bottom);
    }
    // Default amplitude: jumps about 18 % of its height.
    expect(highest, closeTo(0.08 * 2.2 * mesh.height, 1));
    // Squashed (wider, lower) in the middle of the ground contact.
    final squashed = frame(d, mesh, 0.15);
    expect(maxY(squashed), closeTo(mesh.height, 1e-3));
    expect(squashed[0], lessThan(0)); // top-left corner pushed outward
    expect(squashed[1], greaterThan(5)); // and down
  });

  test('wiggle keeps the base still and sways the top', () {
    final d = WiggleDeformer(mesh);
    final cols = mesh.columns + 1;
    var top = 0.0;
    var base = 0.0;
    for (var t = 0.0; t < 2; t += 0.05) {
      final f = frame(d, mesh, t);
      final topMid = (cols ~/ 2) * 2;
      final baseMid = (mesh.rows * cols + cols ~/ 2) * 2;
      top = math.max(top, (f[topMid] - mesh.rest[topMid]).abs());
      base = math.max(base, (f[baseMid] - mesh.rest[baseMid]).abs());
      expect(f[baseMid + 1], closeTo(mesh.height, 1e-3));
    }
    expect(top, greaterThan(8));
    expect(base, lessThan(0.5));
  });

  test('walk keeps its feet on the ground line and bobs', () {
    final d = WalkDeformer(mesh);
    // Bottom-centre vertex: the point the body waddles around.
    final i = (mesh.rows * (mesh.columns + 1) + mesh.columns ~/ 2) * 2;
    var lift = 0.0;
    var landed = double.infinity;
    for (var t = 0.0; t < 1; t += 0.01) {
      final up = mesh.height - frame(d, mesh, t)[i + 1];
      lift = math.max(lift, up);
      landed = math.min(landed, up);
    }
    expect(landed, closeTo(0, 0.2), reason: 'a foot lands on the ground');
    expect(lift, closeTo(0.08 * 0.45 * mesh.height, 0.2));
  });

  test('fly glides up and down by about its amplitude', () {
    final d = FlyDeformer(mesh);
    var top = double.infinity;
    var bottom = double.negativeInfinity;
    for (var t = 0.0; t < 2; t += 0.02) {
      final f = frame(d, mesh, t);
      // Centre vertex.
      final i = ((mesh.rows ~/ 2) * (mesh.columns + 1) + mesh.columns ~/ 2) * 2;
      top = math.min(top, f[i + 1]);
      bottom = math.max(bottom, f[i + 1]);
    }
    expect(bottom - top, closeTo(2 * 0.08 * 1.2 * mesh.height, 1.5));
  });

  test('sticker only rocks a little', () {
    final d = StickerDeformer(mesh);
    var most = 0.0;
    for (var t = 0.0; t < 2; t += 0.05) {
      most = math.max(most, maxMove(frame(d, mesh, t), mesh.rest));
    }
    expect(most, inInclusiveRange(2, 9));
  });

  test('regions move only for an aligned drawing, never for a sticker', () {
    double tailTravel(DrawingDeformer d) {
      // Near the right edge, mid height: well inside the tail region (the
      // outermost vertices sit exactly on the polygon border).
      final i = ((mesh.rows ~/ 4) * (mesh.columns + 1) + mesh.columns - 1) * 2;
      var lo = double.infinity;
      var hi = double.negativeInfinity;
      for (var t = 0.0; t < 2; t += 0.02) {
        final f = frame(d, mesh, t);
        // Relative to the bottom-left vertex, to cancel whole-body motion.
        final rel = f[i + 1] - f[(mesh.rows * (mesh.columns + 1)) * 2 + 1];
        lo = math.min(lo, rel);
        hi = math.max(hi, rel);
      }
      return hi - lo;
    }

    final aligned = buildDeformer(
      mesh: mesh,
      preset: AnimPreset.hop,
      regions: const [tail],
      toTemplate: toTemplate,
    );
    final unaligned = buildDeformer(
      mesh: mesh,
      preset: AnimPreset.hop,
      regions: const [tail],
    );
    expect((aligned as HopDeformer).regions, hasLength(1));
    expect((unaligned as HopDeformer).regions, isEmpty);
    expect(tailTravel(aligned), greaterThan(tailTravel(unaligned) + 10));

    final sticker = buildDeformer(
      mesh: mesh,
      preset: AnimPreset.sticker,
      regions: const [tail],
      toTemplate: toTemplate,
    );
    expect(sticker, isA<StickerDeformer>());

    // swim: an aligned drawing waves along its own body, tail-heavy.
    final swim =
        buildDeformer(
              mesh: mesh,
              preset: AnimPreset.swim,
              regions: const [tail],
              toTemplate: toTemplate,
              templateBox: const BBox(0, 250, 1000, 750),
            )
            as SwimDeformer;
    expect(swim.tailHeavy, isTrue);
    expect(swim.regions, hasLength(1));
    final free =
        buildDeformer(mesh: mesh, preset: AnimPreset.swim) as SwimDeformer;
    expect(free.tailHeavy, isFalse);
  });
}
