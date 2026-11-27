import 'dart:typed_data';

import 'drawing_mesh.dart';

/// Moves the vertices of a [DrawingMesh] over time. Every preset loops
/// seamlessly every [kAnimLoopSeconds] (at speed 1), so a clip of that length
/// can be exported as a perfect loop.
abstract interface class DrawingDeformer {
  /// Writes deformed positions for time [seconds] into [out] (same layout as
  /// [DrawingMesh.rest]).
  void apply(double seconds, Float32List out);
}

/// Loop length of every preset at speed 1.
const double kAnimLoopSeconds = 2;
