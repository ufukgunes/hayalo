import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kalemo/src/ui/live_drawing.dart';
import 'package:lesson_core/lesson_core.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;

/// [jpeg] with an EXIF orientation tag, the way phone cameras store a
/// picture taken while holding the phone sideways (pixels unrotated).
Uint8List withExifOrientation(Uint8List jpeg, int orientation) {
  final exif = <int>[
    0xFF, 0xE1, 0x00, 0x22, // APP1, length 34
    ...'Exif'.codeUnits, 0, 0,
    ...'MM'.codeUnits, 0x00, 0x2A, 0x00, 0x00, 0x00, 0x08, // TIFF header
    0x00, 0x01, // one IFD entry
    0x01, 0x12, 0x00, 0x03, 0x00, 0x00, 0x00, 0x01, // Orientation, SHORT, 1
    0x00, orientation, 0x00, 0x00, // value
    0x00, 0x00, 0x00, 0x00, // no next IFD
  ];
  return Uint8List.fromList([
    ...jpeg.sublist(0, 2),
    ...exif,
    ...jpeg.sublist(2),
  ]);
}

void main() {
  testWidgets('a photo sticker is upright, scaled down and rocks', (
    tester,
  ) async {
    // 2000×1500 stored, but shown a quarter turn clockwise: 1500×2000.
    final stored = cv.Mat.fromScalar(
      1500,
      2000,
      cv.MatType.CV_8UC3,
      cv.Scalar.all(240),
    );
    final photo = withExifOrientation(cv.imencode('.jpg', stored).$2, 6);

    final drawing = (await tester.runAsync(() => loadPhotoSticker(photo)))!;
    addTearDown(drawing.dispose);
    expect((drawing.image.width, drawing.image.height), (750, 1000));
    expect(drawing.preset, AnimPreset.sticker);
    expect(drawing.deformer, isA<StickerDeformer>());
    // Fully opaque: every grid cell is part of the mesh.
    expect(
      drawing.mesh.triangleCount,
      drawing.mesh.columns * drawing.mesh.rows * 2,
    );

    final a = Float32List(drawing.mesh.rest.length);
    final b = Float32List(drawing.mesh.rest.length);
    drawing.deformer
      ..apply(0.3, a)
      ..apply(0.8, b);
    expect(a, isNot(b));
  });
}
