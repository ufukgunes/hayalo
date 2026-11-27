import 'dart:typed_data';

import 'package:lesson_core/lesson_core.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;

import 'pipeline.dart';

/// Everything the app keeps from one photographed drawing. Holds only plain
/// data, so it can be returned from a background isolate.
class ProcessedDrawing {
  const ProcessedDrawing({
    required this.texturePng,
    required this.width,
    required this.height,
    required this.tier,
    required this.paperFound,
    required this.paperCorners,
    required this.photoWidth,
    required this.photoHeight,
    required this.timingsMs,
    this.alignScore,
    this.toTemplate,
  });

  /// The drawing cut out of the paper: PNG with transparency.
  final Uint8List texturePng;
  final int width;
  final int height;
  final AnimTier tier;

  /// `false` when no sheet was detected and the whole photo was used; the
  /// corners can then be set by hand and the photo processed again.
  final bool paperFound;

  /// TL, TR, BR, BL as `x0, y0, x1, y1, …` in photo pixels.
  final List<double> paperCorners;
  final int photoWidth;
  final int photoHeight;

  /// Template IoU; `null` without a lesson or a usable mask.
  final double? alignScore;

  /// 2×3 affine, **texture pixels** → 0–1000 lesson canvas (row-major).
  /// Only set for [AnimTier.regions].
  final List<double>? toTemplate;

  final Map<String, int> timingsMs;
}

/// Runs the whole of SPEC §5 steps 2–6 on an encoded photo (JPEG/PNG bytes).
///
/// [lesson] is the lesson that was drawn, or `null` for a free drawing.
/// [paperCorners] (TL, TR, BR, BL as eight numbers, photo pixels) replaces
/// paper detection. Returns `null` only when the bytes are not an image.
ProcessedDrawing? processDrawing(
  Uint8List photo, {
  Lesson? lesson,
  List<double>? paperCorners,
  PipelineConfig config = const PipelineConfig(),
}) {
  final sw = Stopwatch()..start();
  if (photo.isEmpty) return null;
  final cv.Mat image;
  try {
    // IMREAD_COLOR applies the EXIF orientation phones write.
    image = cv.imdecode(photo, cv.IMREAD_COLOR);
  } on cv.CvException {
    return null;
  }
  if (image.isEmpty) return null;
  final decodeMs = sw.elapsedMilliseconds;

  final r = runPipeline(
    image,
    template: lesson == null ? null : TemplateMask.fromLesson(lesson),
    config: config,
    paperCorners: paperCorners == null || paperCorners.length != 8
        ? null
        : [
            for (var i = 0; i < 8; i += 2)
              cv.Point2f(paperCorners[i], paperCorners[i + 1]),
          ],
  );

  sw
    ..reset()
    ..start();
  final (ok, png) = cv.imencode('.png', r.texture);
  if (!ok) return null;

  final alignment = r.alignment;
  return ProcessedDrawing(
    texturePng: png,
    width: r.texture.cols,
    height: r.texture.rows,
    tier: r.tier,
    paperFound: r.paperFound,
    paperCorners: [
      for (final c in r.paperCorners) ...[c.x, c.y],
    ],
    photoWidth: image.cols,
    photoHeight: image.rows,
    alignScore: alignment?.iou,
    toTemplate: r.tier == AnimTier.regions
        ? Affine2.fromList(alignment!.toTemplate)
              .afterTranslate(
                r.textureRect.x.toDouble(),
                r.textureRect.y.toDouble(),
              )
              .toList()
        : null,
    timingsMs: {
      'decode': decodeMs,
      ...r.timingsMs,
      'encode': sw.elapsedMilliseconds,
    },
  );
}
