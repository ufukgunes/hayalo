import 'dart:math' as math;

import 'package:lesson_core/lesson_core.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;

/// How much of the lesson animation a drawing can carry (SPEC §5 step 9).
enum AnimTier {
  /// Aligned well: preset plus per-region motion (e.g. the tail flaps).
  regions,

  /// Not aligned, but the drawing was isolated: preset on the whole body.
  wholeBody,

  /// Nothing usable was found: gentle sway only.
  sticker,
}

class PipelineConfig {
  const PipelineConfig({
    this.detectSide = 640,
    this.outputSide = 1000,
    this.regionsIouThreshold = 0.65,
    this.minInkRatio = 0.004,
    this.maxInkRatio = 0.85,
    this.normalizeLight = true,
  });

  /// Long side (px) the photo is shrunk to for paper detection.
  final int detectSide;

  /// Long side (px) of the rectified paper image.
  final int outputSide;

  /// Minimum template IoU for [AnimTier.regions].
  ///
  /// Any filled blob stretched onto the template's box already overlaps it
  /// by about 0.6 (a fish aligned back to front scores 0.57–0.6 on the test
  /// set), so the threshold has to sit above that; correctly aligned test
  /// drawings score 0.70–0.95. Tuned on synthetic photos only.
  final double regionsIouThreshold;

  /// Drawing mask area / paper area outside this range means extraction
  /// failed (blank page, or the threshold swallowed the page).
  final double minInkRatio;
  final double maxInkRatio;

  /// Flatten shadows and dim light so the paper inside the drawing is white.
  final bool normalizeLight;
}

/// Lesson silhouette rasterized on the 1000×1000 canvas, built with the same
/// fill procedure as the child's mask so both are comparable.
class TemplateMask {
  TemplateMask._(this.mask, this.bbox, this.area, this.angle);

  factory TemplateMask.fromLesson(Lesson lesson) {
    final size = kCanvasSize.toInt();
    final ink = cv.Mat.zeros(size, size, cv.MatType.CV_8UC1);
    for (final step in lesson.steps) {
      for (final stroke in step.strokes) {
        if (stroke.isGuide) continue;
        final pts = cv.VecPoint.fromList([
          for (final p in stroke.points) cv.Point(p.x.round(), p.y.round()),
        ]);
        cv.polylines(
          ink,
          cv.VecVecPoint.fromVecPoint(pts),
          false,
          cv.Scalar.all(255),
          thickness: math.max(2, stroke.width.round()),
        );
      }
    }
    final filled = _fillOutline(ink, minArea: 200);
    final mask = filled.mask;
    final rect = filled.mainRect ?? cv.Rect(0, 0, size, size);
    return TemplateMask._(
      mask,
      rect,
      cv.countNonZero(mask),
      _principalAngle(mask),
    );
  }

  final cv.Mat mask;
  final cv.Rect bbox;
  final int area;

  /// Principal axis orientation in radians.
  final double angle;
}

class PipelineResult {
  PipelineResult({
    required this.paperFound,
    required this.paperMethod,
    required this.paperCorners,
    required this.homography,
    required this.rectified,
    required this.mask,
    required this.texture,
    required this.textureRect,
    required this.inkRatio,
    required this.fillMethod,
    required this.rulingRemoved,
    required this.alignment,
    required this.tier,
    required this.timingsMs,
  });

  final bool paperFound;

  /// `canny`, `bright`, `brightRect` or `none`.
  final String paperMethod;

  /// TL, TR, BR, BL in source photo pixels.
  final List<cv.Point2f> paperCorners;

  /// 3×3 source photo → rectified paper transform.
  final cv.Mat homography;

  /// Paper, perspective-corrected (and light-normalized), BGR.
  final cv.Mat rectified;

  /// Filled drawing mask on [rectified], 8-bit.
  final cv.Mat mask;

  /// Drawing cut out of the paper, BGRA, cropped to [textureRect].
  final cv.Mat texture;
  final cv.Rect textureRect;

  final double inkRatio;

  /// `close9`, `close21`, `close41`, `hull` or `none`.
  final String fillMethod;
  final bool rulingRemoved;
  final Alignment? alignment;
  final AnimTier tier;
  final Map<String, int> timingsMs;
}

/// How the child's mask maps onto the lesson template.
class Alignment {
  const Alignment({
    required this.method,
    required this.iou,
    required this.toTemplate,
    required this.candidates,
  });

  /// Winning candidate name.
  final String method;
  final double iou;

  /// 2×3 affine, rectified paper px → 0–1000 lesson canvas. Row-major.
  final List<double> toTemplate;

  /// IoU of every candidate tried, for threshold tuning.
  final Map<String, double> candidates;
}

/// Runs SPEC §5 steps 2–6 on a decoded BGR [photo]. Never throws for a bad
/// photo: the worst outcome is [AnimTier.sticker].
PipelineResult runPipeline(
  cv.Mat photo, {
  TemplateMask? template,
  PipelineConfig config = const PipelineConfig(),
  List<cv.Point2f>? paperCorners,
}) {
  final timings = <String, int>{};
  final sw = Stopwatch()..start();
  void lap(String name) {
    timings[name] = sw.elapsedMilliseconds;
    sw
      ..reset()
      ..start();
  }

  // Corners set by hand (TL, TR, BR, BL) replace detection.
  final paper = paperCorners != null && paperCorners.length == 4
      ? _Paper(paperCorners, 'manual')
      : _detectPaper(photo, config.detectSide);
  lap('detect');

  final rect = _rectify(photo, paper.corners, config.outputSide);
  var rectified = rect.image;
  lap('rectify');

  final ink = _extractInk(rectified);
  lap('ink');

  final filled = _fillOutline(
    ink.mask,
    minArea: (rectified.rows * rectified.cols * 0.0004).round(),
    shaveThin: ink.rulingRemoved,
  );
  final total = rectified.rows * rectified.cols;
  final inkRatio = cv.countNonZero(filled.mask) / total;
  lap('fill');

  if (config.normalizeLight) {
    rectified = _normalizeLight(rectified, filled.allInk);
    lap('light');
  }

  final healthy =
      filled.mainRect != null &&
      inkRatio >= config.minInkRatio &&
      inkRatio <= config.maxInkRatio;

  Alignment? alignment;
  if (healthy && template != null) {
    alignment = _align(filled, template);
    lap('align');
  }

  final AnimTier tier;
  if (!healthy) {
    tier = AnimTier.sticker;
  } else if (alignment != null && alignment.iou >= config.regionsIouThreshold) {
    tier = AnimTier.regions;
  } else {
    tier = AnimTier.wholeBody;
  }

  // An unusable mask still yields a texture: the whole page as a sticker.
  final cutRect = healthy
      ? _pad(filled.mainRect!, 6, rectified.cols, rectified.rows)
      : cv.Rect(0, 0, rectified.cols, rectified.rows);
  final cutMask = healthy
      ? filled.mask
      : cv.Mat.fromScalar(
          rectified.rows,
          rectified.cols,
          cv.MatType.CV_8UC1,
          cv.Scalar.all(255),
        );
  final texture = _cutTexture(rectified, cutMask, cutRect);
  lap('texture');

  return PipelineResult(
    paperFound: paper.found,
    paperMethod: paper.method,
    paperCorners: paper.corners,
    homography: rect.homography,
    rectified: rectified,
    mask: filled.mask,
    texture: texture,
    textureRect: cutRect,
    inkRatio: inkRatio,
    fillMethod: filled.method,
    rulingRemoved: ink.rulingRemoved,
    alignment: alignment,
    tier: tier,
    timingsMs: timings,
  );
}

// ------------------------------------------------------------ paper (2) ---

class _Paper {
  _Paper(this.corners, this.method) : found = method != 'none';

  final List<cv.Point2f> corners;
  final String method;
  final bool found;
}

_Paper _detectPaper(cv.Mat photo, int detectSide) {
  final scale = detectSide / math.max(photo.cols, photo.rows);
  final small = cv.resize(photo, (
    (photo.cols * scale).round(),
    (photo.rows * scale).round(),
  ), interpolation: cv.INTER_AREA);
  final gray = cv.gaussianBlur(cv.cvtColor(small, cv.COLOR_BGR2GRAY), (
    5,
    5,
  ), 0);
  final area = small.rows * small.cols;
  final k3 = cv.getStructuringElement(cv.MORPH_RECT, (3, 3));

  // Candidates from edges and from brightness; the sheet is the one that is
  // large, bright and evenly coloured (a patterned tablecloth is not).
  final edges = cv.dilate(cv.canny(gray, 40, 120), k3, iterations: 2);
  final (_, bin) = cv.threshold(
    gray,
    0,
    255,
    cv.THRESH_BINARY | cv.THRESH_OTSU,
  );
  final bright = cv.morphologyEx(
    bin,
    cv.MORPH_CLOSE,
    cv.getStructuringElement(cv.MORPH_RECT, (7, 7)),
  );

  List<(double, double)>? quad;
  var method = 'none';
  var bestScore = 0.0;
  for (final (name, binary) in [('canny', edges), ('bright', bright)]) {
    for (final q in _quads(binary, area)) {
      final score = _paperScore(gray, q);
      if (score > bestScore) {
        bestScore = score;
        quad = q;
        method = name;
      }
    }
  }

  // Nothing quadrilateral: bounding rotated rectangle of the bright blob.
  if (quad == null) {
    final (contours, _) = cv.findContours(
      bright,
      cv.RETR_EXTERNAL,
      cv.CHAIN_APPROX_SIMPLE,
    );
    cv.VecPoint? best;
    var bestArea = area * 0.12;
    for (final c in contours) {
      final a = cv.contourArea(c);
      if (a > bestArea && a < area * 0.97) {
        bestArea = a;
        best = c;
      }
    }
    if (best != null) {
      final box = cv.minAreaRect(best).points;
      quad = [for (final p in box) (p.x.toDouble(), p.y.toDouble())];
      method = 'brightRect';
    }
  }

  if (quad == null) {
    final w = photo.cols.toDouble();
    final h = photo.rows.toDouble();
    return _Paper([
      cv.Point2f(0, 0),
      cv.Point2f(w, 0),
      cv.Point2f(w, h),
      cv.Point2f(0, h),
    ], 'none');
  }
  return _Paper([
    for (final (x, y) in _orderCorners(quad)) cv.Point2f(x / scale, y / scale),
  ], method);
}

/// Convex quadrilaterals of plausible sheet size found in [binary].
List<List<(double, double)>> _quads(cv.Mat binary, int imageArea) {
  final (contours, _) = cv.findContours(
    binary,
    cv.RETR_LIST,
    cv.CHAIN_APPROX_SIMPLE,
  );
  final out = <List<(double, double)>>[];
  for (final c in contours) {
    final a = cv.contourArea(c);
    if (a <= imageArea * 0.1 || a > imageArea * 0.97) continue;
    final approx = cv.approxPolyDP(c, 0.02 * cv.arcLength(c, true), true);
    if (approx.length != 4 || !cv.isContourConvex(approx)) continue;
    out.add([for (final p in approx) (p.x.toDouble(), p.y.toDouble())]);
  }
  return out;
}

/// Higher for quads that look like a sheet of paper: big, bright and flat.
double _paperScore(cv.Mat gray, List<(double, double)> quad) {
  final inside = cv.Mat.zeros(gray.rows, gray.cols, cv.MatType.CV_8UC1);
  cv.fillPoly(
    inside,
    cv.VecVecPoint.fromList([
      [for (final (x, y) in quad) cv.Point(x.round(), y.round())],
    ]),
    cv.Scalar.all(255),
  );
  final pixels = cv.countNonZero(inside);
  if (pixels == 0) return 0;
  final (mean, std) = cv.meanStdDev(gray, mask: inside);
  final areaFrac = pixels / (gray.rows * gray.cols);
  final flatness = (1 - std.val1 / 70).clamp(0.05, 1.0);
  return math.sqrt(areaFrac) * (mean.val1 / 255) * flatness;
}

/// Orders four corners clockwise starting at the top-left one.
List<(double, double)> _orderCorners(List<(double, double)> pts) {
  final cx = pts.fold<double>(0, (s, p) => s + p.$1) / 4;
  final cy = pts.fold<double>(0, (s, p) => s + p.$2) / 4;
  final sorted = [...pts]
    ..sort(
      (a, b) => math
          .atan2(a.$2 - cy, a.$1 - cx)
          .compareTo(math.atan2(b.$2 - cy, b.$1 - cx)),
    );
  var start = 0;
  for (var i = 1; i < 4; i++) {
    if (sorted[i].$1 + sorted[i].$2 < sorted[start].$1 + sorted[start].$2) {
      start = i;
    }
  }
  return [for (var i = 0; i < 4; i++) sorted[(start + i) % 4]];
}

// ---------------------------------------------------------- rectify (3) ---

/// Warps the sheet to a rectangle that keeps the paper's own aspect ratio
/// (a forced square would squash the drawing).
({cv.Mat image, cv.Mat homography}) _rectify(
  cv.Mat photo,
  List<cv.Point2f> c,
  int outputSide,
) {
  double dist(cv.Point2f a, cv.Point2f b) =>
      math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));
  final w = (dist(c[0], c[1]) + dist(c[3], c[2])) / 2;
  final h = (dist(c[0], c[3]) + dist(c[1], c[2])) / 2;
  final k = outputSide / math.max(w, h);
  final outW = math.max(8, (w * k).round());
  final outH = math.max(8, (h * k).round());
  final m = cv.getPerspectiveTransform2f(
    cv.VecPoint2f.fromList(c),
    cv.VecPoint2f.fromList([
      cv.Point2f(0, 0),
      cv.Point2f(outW.toDouble(), 0),
      cv.Point2f(outW.toDouble(), outH.toDouble()),
      cv.Point2f(0, outH.toDouble()),
    ]),
  );
  final image = cv.warpPerspective(
    photo,
    m,
    (outW, outH),
    flags: cv.INTER_AREA,
    borderMode: cv.BORDER_REPLICATE,
  );
  return (image: image, homography: m);
}

// -------------------------------------------------------------- ink (4) ---

({cv.Mat mask, bool rulingRemoved}) _extractInk(cv.Mat paper) {
  final side = math.max(paper.cols, paper.rows);
  final gray = cv.gaussianBlur(cv.cvtColor(paper, cv.COLOR_BGR2GRAY), (
    3,
    3,
  ), 0);
  // Lines darker than their neighbourhood: robust to shadows and dim light.
  final dark = cv.adaptiveThreshold(
    gray,
    255,
    cv.ADAPTIVE_THRESH_GAUSSIAN_C,
    cv.THRESH_BINARY_INV,
    41,
    9,
  );
  // Coloured-in areas: clearly more saturated than the (tinted) paper.
  final sat = cv.split(cv.cvtColor(paper, cv.COLOR_BGR2HSV))[1];
  final (_, satMaskRaw) = cv.threshold(
    sat,
    math.min(250, cv.mean(sat).val1 + 38),
    255,
    cv.THRESH_BINARY,
  );
  final satMask = cv.morphologyEx(
    satMaskRaw,
    cv.MORPH_OPEN,
    cv.getStructuringElement(cv.MORPH_ELLIPSE, (5, 5)),
  );
  var ink = cv.bitwiseOR(dark, satMask);

  // Sheet edges and the desk peeking in are not ink.
  final margin = (side * 0.02).round();
  final inner = cv.Mat.zeros(paper.rows, paper.cols, cv.MatType.CV_8UC1);
  cv.rectangle(
    inner,
    cv.Rect(margin, margin, paper.cols - 2 * margin, paper.rows - 2 * margin),
    cv.Scalar.all(255),
    thickness: -1,
  );
  ink = cv.bitwiseAND(ink, inner);

  // Notebook ruling: long, perfectly straight axis-aligned runs.
  // Only thin strokes can be ruling; coloured-in areas are solid blobs that
  // would otherwise look like very long runs.
  final run = (side * 0.1).round();
  final solid = cv.dilate(
    cv.morphologyEx(
      ink,
      cv.MORPH_OPEN,
      cv.getStructuringElement(cv.MORPH_RECT, (7, 7)),
    ),
    cv.getStructuringElement(cv.MORPH_RECT, (9, 9)),
  );
  final thin = cv.bitwiseAND(ink, cv.bitwiseNOT(solid));
  final thickV = cv.dilate(
    thin,
    cv.getStructuringElement(cv.MORPH_RECT, (1, 3)),
  );
  final thickH = cv.dilate(
    thin,
    cv.getStructuringElement(cv.MORPH_RECT, (3, 1)),
  );
  final lines = cv.bitwiseOR(
    cv.morphologyEx(
      thickV,
      cv.MORPH_OPEN,
      cv.getStructuringElement(cv.MORPH_RECT, (run, 1)),
    ),
    cv.morphologyEx(
      thickH,
      cv.MORPH_OPEN,
      cv.getStructuringElement(cv.MORPH_RECT, (1, run)),
    ),
  );
  final ruled = cv.countNonZero(lines) / (paper.rows * paper.cols) > 0.006;
  if (ruled) {
    final fat = cv.dilate(
      lines,
      cv.getStructuringElement(cv.MORPH_RECT, (3, 3)),
    );
    ink = cv.bitwiseAND(ink, cv.bitwiseNOT(fat));
  }
  return (mask: ink, rulingRemoved: ruled);
}

class _Filled {
  _Filled(this.mask, this.allInk, this.method, this.mainRect, this.mainContour);

  /// Main drawing, filled.
  final cv.Mat mask;

  /// Every filled blob (main drawing + decorations), for light estimation.
  final cv.Mat allInk;
  final String method;
  final cv.Rect? mainRect;
  final List<(double, double)> mainContour;
}

/// Turns line art into a solid silhouette: bridge small gaps, then fill the
/// outer contour so colours and paper inside the outline are kept. Gaps too
/// wide to bridge fall back to the convex hull.
///
/// [shaveThin] removes hair-thin protrusions (ruling stubs left on notebook
/// paper) from the result.
_Filled _fillOutline(
  cv.Mat ink, {
  required int minArea,
  bool shaveThin = false,
}) {
  final white = cv.Scalar.all(255);
  cv.Mat? bestAll;
  cv.Mat? bestMain;
  cv.Rect? bestRect;
  var bestContour = <(double, double)>[];
  var bestMethod = 'none';

  for (final k in const [9, 21, 41]) {
    final closed = cv.morphologyEx(
      ink,
      cv.MORPH_CLOSE,
      cv.getStructuringElement(cv.MORPH_ELLIPSE, (k, k)),
    );
    final (contours, _) = cv.findContours(
      closed,
      cv.RETR_EXTERNAL,
      cv.CHAIN_APPROX_SIMPLE,
    );
    var mainIndex = -1;
    var mainArea = 0.0;
    final kept = <int>[];
    for (var i = 0; i < contours.length; i++) {
      final a = cv.contourArea(contours[i]);
      if (a < minArea) continue;
      kept.add(i);
      if (a > mainArea) {
        mainArea = a;
        mainIndex = i;
      }
    }
    if (mainIndex < 0) continue;

    final main = contours[mainIndex];
    final hull = cv.VecPoint.fromMat(cv.convexHull(main));
    final solidity = mainArea / math.max(1, cv.contourArea(hull));
    final isLast = k == 41;

    final all = cv.Mat.zeros(ink.rows, ink.cols, cv.MatType.CV_8UC1);
    for (final i in kept) {
      cv.drawContours(all, contours, i, white, thickness: -1);
    }
    final mainMask = cv.Mat.zeros(ink.rows, ink.cols, cv.MatType.CV_8UC1);
    final rect = _pad(cv.boundingRect(main), 0, ink.cols, ink.rows);
    if (solidity < 0.55 && isLast) {
      // Outline never closed: animate the hull so the drawing still moves.
      cv.fillPoly(mainMask, cv.VecVecPoint.fromVecPoint(hull), white);
      bestMethod = 'hull';
    } else {
      cv.drawContours(mainMask, contours, mainIndex, white, thickness: -1);
      // Parts drawn apart from the body (a fin, a detached tail) belong to it
      // only when they lie entirely within the main drawing's box. A second
      // drawing next to it sticks out and is left alone.
      final box = _pad(rect, (rect.width * 0.04).round(), ink.cols, ink.rows);
      for (final i in kept) {
        if (i == mainIndex) continue;
        final r = cv.boundingRect(contours[i]);
        if (r.x >= box.x &&
            r.y >= box.y &&
            r.x + r.width <= box.x + box.width &&
            r.y + r.height <= box.y + box.height) {
          cv.drawContours(mainMask, contours, i, white, thickness: -1);
        }
      }
      bestMethod = 'close$k';
    }
    bestAll = all;
    bestMain = mainMask;
    bestContour = [for (final p in main) (p.x.toDouble(), p.y.toDouble())];
    bestRect = _nonZeroRect(mainMask) ?? rect;
    if (solidity >= 0.55) break;
  }

  if (shaveThin && bestMain != null) {
    bestMain = cv.morphologyEx(
      bestMain,
      cv.MORPH_OPEN,
      cv.getStructuringElement(cv.MORPH_ELLIPSE, (9, 9)),
    );
    bestRect = _nonZeroRect(bestMain) ?? bestRect;
  }

  final empty = cv.Mat.zeros(ink.rows, ink.cols, cv.MatType.CV_8UC1);
  return _Filled(
    bestMain ?? empty,
    bestAll ?? empty,
    bestMethod,
    bestRect,
    bestContour,
  );
}

cv.Rect? _nonZeroRect(cv.Mat mask) {
  final (contours, _) = cv.findContours(
    mask,
    cv.RETR_EXTERNAL,
    cv.CHAIN_APPROX_SIMPLE,
  );
  if (contours.isEmpty) return null;
  var l = 1 << 30, t = 1 << 30, r = 0, b = 0;
  for (final c in contours) {
    final q = cv.boundingRect(c);
    l = math.min(l, q.x);
    t = math.min(t, q.y);
    r = math.max(r, q.x + q.width);
    b = math.max(b, q.y + q.height);
  }
  return cv.Rect(l, t, r - l, b - t);
}

cv.Rect _pad(cv.Rect r, int pad, int maxW, int maxH) {
  final l = math.max(0, r.x - pad);
  final t = math.max(0, r.y - pad);
  final right = math.min(maxW, r.x + r.width + pad);
  final bottom = math.min(maxH, r.y + r.height + pad);
  return cv.Rect(l, t, right - l, bottom - t);
}

// ------------------------------------------------------------ light (6) ---

/// Divides out the illumination estimated from bare paper, so shadows and
/// dim, tinted light do not end up baked into the animated character.
cv.Mat _normalizeLight(cv.Mat paper, cv.Mat allInk) {
  const shrink = 8;
  final sw = math.max(8, paper.cols ~/ shrink);
  final sh = math.max(8, paper.rows ~/ shrink);
  final inkFat = cv.dilate(
    allInk,
    cv.getStructuringElement(cv.MORPH_ELLIPSE, (9, 9)),
  );
  final bare = cv
      .resize(cv.bitwiseNOT(inkFat), (sw, sh), interpolation: cv.INTER_AREA)
      .convertTo(cv.MatType.CV_32FC1, alpha: 1 / 255);
  final small = cv
      .resize(paper, (sw, sh), interpolation: cv.INTER_AREA)
      .convertTo(cv.MatType.CV_32FC3);
  final sigma = sw * 0.08;
  // Weighted blur: only bare-paper pixels vote for the local paper colour.
  final weight = cv
      .gaussianBlur(bare, (0, 0), sigma)
      .convertTo(cv.MatType.CV_32FC1, beta: 1e-3);
  final channels = cv.split(small);
  final bg = cv.VecMat.fromList([
    for (final c in channels)
      cv.divide(cv.gaussianBlur(cv.multiply(c, bare), (0, 0), sigma), weight),
  ]);
  final light = cv.resize(cv.merge(bg), (
    paper.cols,
    paper.rows,
  ), interpolation: cv.INTER_LINEAR);
  return cv.divide(
    paper.convertTo(cv.MatType.CV_32FC3),
    light,
    scale: 245,
    dtype: cv.MatType.CV_8UC3.value,
  );
}

// ------------------------------------------------------------ align (5) ---

double _principalAngle(cv.Mat mask) {
  final m = cv.moments(mask, binaryImage: true);
  return 0.5 * math.atan2(2 * m.mu11, m.mu20 - m.mu02);
}

/// Fits the child's mask onto the template. Tries, and keeps the best IoU of:
/// - `similarity`: uniform scale + translation (bbox to bbox);
/// - `stretch`: independent x/y scale, forgiving wrong proportions;
/// - `rotated`: principal-axis rotation first, then `stretch`.
/// Largest x/y scale ratio the `stretch` and `rotated` candidates may use.
const double _maxStretch = 2;

Alignment _align(_Filled filled, TemplateMask template) {
  final r = filled.mainRect!;
  final t = template.bbox;
  final size = template.mask.cols;

  List<double> fit(
    double l,
    double top,
    double w,
    double h, {
    required bool uniform,
  }) {
    var sx = t.width / math.max(1, w);
    var sy = t.height / math.max(1, h);
    if (uniform) {
      sx = sy = (sx + sy) / 2;
    } else {
      // A child draws a fish too long or too tall, not five times so: a
      // drawing that needs more stretch than this is something else.
      final mean = math.sqrt(sx * sy);
      final limit = math.sqrt(_maxStretch);
      sx = sx.clamp(mean / limit, mean * limit);
      sy = sy.clamp(mean / limit, mean * limit);
    }
    final tx = t.x + t.width / 2 - sx * (l + w / 2);
    final ty = t.y + t.height / 2 - sy * (top + h / 2);
    return [sx, 0, tx, 0, sy, ty];
  }

  double iou(List<double> a) {
    final warped = cv.warpAffine(
      filled.mask,
      cv.Mat.fromList(2, 3, cv.MatType.CV_64FC1, a),
      (size, size),
      flags: cv.INTER_NEAREST,
    );
    final inter = cv.countNonZero(cv.bitwiseAND(warped, template.mask));
    final union = cv.countNonZero(cv.bitwiseOR(warped, template.mask));
    return union == 0 ? 0 : inter / union;
  }

  final x = r.x.toDouble();
  final y = r.y.toDouble();
  final w = r.width.toDouble();
  final h = r.height.toDouble();
  final candidates = <String, List<double>>{
    'similarity': fit(x, y, w, h, uniform: true),
    'stretch': fit(x, y, w, h, uniform: false),
  };

  // Rotate about the mask centroid so principal axes agree, then stretch.
  final m = cv.moments(filled.mask, binaryImage: true);
  if (m.m00 > 0 && filled.mainContour.isNotEmpty) {
    final cx = m.m10 / m.m00;
    final cy = m.m01 / m.m00;
    final base = template.angle - _principalAngle(filled.mask);
    for (final (name, d) in [
      ('rotated', base),
      ('rotated180', base + math.pi),
    ]) {
      if (name == 'rotated' && d.abs() < 0.14) continue; // < 8°: no gain
      final c = math.cos(d);
      final s = math.sin(d);
      // p' = R (p - centroid) + centroid
      final rot = [c, -s, cx - c * cx + s * cy, s, c, cy - s * cx - c * cy];
      var l = double.infinity, top = double.infinity;
      var right = -double.infinity, bottom = -double.infinity;
      for (final (px, py) in filled.mainContour) {
        final qx = rot[0] * px + rot[1] * py + rot[2];
        final qy = rot[3] * px + rot[4] * py + rot[5];
        l = math.min(l, qx);
        right = math.max(right, qx);
        top = math.min(top, qy);
        bottom = math.max(bottom, qy);
      }
      final f = fit(l, top, right - l, bottom - top, uniform: false);
      // Compose fit ∘ rot (fit is diagonal + translation).
      candidates[name] = [
        f[0] * rot[0],
        f[0] * rot[1],
        f[0] * rot[2] + f[2],
        f[4] * rot[3],
        f[4] * rot[4],
        f[4] * rot[5] + f[5],
      ];
    }
  }

  final scores = {for (final e in candidates.entries) e.key: iou(e.value)};
  var best = 'similarity';
  for (final e in scores.entries) {
    // Prefer the simpler transform unless a richer one is clearly better.
    if (e.value > scores[best]! + 0.02) best = e.key;
  }
  return Alignment(
    method: best,
    iou: scores[best]!,
    toTemplate: candidates[best]!,
    candidates: scores,
  );
}

// ---------------------------------------------------------- texture (6) ---

cv.Mat _cutTexture(cv.Mat paper, cv.Mat mask, cv.Rect rect) {
  // Grow slightly so the outline stroke is not shaved, then feather.
  final grown = cv.dilate(
    mask,
    cv.getStructuringElement(cv.MORPH_ELLIPSE, (5, 5)),
  );
  final alpha = cv.gaussianBlur(grown, (3, 3), 0);
  final bgr = cv.split(paper.region(rect));
  return cv.merge(
    cv.VecMat.fromList([bgr[0], bgr[1], bgr[2], alpha.region(rect)]),
  );
}
