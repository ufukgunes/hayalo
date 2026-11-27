import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:lesson_core/lesson_core.dart';
import 'package:paper_pipeline/paper_pipeline.dart';

/// [DrawingProcessor] that runs the OpenCV pipeline on a background isolate,
/// so the "coming alive" screen keeps animating. Never throws: the child
/// still gets the plain photo. The reason is logged in debug builds, because
/// a silent failure here (e.g. the native library missing from the build)
/// looks like a working app.
Future<ProcessedDrawing?> processInBackground(
  Uint8List photo, {
  Lesson? lesson,
  List<double>? paperCorners,
}) async {
  try {
    return await Isolate.run(
      () => processDrawing(photo, lesson: lesson, paperCorners: paperCorners),
    );
  } on Object catch (error, stack) {
    debugPrint('pipeline failed: $error\n$stack');
    return null;
  }
}
