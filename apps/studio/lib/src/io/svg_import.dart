import 'dart:math' as math;

import 'package:lesson_core/lesson_core.dart';
import 'package:xml/xml.dart';

import '../model/studio_doc.dart';

class SvgImportResult {
  const SvgImportResult(this.steps, this.warnings);

  final List<StudioStep> steps;
  final List<String> warnings;
}

/// Turns an SVG drawing (e.g. from Inkscape) into lesson steps.
///
/// - Each top-level group/layer becomes one step, in document order (bottom
///   layer first). Without groups, each shape becomes its own step.
/// - A layer whose label starts with `guide` yields guide strokes.
/// - A layer label that is not Inkscape's default "Layer N" is used as the
///   English instruction, so steps can be described while drawing.
/// - Curves are flattened; the viewBox is fitted into the 0–1000 canvas.
SvgImportResult importSvg(String source) {
  final warnings = <String>[];
  final XmlDocument doc;
  try {
    doc = XmlDocument.parse(source);
  } on XmlException catch (e) {
    return SvgImportResult(const [], ['Not a valid SVG: ${e.message}']);
  }
  final root = doc.rootElement;
  if (root.name.local != 'svg') {
    return const SvgImportResult([], ['Root element is not <svg>.']);
  }

  // Collect shapes per group.
  final groups = <_Group>[];
  final loose = <_Shape>[];
  for (final child in root.childElements) {
    if (_hidden(child)) continue;
    final local = child.name.local;
    if (local == 'g') {
      final shapes = <_Shape>[];
      _collect(child, _Mat.identity, shapes, warnings);
      if (shapes.isNotEmpty) groups.add(_Group(_label(child), shapes));
    } else if (_shapeTags.contains(local)) {
      _collect(child, _Mat.identity, loose, warnings);
    }
  }
  final all = [...loose, for (final g in groups) ...g.shapes];
  if (all.isEmpty) {
    return SvgImportResult(const [], [
      ...warnings,
      'No drawable shapes found.',
    ]);
  }

  // Source rectangle → canvas.
  var box = _viewBox(root);
  if (box == null) {
    final pts = [for (final s in all) ...s.points];
    final xs = pts.map((p) => p.$1);
    final ys = pts.map((p) => p.$2);
    box = (
      xs.reduce(math.min),
      ys.reduce(math.min),
      math.max(1e-6, xs.reduce(math.max) - xs.reduce(math.min)),
      math.max(1e-6, ys.reduce(math.max) - ys.reduce(math.min)),
    );
    warnings.add('No viewBox: fitted the drawing bounds to the canvas.');
  }
  final (bx, by, bw, bh) = box;
  final k = kCanvasSize / math.max(bw, bh);
  final ox = (kCanvasSize - bw * k) / 2 - bx * k;
  final oy = (kCanvasSize - bh * k) / 2 - by * k;

  Stroke? toStroke(_Shape s, StrokeKind kind) {
    final pts = quantizeStroke(
      simplifyStroke([
        for (final (x, y) in s.points) LessonPoint(x * k + ox, y * k + oy),
      ], tolerance: 1.2),
    );
    if (pts.isEmpty) return null;
    return Stroke(
      points: pts,
      // SVGs without a stroke width get the studio's default pen.
      width: s.width > 0 ? (s.width * k).clamp(2, 60).roundToDouble() : 8,
      kind: kind,
    );
  }

  final steps = <StudioStep>[];
  void addStep(List<_Shape> shapes, String? label) {
    final guide = label != null && label.toLowerCase().startsWith('guide');
    final strokes = [
      for (final s in shapes)
        ?toStroke(s, guide ? StrokeKind.guide : StrokeKind.line),
    ];
    if (strokes.isEmpty) return;
    final useLabel =
        label != null &&
        !guide &&
        !RegExp(
          r'^(layer|katman)\s*\d*$',
          caseSensitive: false,
        ).hasMatch(label);
    steps.add(
      StudioStep(
        id: 's${steps.length + 1}',
        strokes: strokes,
        instruction: useLabel ? {'en': label} : const {},
        durationMs: suggestDurationMs(strokes),
      ),
    );
  }

  if (groups.isEmpty) {
    for (final s in loose) {
      addStep([s], null);
    }
  } else {
    if (loose.isNotEmpty) addStep(loose, null);
    for (final g in groups) {
      addStep(g.shapes, g.label);
    }
  }
  return SvgImportResult(steps, warnings);
}

/// A comfortable drawing time for [strokes]: longer lines take longer.
int suggestDurationMs(List<Stroke> strokes) {
  var length = 0.0;
  for (final s in strokes) {
    for (var i = 1; i < s.points.length; i++) {
      final a = s.points[i - 1];
      final b = s.points[i];
      length += math.sqrt(math.pow(b.x - a.x, 2) + math.pow(b.y - a.y, 2));
    }
  }
  final ms = 600 + length * 1.6 + strokes.length * 150;
  return (ms / 100).round().clamp(8, 60) * 100;
}

const _shapeTags = {
  'path',
  'line',
  'polyline',
  'polygon',
  'rect',
  'circle',
  'ellipse',
};

class _Group {
  _Group(this.label, this.shapes);

  final String? label;
  final List<_Shape> shapes;
}

class _Shape {
  _Shape(this.points, this.width);

  final List<(double, double)> points;
  final double width;
}

class _Mat {
  const _Mat(this.a, this.b, this.c, this.d, this.e, this.f);

  static const identity = _Mat(1, 0, 0, 1, 0, 0);

  // SVG order: x' = a·x + c·y + e, y' = b·x + d·y + f.
  final double a, b, c, d, e, f;

  _Mat then(_Mat m) => _Mat(
    a * m.a + c * m.b,
    b * m.a + d * m.b,
    a * m.c + c * m.d,
    b * m.c + d * m.d,
    a * m.e + c * m.f + e,
    b * m.e + d * m.f + f,
  );

  (double, double) apply(double x, double y) =>
      (a * x + c * y + e, b * x + d * y + f);

  double get scale => math.sqrt((a * d - b * c).abs());
}

bool _hidden(XmlElement e) {
  final style = e.getAttribute('style') ?? '';
  return e.getAttribute('display') == 'none' ||
      RegExp(r'display\s*:\s*none').hasMatch(style);
}

String? _label(XmlElement g) {
  for (final a in g.attributes) {
    if (a.name.local == 'label') return a.value.trim();
  }
  return g.getAttribute('id');
}

(double, double, double, double)? _viewBox(XmlElement root) {
  final vb = _numbers(root.getAttribute('viewBox') ?? '');
  if (vb.length == 4 && vb[2] > 0 && vb[3] > 0) {
    return (vb[0], vb[1], vb[2], vb[3]);
  }
  final w = _numbers(root.getAttribute('width') ?? '');
  final h = _numbers(root.getAttribute('height') ?? '');
  if (w.isNotEmpty && h.isNotEmpty && w.first > 0 && h.first > 0) {
    return (0, 0, w.first, h.first);
  }
  return null;
}

final _number = RegExp(r'[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?');

List<double> _numbers(String s) => [
  for (final m in _number.allMatches(s)) double.parse(m[0]!),
];

_Mat _transform(String? value, List<String> warnings) {
  if (value == null || value.trim().isEmpty) return _Mat.identity;
  var m = _Mat.identity;
  for (final t in RegExp(r'(\w+)\s*\(([^)]*)\)').allMatches(value)) {
    final v = _numbers(t[2]!);
    double at(int i, [double fallback = 0]) => i < v.length ? v[i] : fallback;
    switch (t[1]) {
      case 'matrix' when v.length == 6:
        m = m.then(_Mat(v[0], v[1], v[2], v[3], v[4], v[5]));
      case 'translate':
        m = m.then(_Mat(1, 0, 0, 1, at(0), at(1)));
      case 'scale':
        m = m.then(_Mat(at(0, 1), 0, 0, at(1, at(0, 1)), 0, 0));
      case 'rotate':
        final r = at(0) * math.pi / 180;
        final cos = math.cos(r);
        final sin = math.sin(r);
        final cx = at(1);
        final cy = at(2);
        m = m
            .then(_Mat(1, 0, 0, 1, cx, cy))
            .then(_Mat(cos, sin, -sin, cos, 0, 0))
            .then(_Mat(1, 0, 0, 1, -cx, -cy));
      default:
        warnings.add('Unsupported transform "${t[1]}" ignored.');
    }
  }
  return m;
}

double _strokeWidth(XmlElement e, double inherited) {
  final style = e.getAttribute('style') ?? '';
  final m = RegExp(r'stroke-width\s*:\s*([^;]+)').firstMatch(style);
  final raw = m?[1] ?? e.getAttribute('stroke-width');
  final v = raw == null ? const <double>[] : _numbers(raw);
  return v.isEmpty ? inherited : v.first;
}

void _collect(
  XmlElement e,
  _Mat parent,
  List<_Shape> out,
  List<String> warnings, [
  double inheritedWidth = -1,
]) {
  if (_hidden(e)) return;
  final m = parent.then(_transform(e.getAttribute('transform'), warnings));
  final width = _strokeWidth(e, inheritedWidth);
  double attr(String name) {
    final v = _numbers(e.getAttribute(name) ?? '');
    return v.isEmpty ? 0 : v.first;
  }

  var subpaths = <List<(double, double)>>[];
  switch (e.name.local) {
    case 'g':
      for (final c in e.childElements) {
        _collect(c, m, out, warnings, width);
      }
      return;
    case 'path':
      subpaths = _parsePath(e.getAttribute('d') ?? '', warnings);
    case 'line':
      subpaths = [
        [(attr('x1'), attr('y1')), (attr('x2'), attr('y2'))],
      ];
    case 'polyline' || 'polygon':
      final v = _numbers(e.getAttribute('points') ?? '');
      final pts = [for (var i = 0; i + 1 < v.length; i += 2) (v[i], v[i + 1])];
      if (e.name.local == 'polygon' && pts.isNotEmpty) pts.add(pts.first);
      subpaths = [pts];
    case 'rect':
      final x = attr('x'), y = attr('y'), w = attr('width'), h = attr('height');
      subpaths = [
        [(x, y), (x + w, y), (x + w, y + h), (x, y + h), (x, y)],
      ];
    case 'circle' || 'ellipse':
      final circle = e.name.local == 'circle';
      final rx = circle ? attr('r') : attr('rx');
      final ry = circle ? attr('r') : attr('ry');
      subpaths = [
        [
          for (var i = 0; i <= 48; i++)
            (
              attr('cx') + rx * math.cos(2 * math.pi * i / 48),
              attr('cy') + ry * math.sin(2 * math.pi * i / 48),
            ),
        ],
      ];
    default:
      return;
  }
  // -1 marks "no stroke width given"; the importer substitutes its default.
  final w = width > 0 ? width * m.scale : -1.0;
  for (final sub in subpaths) {
    if (sub.isEmpty) continue;
    out.add(_Shape([for (final (x, y) in sub) m.apply(x, y)], w));
  }
}

/// Flattens SVG path data into polylines (one per subpath).
List<List<(double, double)>> _parsePath(String d, List<String> warnings) {
  final out = <List<(double, double)>>[];
  var cur = <(double, double)>[];
  var i = 0;
  var x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
  double? lastCx, lastCy; // previous control point, for S/T
  var cmd = '';

  void skipSeparators() {
    while (i < d.length && (d[i] == ',' || d[i].trim().isEmpty)) {
      i++;
    }
  }

  double? number() {
    skipSeparators();
    final m = _number.matchAsPrefix(d, i);
    if (m == null) return null;
    i = m.end;
    return double.parse(m[0]!);
  }

  // Arc flags are single digits and may be written without separators.
  double? flag() {
    skipSeparators();
    if (i < d.length && (d[i] == '0' || d[i] == '1')) {
      return d[i++] == '1' ? 1 : 0;
    }
    return null;
  }

  void lineTo(double nx, double ny) {
    if (cur.isEmpty) cur.add((x, y));
    cur.add((nx, ny));
    x = nx;
    y = ny;
  }

  void cubic(double x1, double y1, double x2, double y2, double ex, double ey) {
    final sx = x, sy = y;
    for (var s = 1; s <= 14; s++) {
      final t = s / 14;
      final u = 1 - t;
      lineTo(
        u * u * u * sx +
            3 * u * u * t * x1 +
            3 * u * t * t * x2 +
            t * t * t * ex,
        u * u * u * sy +
            3 * u * u * t * y1 +
            3 * u * t * t * y2 +
            t * t * t * ey,
      );
    }
  }

  void quad(double x1, double y1, double ex, double ey) {
    final sx = x, sy = y;
    for (var s = 1; s <= 10; s++) {
      final t = s / 10;
      final u = 1 - t;
      lineTo(
        u * u * sx + 2 * u * t * x1 + t * t * ex,
        u * u * sy + 2 * u * t * y1 + t * t * ey,
      );
    }
  }

  void arc(
    double rx,
    double ry,
    double rotation,
    bool large,
    bool sweep,
    double ex,
    double ey,
  ) {
    rx = rx.abs();
    ry = ry.abs();
    if (rx == 0 || ry == 0 || (x == ex && y == ey)) {
      lineTo(ex, ey);
      return;
    }
    // SVG implementation notes F.6.5: endpoint → centre parameterization.
    final phi = rotation * math.pi / 180;
    final cosP = math.cos(phi), sinP = math.sin(phi);
    final dx = (x - ex) / 2, dy = (y - ey) / 2;
    final x1 = cosP * dx + sinP * dy;
    final y1 = -sinP * dx + cosP * dy;
    final lambda = x1 * x1 / (rx * rx) + y1 * y1 / (ry * ry);
    if (lambda > 1) {
      rx *= math.sqrt(lambda);
      ry *= math.sqrt(lambda);
    }
    final num = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1;
    final den = rx * rx * y1 * y1 + ry * ry * x1 * x1;
    var coef = den == 0 ? 0.0 : math.sqrt(math.max(0, num / den));
    if (large == sweep) coef = -coef;
    final cxp = coef * rx * y1 / ry;
    final cyp = -coef * ry * x1 / rx;
    final cx = cosP * cxp - sinP * cyp + (x + ex) / 2;
    final cy = sinP * cxp + cosP * cyp + (y + ey) / 2;
    double angle(double ux, double uy, double vx, double vy) {
      final a = math.atan2(ux * vy - uy * vx, ux * vx + uy * vy);
      return a;
    }

    final theta = angle(1, 0, (x1 - cxp) / rx, (y1 - cyp) / ry);
    var delta = angle(
      (x1 - cxp) / rx,
      (y1 - cyp) / ry,
      (-x1 - cxp) / rx,
      (-y1 - cyp) / ry,
    );
    if (!sweep && delta > 0) delta -= 2 * math.pi;
    if (sweep && delta < 0) delta += 2 * math.pi;
    final steps = math.max(4, (delta.abs() / (math.pi / 16)).ceil());
    for (var s = 1; s <= steps; s++) {
      final t = theta + delta * s / steps;
      final px = rx * math.cos(t), py = ry * math.sin(t);
      lineTo(cosP * px - sinP * py + cx, sinP * px + cosP * py + cy);
    }
    x = ex;
    y = ey;
  }

  void flush() {
    if (cur.length > 1) out.add(cur);
    cur = [];
  }

  while (true) {
    skipSeparators();
    if (i >= d.length) break;
    final ch = d[i];
    if (RegExp('[A-Za-z]').hasMatch(ch)) {
      cmd = ch;
      i++;
      if (cmd == 'Z' || cmd == 'z') {
        if (cur.isNotEmpty) lineTo(startX, startY);
        flush();
        x = startX;
        y = startY;
        lastCx = lastCy = null;
        continue;
      }
    } else if (cmd.isEmpty) {
      warnings.add('Path data does not start with a command.');
      break;
    }
    final rel = cmd == cmd.toLowerCase();
    final bx = rel ? x : 0.0, by = rel ? y : 0.0;
    final upper = cmd.toUpperCase();
    List<double>? args(int n) {
      final v = <double>[];
      for (var k = 0; k < n; k++) {
        final value = number();
        if (value == null) return null;
        v.add(value);
      }
      return v;
    }

    var keepControl = false;
    switch (upper) {
      case 'M':
        final v = args(2);
        if (v == null) return out..addAll(cur.length > 1 ? [cur] : []);
        flush();
        x = startX = bx + v[0];
        y = startY = by + v[1];
        // Further coordinate pairs after M are implicit line-tos.
        cmd = rel ? 'l' : 'L';
      case 'L':
        final v = args(2);
        if (v == null) return out..addAll(cur.length > 1 ? [cur] : []);
        lineTo(bx + v[0], by + v[1]);
      case 'H':
        final v = args(1);
        if (v == null) return out..addAll(cur.length > 1 ? [cur] : []);
        lineTo(bx + v[0], y);
      case 'V':
        final v = args(1);
        if (v == null) return out..addAll(cur.length > 1 ? [cur] : []);
        lineTo(x, by + v[0]);
      case 'C':
        final v = args(6);
        if (v == null) return out..addAll(cur.length > 1 ? [cur] : []);
        lastCx = bx + v[2];
        lastCy = by + v[3];
        cubic(bx + v[0], by + v[1], lastCx, lastCy, bx + v[4], by + v[5]);
        keepControl = true;
      case 'S':
        final v = args(4);
        if (v == null) return out..addAll(cur.length > 1 ? [cur] : []);
        final x1 = lastCx == null ? x : 2 * x - lastCx;
        final y1 = lastCy == null ? y : 2 * y - lastCy;
        lastCx = bx + v[0];
        lastCy = by + v[1];
        cubic(x1, y1, lastCx, lastCy, bx + v[2], by + v[3]);
        keepControl = true;
      case 'Q':
        final v = args(4);
        if (v == null) return out..addAll(cur.length > 1 ? [cur] : []);
        lastCx = bx + v[0];
        lastCy = by + v[1];
        quad(lastCx, lastCy, bx + v[2], by + v[3]);
        keepControl = true;
      case 'T':
        final v = args(2);
        if (v == null) return out..addAll(cur.length > 1 ? [cur] : []);
        lastCx = lastCx == null ? x : 2 * x - lastCx;
        lastCy = lastCy == null ? y : 2 * y - lastCy;
        quad(lastCx, lastCy, bx + v[0], by + v[1]);
        keepControl = true;
      case 'A':
        final r = args(3);
        final large = flag();
        final sweep = flag();
        final end = args(2);
        if (r == null || large == null || sweep == null || end == null) {
          return out..addAll(cur.length > 1 ? [cur] : []);
        }
        arc(r[0], r[1], r[2], large == 1, sweep == 1, bx + end[0], by + end[1]);
      default:
        warnings.add('Unsupported path command "$cmd".');
        return out..addAll(cur.length > 1 ? [cur] : []);
    }
    if (!keepControl) lastCx = lastCy = null;
  }
  flush();
  return out;
}
