import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_core.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;
import 'package:paper_pipeline/paper_pipeline.dart';

/// A white sheet on a dark desk, 800×600, sheet at (100,60)–(700,540).
cv.Mat desk() {
  final img = cv.Mat.fromScalar(
    600,
    800,
    cv.MatType.CV_8UC3,
    cv.Scalar(60, 80, 110),
  );
  cv.rectangle(
    img,
    cv.Rect(100, 60, 600, 480),
    cv.Scalar.all(245),
    thickness: -1,
  );
  return img;
}

Uint8List jpeg(cv.Mat image) => cv.imencode('.jpg', image).$2;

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
  const photos = '../../test_assets/photos';
  final lesson = decodeLesson(
    File('../../content/lessons/sea/fish_01/lesson.json').readAsStringSync(),
  ).value!;
  final clean = File('$photos/fish_01_marker_clean.jpg').readAsBytesSync();

  test('lesson drawing: regions tier, texture-space alignment, PNG', () {
    final r = processDrawing(clean, lesson: lesson)!;
    expect(r.tier, AnimTier.regions);
    expect(r.paperFound, isTrue);
    expect(r.alignScore, greaterThan(0.6));
    expect(r.paperCorners, hasLength(8));

    final png = cv.imdecode(r.texturePng, cv.IMREAD_UNCHANGED);
    expect(png.channels, 4);
    expect((png.cols, png.rows), (r.width, r.height));

    // The texture covers the drawing, so its centre lands near the centre
    // of the lesson's bounding box and its width spans most of it.
    final t = Affine2.fromList(r.toTemplate!);
    final box = lesson.template.bbox;
    final (cx, cy) = t.apply(r.width / 2, r.height / 2);
    expect(cx, closeTo((box.left + box.right) / 2, 60));
    expect(cy, closeTo((box.top + box.bottom) / 2, 60));
    final (lx, _) = t.apply(0, r.height / 2);
    final (rx, _) = t.apply(r.width.toDouble(), r.height / 2);
    expect((rx - lx).abs(), closeTo(box.width, 120));
  });

  test('free drawing (no lesson): whole-body tier', () {
    final r = processDrawing(clean)!;
    expect(r.tier, AnimTier.wholeBody);
    expect(r.alignScore, isNull);
    expect(r.toTemplate, isNull);
    expect(r.width, lessThan(900)); // cut out, not the whole sheet
  });

  test('a drawing unlike the lesson: whole-body tier', () {
    final img = desk();
    // A tall, thin rocket-like outline: nothing like a fish.
    cv.rectangle(
      img,
      cv.Rect(370, 120, 50, 360),
      cv.Scalar.all(20),
      thickness: 5,
    );
    cv.line(
      img,
      cv.Point(330, 480),
      cv.Point(460, 480),
      cv.Scalar.all(20),
      thickness: 5,
    );
    final r = processDrawing(jpeg(img), lesson: lesson)!;
    expect(r.paperFound, isTrue);
    expect(r.tier, AnimTier.wholeBody, reason: 'iou ${r.alignScore}');
    expect(r.alignScore, lessThan(0.65));
    expect(r.toTemplate, isNull);
    expect(r.height, greaterThan(r.width * 2));
  });

  test('blank sheet: sticker tier with the whole page as texture', () {
    final r = processDrawing(jpeg(desk()), lesson: lesson)!;
    expect(r.tier, AnimTier.sticker);
    expect(r.toTemplate, isNull);
    expect(r.width, 1000);
    expect(r.height, closeTo(800, 15));
  });

  test('corners set by hand replace detection', () {
    final img = desk();
    cv.circle(img, cv.Point(400, 300), 90, cv.Scalar.all(20), thickness: 6);
    final auto = processDrawing(jpeg(img))!;
    // Hand-picked corners: only the middle of the sheet.
    final manual = processDrawing(
      jpeg(img),
      paperCorners: [250, 150, 550, 150, 550, 450, 250, 450],
    )!;
    expect(manual.paperFound, isTrue);
    expect(manual.paperCorners, [250, 150, 550, 150, 550, 450, 250, 450]);
    expect(manual.tier, AnimTier.wholeBody);
    // The same circle fills far more of the smaller "sheet".
    expect(manual.width, greaterThan(auto.width * 1.5));
    expect((auto.photoWidth, auto.photoHeight), (800, 600));
  });

  test('the EXIF orientation of a phone photo is applied', () {
    final img = desk();
    // A wide shape: after a quarter turn it must come out tall.
    cv.ellipse(
      img,
      cv.Point(400, 300),
      cv.Point(160, 70),
      0,
      0,
      360,
      cv.Scalar.all(20),
      thickness: 6,
    );
    final upright = processDrawing(jpeg(img))!;
    expect((upright.photoWidth, upright.photoHeight), (800, 600));
    expect(upright.width, greaterThan(upright.height));

    // Orientation 6: stored sideways, shown rotated 90° clockwise.
    final turned = processDrawing(withExifOrientation(jpeg(img), 6))!;
    expect((turned.photoWidth, turned.photoHeight), (600, 800));
    expect(turned.tier, AnimTier.wholeBody);
    expect(turned.height, greaterThan(turned.width));
  });

  test('bytes that are not an image give null, not an exception', () {
    expect(processDrawing(Uint8List.fromList([1, 2, 3, 4])), isNull);
    expect(processDrawing(Uint8List(0)), isNull);
  });
}
