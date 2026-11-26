import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_core.dart';

/// 100×50 texture, opaque on the left 60 px only.
Uint8List leftBlock() {
  final a = Uint8List(100 * 50);
  for (var y = 0; y < 50; y++) {
    for (var x = 0; x < 60; x++) {
      a[y * 100 + x] = 255;
    }
  }
  return a;
}

void main() {
  test('mesh covers only opaque cells', () {
    final mesh = DrawingMesh.fromAlpha(
      alpha: leftBlock(),
      width: 100,
      height: 50,
      cells: 10,
    );
    expect(mesh.columns, 10);
    expect(mesh.rows, 5);
    expect(mesh.vertexCount, 11 * 6);
    // Columns 0–5 touch opaque pixels (column 5 at its left edge x=50..59).
    expect(mesh.triangleCount, 6 * 5 * 2);
    expect(mesh.rest.last, 50);
  });

  test('empty alpha gives an empty mesh', () {
    final mesh = DrawingMesh.fromAlpha(
      alpha: Uint8List(40 * 40),
      width: 40,
      height: 40,
    );
    expect(mesh.isEmpty, isTrue);
  });

  test('affine inverse and translate compose', () {
    const m = Affine2(2, 0, 10, 0, 4, -6);
    final (x, y) = m.apply(3, 5);
    expect((x, y), (16.0, 14.0));
    final (bx, by) = m.inverse().apply(x, y);
    expect(bx, closeTo(3, 1e-9));
    expect(by, closeTo(5, 1e-9));
    expect(m.afterTranslate(1, 1).apply(2, 4), m.apply(3, 5));
  });

  group('swim', () {
    final mesh = DrawingMesh.fromAlpha(
      alpha: Uint8List(200 * 100)..fillRange(0, 200 * 100, 255),
      width: 200,
      height: 100,
      cells: 10,
    );

    test('moves the tail more than the head and never moves x', () {
      final out = Float32List(mesh.rest.length);
      var head = 0.0, tail = 0.0;
      for (var f = 0; f < 40; f++) {
        SwimDeformer(mesh).apply(f / 20, out);
        for (var i = 0; i < mesh.vertexCount; i++) {
          expect(out[i * 2], mesh.rest[i * 2]);
          final dy = (out[i * 2 + 1] - mesh.rest[i * 2 + 1]).abs();
          if (mesh.rest[i * 2] == 0) head = head < dy ? dy : head;
          if (mesh.rest[i * 2] == 200) tail = tail < dy ? dy : tail;
        }
      }
      expect(tail, greaterThan(head * 2.5));
      // Stays within amplitude (+ bob): 0.08 × 100 × 1.2.
      expect(tail, lessThanOrEqualTo(0.08 * 100 * 1.2 + 1e-3));
    });

    test('region binds inside vertices and keeps the pivot still', () {
      const region = AnimRegion(
        id: 'tail',
        motion: RegionMotion.flap,
        pivot: LessonPoint(750, 500),
        polygon: [
          LessonPoint(750, 250),
          LessonPoint(1000, 250),
          LessonPoint(1000, 750),
          LessonPoint(750, 750),
        ],
      );
      // Texture 200×100 px ↔ canvas 0–1000 × 250–750.
      const toTemplate = Affine2(5, 0, 0, 0, 5, 250);
      final b = RegionBinding.bind(region, mesh, toTemplate)!;
      expect(b.pivotX, closeTo(150, 1e-6));
      expect(b.pivotY, closeTo(50, 1e-6));
      for (var i = 0; i < mesh.vertexCount; i++) {
        final x = mesh.rest[i * 2];
        final y = mesh.rest[i * 2 + 1];
        if (x < 150) expect(b.weights[i], 0, reason: 'vertex $i is body');
        // Strictly inside the region (edges are ambiguous).
        if (x > 150 && x < 200 && y > 0 && y < 100) {
          expect(b.weights[i], greaterThan(0), reason: 'vertex $i is tail');
        }
      }

      final plain = Float32List(mesh.rest.length);
      final flapped = Float32List(mesh.rest.length);
      SwimDeformer(mesh).apply(0.2, plain);
      SwimDeformer(mesh, regions: [b]).apply(0.2, flapped);
      var moved = 0;
      for (var i = 0; i < mesh.vertexCount; i++) {
        final same = plain[i * 2] == flapped[i * 2];
        if (b.weights[i] == 0) expect(same, isTrue);
        if (!same) moved++;
      }
      expect(moved, greaterThan(0));
    });

    test('template axis follows a rotated drawing', () {
      // Drawing rotated 90°: texture +y is the template's +x (head→tail).
      const toTemplate = Affine2(0, 5, 0, -5, 0, 1000);
      final axis = BodyAxis.fromTemplate(
        mesh,
        toTemplate,
        const BBox(0, 0, 500, 1000),
      );
      expect(axis.normalX.abs(), closeTo(1, 1e-6));
      expect(axis.normalY, closeTo(0, 1e-6));
      final out = Float32List(mesh.rest.length);
      SwimDeformer(mesh, axis: axis).apply(0.3, out);
      var movedX = false;
      for (var i = 0; i < mesh.vertexCount; i++) {
        if ((out[i * 2] - mesh.rest[i * 2]).abs() > 0.5) movedX = true;
      }
      expect(movedX, isTrue);
      // u grows down the texture, along the body.
      expect(axis.u.first, 0);
      expect(axis.u.last, 1);
    });

    test('misaligned region does not bind', () {
      const region = AnimRegion(
        id: 'far',
        motion: RegionMotion.flap,
        polygon: [LessonPoint(0, 0), LessonPoint(10, 0), LessonPoint(10, 10)],
      );
      const toTemplate = Affine2(1, 0, 500, 0, 1, 500);
      expect(RegionBinding.bind(region, mesh, toTemplate), isNull);
    });
  });
}
