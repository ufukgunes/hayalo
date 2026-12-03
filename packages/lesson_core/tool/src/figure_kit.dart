// Figure helpers for the monthly packs (gen_dinosaurs_path.dart,
// gen_space_path.dart, gen_fairy_path.dart), on top of draft_kit.dart.
import 'dart:math' as math;

import 'package:lesson_core/lesson_core.dart';

import 'draft_kit.dart';

/// A point on an ellipse at [deg] degrees (0 = right, 90 = down).
Pt on(double cx, double cy, double rx, double ry, double deg) =>
    Pt(cx + rx * math.cos(rad(deg)), cy + ry * math.sin(rad(deg)));

/// A point of an ellipse turned by [tilt] degrees, [t] degrees along it.
Pt tiltedAt(double cx, double cy, double rx, double ry, double tilt, double t) {
  final x = rx * math.cos(rad(t));
  final y = ry * math.sin(rad(t));
  final c = math.cos(rad(tilt));
  final s = math.sin(rad(tilt));
  return Pt(cx + x * c - y * s, cy + x * s + y * c);
}

/// An ellipse turned by [tilt] degrees (negative: rising to the right).
List<Pt> tilted(
  double cx,
  double cy,
  double rx,
  double ry,
  double tilt, {
  double start = 180,
}) => [
  for (var i = 0; i <= 36; i++) tiltedAt(cx, cy, rx, ry, tilt, start + i * 10),
];

/// Where a vertical line at [x] meets [outline]: its lowest point there, or
/// the highest with [top].
double edgeY(List<Pt> outline, double x, {bool top = false}) {
  double? best;
  for (var i = 1; i < outline.length; i++) {
    final a = outline[i - 1];
    final b = outline[i];
    if ((a.x - x) * (b.x - x) > 0 || a.x == b.x) continue;
    final y = a.y + (b.y - a.y) * (x - a.x) / (b.x - a.x);
    if (best == null || (top ? y < best : y > best)) best = y;
  }
  return best!;
}

List<num> xy(Pt p) => [p.x, p.y];

/// A leg hanging from [body] at [x]: both sides start on the body's edge
/// (so the outline stays closed), a rounded foot at [bottom].
List<Pt> legUnder(List<Pt> body, double x, double bottom, double half) =>
    curve([
      [x - half, edgeY(body, x - half) - 4],
      [x - half - 2, bottom - half * 0.6],
      [x, bottom],
      [x + half + 2, bottom - half * 0.6],
      [x + half, edgeY(body, x + half) - 4],
    ]);

/// A straight leg like a pillar under [body], with a flat foot.
List<Pt> pillarUnder(List<Pt> body, double x, double bottom, double half) =>
    pts([
      [x - half, edgeY(body, x - half) - 4],
      [x - half, bottom],
      [x + half, bottom],
      [x + half, edgeY(body, x + half) - 4],
    ]);

/// Triangles standing on an ellipse's edge at the [at] angles: [half]
/// degrees wide at the base, [height] tall.
List<Stroke> spikes(
  double cx,
  double cy,
  double rx,
  double ry,
  List<double> at, {
  double half = 8,
  double height = 45,
  double width = 7,
}) => [
  for (final a in at)
    line(
      pts([
        xy(on(cx, cy, rx, ry, a - half)),
        xy(on(cx, cy, rx + height, ry + height, a)),
        xy(on(cx, cy, rx, ry, a + half)),
      ]),
      width: width,
    ),
];

/// [corners] joined by straight sides. The app (and the site) draws a
/// stroke as curves through the midpoints between its points, so a long
/// side needs points along it to stay straight and its corners sharp.
List<Pt> straight(List<Pt> corners, {double step = 40}) {
  final out = <Pt>[corners.first];
  for (var i = 1; i < corners.length; i++) {
    final a = corners[i - 1];
    final b = corners[i];
    final n = math.max(
      1,
      (math.sqrt(math.pow(b.x - a.x, 2) + math.pow(b.y - a.y, 2)) / step)
          .ceil(),
    );
    for (var k = 1; k <= n; k++) {
      out.add(Pt(a.x + (b.x - a.x) * k / n, a.y + (b.y - a.y) * k / n));
    }
  }
  return out;
}

/// A thick band (an arm, a tail) [half] wide on each side of a smooth line
/// through [centre]: open at its start, which goes into the body, closed
/// at its end.
List<Pt> band(List<List<num>> centre, double half) {
  final c = curve(centre);
  final left = <Pt>[];
  final right = <Pt>[];
  for (var i = 0; i < c.length; i++) {
    final a = c[math.max(0, i - 1)];
    final b = c[math.min(c.length - 1, i + 1)];
    final len = math.sqrt(math.pow(b.x - a.x, 2) + math.pow(b.y - a.y, 2));
    final nx = -(b.y - a.y) / len;
    final ny = (b.x - a.x) / len;
    left.add(Pt(c[i].x + nx * half, c[i].y + ny * half));
    right.add(Pt(c[i].x - nx * half, c[i].y - ny * half));
  }
  return [...left, ...right.reversed];
}

/// A closed rectangle.
List<Pt> rect(double x0, double y0, double x1, double y1) => straight(
  pts([
    [x0, y0],
    [x1, y0],
    [x1, y1],
    [x0, y1],
    [x0, y0],
  ]),
);

/// A closed rectangle with corners rounded by [r].
List<Pt> roundedRect(double x0, double y0, double x1, double y1, double r) => [
  ...arc(x1 - r, y0 + r, r, r, 270, 360),
  ...arc(x1 - r, y1 - r, r, r, 0, 90),
  ...arc(x0 + r, y1 - r, r, r, 90, 180),
  ...arc(x0 + r, y0 + r, r, r, 180, 270),
  Pt(x1 - r, y0),
];

/// The corners of a five-pointed star, outer and inner in turn, starting
/// with the outer corner at [first] degrees (-90: the top point).
List<Pt> starCorners(
  double cx,
  double cy,
  double outer,
  double inner, {
  double first = -90,
}) => [
  for (var i = 0; i <= 10; i++)
    on(
      cx,
      cy,
      i.isEven ? outer : inner,
      i.isEven ? outer : inner,
      first + 36 * i,
    ),
];

/// A small four-pointed sparkle: two crossing lines.
List<Stroke> sparkle(double x, double y, double r) => [
  line(
    pts([
      [x - r, y],
      [x + r, y],
    ]),
    width: 6,
  ),
  line(
    pts([
      [x, y - r],
      [x, y + r],
    ]),
    width: 6,
  ),
];

Stroke ground(double y, {double x0 = 160, double x1 = 840}) => guide(
  pts([
    [x0, y],
    [x1, y],
  ]),
);

Stroke middle({double y0 = 200, double y1 = 820}) => guide(
  pts([
    [500, y0],
    [500, y1],
  ]),
);

/// A plus sign of helper lines crossing at ([x], [y]).
List<Stroke> plus(double x, double y, {double half = 320}) => [
  guide(
    pts([
      [x, y - half],
      [x, y + half],
    ]),
  ),
  guide(
    pts([
      [x - half, y],
      [x + half, y],
    ]),
  ),
];

/// An eye: a circle with a dot looking forward.
List<Stroke> eye(double x, double y, double r, {double dx = 0}) => [
  line(circle(x, y, r), width: 6),
  line(circle(x + dx, y + r * 0.15, r * 0.4), width: 6),
];

/// A small smile under ([x], [y]).
Stroke smile(double x, double y, double rx, double ry) =>
    line(arc(x, y, rx, ry, 20, 160), width: 6);

AnimRegion box(
  String id,
  double x0,
  double y0,
  double x1,
  double y1,
  RegionMotion motion,
  List<num> pivot,
) => region(
  id,
  [
    [x0, y0],
    [x1, y0],
    [x1, y1],
    [x0, y1],
  ],
  motion,
  pivot,
);

const groundTr = 'Kâğıdın altına hafifçe yatay bir çizgi çiz: yer burası.';
const groundEn = 'Lightly draw a line near the bottom: the ground.';
const middleTr = 'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.';
const middleEn = 'Lightly draw a line down the middle of the paper.';
const acrossTr = 'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.';
const acrossEn = 'Lightly draw a line across the middle of the paper.';
const plusTr = 'Kâğıdın ortasına hafifçe bir artı çiz.';
const plusEn = 'Lightly draw a plus sign in the middle of the paper.';
