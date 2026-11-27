import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:lesson_core/lesson_render.dart';

/// A "photo" made without a camera: the lesson's finished drawing on a white
/// sheet lying slightly askew on a brown desk. Returns PNG bytes.
///
/// Used where no file can be read: the on-device integration test. Needs
/// real async (`tester.runAsync` in a widget test).
Future<Uint8List> syntheticPhoto(
  LessonGeometry geometry, {
  double tilt = 0.06,
}) async {
  const width = 1600.0;
  const height = 1200.0;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawRect(
      const ui.Rect.fromLTWH(0, 0, width, height),
      ui.Paint()..color = const ui.Color(0xFF6B4A32),
    )
    ..translate(width / 2, height / 2)
    ..rotate(tilt)
    ..drawRect(
      ui.Rect.fromCenter(center: ui.Offset.zero, width: 1200, height: 850),
      ui.Paint()..color = const ui.Color(0xFFF7F5F0),
    )
    // The drawing: 700×700 in the middle of the sheet.
    ..translate(-350, -350);
  LessonPainter(
    geometry: geometry,
    frame: const LessonFrame.finished(),
    style: const LessonPaintStyle(
      activeColor: ui.Color(0xFF1E1E1E),
      widthScale: 1.2,
    ),
  ).paint(canvas, const ui.Size(700, 700));

  final image = await recorder.endRecording().toImage(
    width.toInt(),
    height.toInt(),
  );
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
}
