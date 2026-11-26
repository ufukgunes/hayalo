import 'dart:math' as math;
import 'dart:typed_data';

import '../model/geometry.dart';
import '../model/lesson.dart';
import 'stroke_math.dart';

/// Builds the lesson template (silhouette + bbox) from the final drawing:
/// every non-guide stroke of every step.
///
/// The silhouette is the filled outer outline, computed the same way the
/// photo pipeline fills a child's drawing: rasterize the lines, bridge small
/// gaps, flood-fill from outside, and trace what the outside cannot reach.
///
/// [resolution] is the raster grid size (cells per canvas side); [gap] is the
/// largest opening in an outline (canvas units) that still gets closed.
LessonTemplate buildTemplate(
  List<LessonStep> steps, {
  int resolution = 250,
  double gap = 24,
  double simplifyTolerance = 3,
}) {
  final strokes = [
    for (final step in steps)
      for (final stroke in step.strokes)
        if (!stroke.isGuide) stroke,
  ];
  if (strokes.isEmpty) {
    return const LessonTemplate(bbox: BBox(0, 0, kCanvasSize, kCanvasSize));
  }

  final n = resolution;
  final cell = kCanvasSize / n;
  var grid = Uint8List(n * n);

  // Rasterize: stamp a disc at every densified point.
  var left = kCanvasSize, top = kCanvasSize, right = 0.0, bottom = 0.0;
  for (final stroke in strokes) {
    final radius = math.max(stroke.width / 2, cell * 0.75);
    final pts = _densify(smoothStroke(stroke.points), cell * 0.5);
    for (final p in pts) {
      _stamp(grid, n, p.x / cell, p.y / cell, radius / cell);
    }
    // The box covers the raw points too: smoothing cuts corners, but the
    // validator and the pipeline measure against what the lesson stores.
    for (final p in [...pts, ...stroke.points]) {
      left = math.min(left, p.x - stroke.width / 2);
      top = math.min(top, p.y - stroke.width / 2);
      right = math.max(right, p.x + stroke.width / 2);
      bottom = math.max(bottom, p.y + stroke.width / 2);
    }
  }

  // Close gaps, fill the inside, then undo the growth.
  final r = math.max(1, (gap / 2 / cell).round());
  grid = _dilate(grid, n, r);
  grid = _fillInside(grid, n);
  grid = _erode(grid, n, r);

  final silhouette = <(int, List<LessonPoint>)>[];
  final seen = Uint8List(n * n);
  final minArea = (n * n * 0.0008).round();
  for (var start = 0; start < n * n; start++) {
    if (grid[start] == 0 || seen[start] != 0) continue;
    final area = _mark(grid, seen, n, start);
    if (area < minArea) continue;
    final outline = _trace(grid, n, start % n, start ~/ n);
    final poly = quantizeStroke(
      simplifyStroke([
        for (final (x, y) in outline)
          LessonPoint((x + 0.5) * cell, (y + 0.5) * cell),
      ], tolerance: simplifyTolerance),
    );
    if (poly.length >= 3) silhouette.add((area, poly));
  }
  silhouette.sort((a, b) => b.$1.compareTo(a.$1));

  return LessonTemplate(
    bbox: BBox(
      math.max(0, left).floorToDouble(),
      math.max(0, top).floorToDouble(),
      math.min(kCanvasSize, right).ceilToDouble(),
      math.min(kCanvasSize, bottom).ceilToDouble(),
    ),
    silhouette: [for (final (_, poly) in silhouette) poly],
  );
}

List<LessonPoint> _densify(List<LessonPoint> pts, double step) {
  if (pts.length < 2) return pts;
  final out = <LessonPoint>[pts.first];
  for (var i = 1; i < pts.length; i++) {
    final a = pts[i - 1];
    final b = pts[i];
    final d = math.sqrt(math.pow(b.x - a.x, 2) + math.pow(b.y - a.y, 2));
    final k = math.max(1, (d / step).ceil());
    for (var s = 1; s <= k; s++) {
      out.add(
        LessonPoint(a.x + (b.x - a.x) * s / k, a.y + (b.y - a.y) * s / k),
      );
    }
  }
  return out;
}

void _stamp(Uint8List grid, int n, double cx, double cy, double radius) {
  final x0 = math.max(0, (cx - radius).floor());
  final x1 = math.min(n - 1, (cx + radius).ceil());
  final y0 = math.max(0, (cy - radius).floor());
  final y1 = math.min(n - 1, (cy + radius).ceil());
  final r2 = radius * radius;
  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      if (dx * dx + dy * dy <= r2) grid[y * n + x] = 1;
    }
  }
}

/// Square dilation by [r] cells (two separable passes).
Uint8List _dilate(Uint8List src, int n, int r) => _box(src, n, r, grow: true);

Uint8List _erode(Uint8List src, int n, int r) => _box(src, n, r, grow: false);

Uint8List _box(Uint8List src, int n, int r, {required bool grow}) {
  // Erosion treats the area outside the grid as filled, so shapes touching
  // the canvas edge are not eaten away.
  final hit = grow ? 1 : 0;
  Uint8List pass(Uint8List input, {required bool horizontal}) {
    final out = Uint8List(n * n);
    for (var a = 0; a < n; a++) {
      for (var b = 0; b < n; b++) {
        var value = 1 - hit;
        for (var k = -r; k <= r; k++) {
          final q = b + k;
          if (q < 0 || q >= n) continue;
          final v = horizontal ? input[a * n + q] : input[q * n + a];
          if (v == hit) {
            value = hit;
            break;
          }
        }
        if (horizontal) {
          out[a * n + b] = value;
        } else {
          out[b * n + a] = value;
        }
      }
    }
    return out;
  }

  return pass(pass(src, horizontal: true), horizontal: false);
}

/// Everything the outside cannot reach (4-connected) becomes filled.
Uint8List _fillInside(Uint8List grid, int n) {
  final outside = Uint8List(n * n);
  final queue = <int>[];
  void push(int x, int y) {
    if (x < 0 || y < 0 || x >= n || y >= n) return;
    final i = y * n + x;
    if (grid[i] != 0 || outside[i] != 0) return;
    outside[i] = 1;
    queue.add(i);
  }

  for (var i = 0; i < n; i++) {
    push(i, 0);
    push(i, n - 1);
    push(0, i);
    push(n - 1, i);
  }
  while (queue.isNotEmpty) {
    final i = queue.removeLast();
    final x = i % n;
    final y = i ~/ n;
    push(x + 1, y);
    push(x - 1, y);
    push(x, y + 1);
    push(x, y - 1);
  }
  return Uint8List.fromList([for (final o in outside) 1 - o]);
}

/// Flood-marks the 8-connected component containing [start]; returns its area.
int _mark(Uint8List grid, Uint8List seen, int n, int start) {
  final queue = <int>[start];
  seen[start] = 1;
  var area = 0;
  while (queue.isNotEmpty) {
    final i = queue.removeLast();
    area++;
    final x = i % n;
    final y = i ~/ n;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final nx = x + dx;
        final ny = y + dy;
        if (nx < 0 || ny < 0 || nx >= n || ny >= n) continue;
        final j = ny * n + nx;
        if (grid[j] == 0 || seen[j] != 0) continue;
        seen[j] = 1;
        queue.add(j);
      }
    }
  }
  return area;
}

/// Moore-neighbour boundary tracing, clockwise, starting at the component's
/// first cell in raster order ([sx], [sy]).
List<(int, int)> _trace(Uint8List grid, int n, int sx, int sy) {
  // Clockwise on screen (y down): E, SE, S, SW, W, NW, N, NE.
  const dx = [1, 1, 0, -1, -1, -1, 0, 1];
  const dy = [0, 1, 1, 1, 0, -1, -1, -1];
  bool filled(int x, int y) =>
      x >= 0 && y >= 0 && x < n && y < n && grid[y * n + x] != 0;

  final out = <(int, int)>[(sx, sy)];
  var x = sx, y = sy;
  var dir = 0; // pretend we arrived moving east: the west side is empty
  (int, int)? second;
  final limit = n * n * 4;
  for (var guard = 0; guard < limit; guard++) {
    var found = -1;
    for (var i = 0; i < 8; i++) {
      final d = (dir + 6 + i) % 8;
      if (filled(x + dx[d], y + dy[d])) {
        found = d;
        break;
      }
    }
    if (found < 0) break; // isolated cell
    final next = (x + dx[found], y + dy[found]);
    if (second == null) {
      second = next;
    } else if (x == sx && y == sy && next == second) {
      out.removeLast(); // closed the loop: drop the repeated start
      break;
    }
    x = next.$1;
    y = next.$2;
    dir = found;
    out.add(next);
  }
  return out;
}
