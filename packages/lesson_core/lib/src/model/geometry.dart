/// Side length of the normalized square lesson canvas. All lesson coordinates
/// are in `[0, kCanvasSize]` on both axes.
const double kCanvasSize = 1000;

/// A point on the normalized 0–1000 lesson canvas.
class LessonPoint {
  const LessonPoint(this.x, this.y);

  final double x;
  final double y;

  bool get isInCanvas =>
      x >= 0 && x <= kCanvasSize && y >= 0 && y <= kCanvasSize;

  /// Encodes as `[x, y]`, using ints when the value has no fraction to keep
  /// exported lesson files small.
  List<num> toJson() => [_compact(x), _compact(y)];

  @override
  bool operator ==(Object other) =>
      other is LessonPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'LessonPoint($x, $y)';
}

/// Axis-aligned box on the lesson canvas, stored as `[left, top, right, bottom]`.
class BBox {
  const BBox(this.left, this.top, this.right, this.bottom);

  /// Smallest box containing all [points]. Returns `null` for an empty input.
  static BBox? around(Iterable<LessonPoint> points) {
    double? l, t, r, b;
    for (final p in points) {
      l = l == null || p.x < l ? p.x : l;
      t = t == null || p.y < t ? p.y : t;
      r = r == null || p.x > r ? p.x : r;
      b = b == null || p.y > b ? p.y : b;
    }
    if (l == null) return null;
    return BBox(l, t!, r!, b!);
  }

  final double left;
  final double top;
  final double right;
  final double bottom;

  double get width => right - left;
  double get height => bottom - top;

  List<num> toJson() => [
    _compact(left),
    _compact(top),
    _compact(right),
    _compact(bottom),
  ];

  @override
  bool operator ==(Object other) =>
      other is BBox &&
      other.left == left &&
      other.top == top &&
      other.right == right &&
      other.bottom == bottom;

  @override
  int get hashCode => Object.hash(left, top, right, bottom);

  @override
  String toString() => 'BBox($left, $top, $right, $bottom)';
}

num _compact(double v) => v == v.roundToDouble() ? v.toInt() : v;
