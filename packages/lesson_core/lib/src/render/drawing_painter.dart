import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../anim/drawing_mesh.dart';

/// Draws a child's drawing texture stretched over a deformed [DrawingMesh]
/// (SPEC §5 step 8). Pass a new [positions] buffer contents and call
/// `markNeedsPaint` (or rebuild) each frame.
class DrawingPainter extends CustomPainter {
  DrawingPainter({
    required this.image,
    required this.mesh,
    required this.positions,
    this.padding = 0.12,
    super.repaint,
  });

  /// Texture with premultiplied alpha, `mesh.width × mesh.height` pixels.
  final ui.Image image;
  final DrawingMesh mesh;

  /// Deformed vertex positions in texture pixels.
  final Float32List positions;

  /// Free space around the drawing, as a fraction of its size, so the
  /// deformation is not clipped by the canvas edge.
  final double padding;

  @override
  void paint(Canvas canvas, Size size) {
    if (mesh.isEmpty) return;
    final w = mesh.width * (1 + 2 * padding);
    final h = mesh.height * (1 + 2 * padding);
    final scale = math.min(size.width / w, size.height / h);
    if (scale <= 0) return;
    canvas.save();
    canvas.translate(
      (size.width - mesh.width * scale) / 2,
      (size.height - mesh.height * scale) / 2,
    );
    canvas.scale(scale);

    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      positions,
      textureCoordinates: mesh.rest,
      indices: mesh.indices,
    );
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..shader = ui.ImageShader(
        image,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
        filterQuality: FilterQuality.medium,
      );
    canvas.drawVertices(vertices, BlendMode.srcOver, paint);
    vertices.dispose();
    canvas.restore();
  }

  @override
  bool shouldRepaint(DrawingPainter oldDelegate) => true;
}
