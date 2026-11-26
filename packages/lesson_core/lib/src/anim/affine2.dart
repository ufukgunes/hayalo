import 'dart:math' as math;

/// 2D affine transform `[a b c; d e f]`: x' = a·x + b·y + c, y' = d·x + e·y + f.
class Affine2 {
  const Affine2(this.a, this.b, this.c, this.d, this.e, this.f);

  /// From a row-major list of six values.
  factory Affine2.fromList(List<double> m) =>
      Affine2(m[0], m[1], m[2], m[3], m[4], m[5]);

  static const Affine2 identity = Affine2(1, 0, 0, 0, 1, 0);

  final double a, b, c, d, e, f;

  (double, double) apply(double x, double y) =>
      (a * x + b * y + c, d * x + e * y + f);

  /// This transform applied after shifting the input by ([dx], [dy]).
  Affine2 afterTranslate(double dx, double dy) =>
      Affine2(a, b, a * dx + b * dy + c, d, e, d * dx + e * dy + f);

  /// Inverse transform. Returns [identity] for a degenerate matrix.
  Affine2 inverse() {
    final det = a * e - b * d;
    if (det.abs() < 1e-12) return identity;
    final ia = e / det;
    final ib = -b / det;
    final id = -d / det;
    final ie = a / det;
    return Affine2(ia, ib, -(ia * c + ib * f), id, ie, -(id * c + ie * f));
  }

  /// Rotation part in radians.
  double get rotation => math.atan2(d, a);

  List<double> toList() => [a, b, c, d, e, f];
}
