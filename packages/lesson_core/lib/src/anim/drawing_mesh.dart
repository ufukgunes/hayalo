import 'dart:math' as math;
import 'dart:typed_data';

/// Triangulated grid covering the opaque part of a drawing texture (SPEC §5
/// step 7). Built from the child's own mask, not from the lesson template, so
/// every drawing gets a mesh that fits it.
class DrawingMesh {
  DrawingMesh._({
    required this.width,
    required this.height,
    required this.rest,
    required this.indices,
    required this.columns,
    required this.rows,
  });

  /// Builds a grid of about [cells] cells along the longer side, keeping only
  /// the cells that touch a pixel with alpha above [threshold].
  ///
  /// [alpha] holds one byte per pixel, row-major, `width × height`.
  factory DrawingMesh.fromAlpha({
    required Uint8List alpha,
    required int width,
    required int height,
    int cells = 20,
    int threshold = 24,
  }) {
    assert(alpha.length >= width * height, 'alpha buffer too small');
    final cell = math.max(width, height) / cells;
    final cols = math.max(1, (width / cell).ceil());
    final rows = math.max(1, (height / cell).ceil());
    final cw = width / cols;
    final ch = height / rows;

    final rest = Float32List((cols + 1) * (rows + 1) * 2);
    for (var r = 0; r <= rows; r++) {
      for (var c = 0; c <= cols; c++) {
        final i = (r * (cols + 1) + c) * 2;
        rest[i] = c * cw;
        rest[i + 1] = r * ch;
      }
    }

    bool covered(int c, int r) {
      const samples = 4;
      for (var sy = 0; sy <= samples; sy++) {
        final y = math.min(height - 1, ((r + sy / samples) * ch).floor());
        for (var sx = 0; sx <= samples; sx++) {
          final x = math.min(width - 1, ((c + sx / samples) * cw).floor());
          if (alpha[y * width + x] > threshold) return true;
        }
      }
      return false;
    }

    final indices = <int>[];
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (!covered(c, r)) continue;
        final tl = r * (cols + 1) + c;
        final tr = tl + 1;
        final bl = tl + cols + 1;
        final br = bl + 1;
        indices.addAll([tl, tr, bl, tr, br, bl]);
      }
    }

    return DrawingMesh._(
      width: width.toDouble(),
      height: height.toDouble(),
      rest: rest,
      indices: Uint16List.fromList(indices),
      columns: cols,
      rows: rows,
    );
  }

  /// Texture size in pixels.
  final double width;
  final double height;

  /// Undeformed vertex positions, `x0, y0, x1, y1, …`, in texture pixels.
  /// They double as texture coordinates.
  final Float32List rest;

  /// Triangle list into [rest].
  final Uint16List indices;

  final int columns;
  final int rows;

  int get vertexCount => rest.length ~/ 2;
  int get triangleCount => indices.length ~/ 3;
  bool get isEmpty => indices.isEmpty;
}
