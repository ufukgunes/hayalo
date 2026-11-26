import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;
import 'package:paper_pipeline/paper_pipeline.dart';

/// End-to-end check of SPEC §5 steps 2–8: photo → texture → mesh → `swim`
/// frames rendered with the real painter. Frames go to `build/swim/<photo>/`;
/// `tools/photo_gen/make_gifs.py` turns them into GIFs for a visual check.
void main() {
  const photosDir = '../../test_assets/photos';
  const lessonDir = '../../content/lessons/sea/fish_01';
  const frames = 24;
  const loopSeconds = 2.0;
  const size = Size(360, 300);

  final lesson = decodeLesson(
    File('$lessonDir/lesson.json').readAsStringSync(),
  ).value!;
  final anim = decodeAnimSpec(
    File('$lessonDir/anim.json').readAsStringSync(),
  ).value!;

  testWidgets('renders swim frames for every photo', (tester) async {
    await tester.runAsync(() async {
      final template = TemplateMask.fromLesson(lesson);
      final photos =
          Directory(photosDir)
              .listSync()
              .whereType<File>()
              .where((f) => f.path.endsWith('.jpg'))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      expect(photos, isNotEmpty);

      for (final photo in photos) {
        final name = photo.uri.pathSegments.last.replaceAll('.jpg', '');
        final r = runPipeline(cv.imread(photo.path), template: template);

        final tex = r.texture;
        final w = tex.cols;
        final h = tex.rows;
        final bgra = tex.data;
        final rgba = Uint8List(w * h * 4);
        final alpha = Uint8List(w * h);
        for (var i = 0; i < w * h; i++) {
          final a = bgra[i * 4 + 3];
          alpha[i] = a;
          // Premultiplied, as dart:ui expects.
          rgba[i * 4] = bgra[i * 4 + 2] * a ~/ 255;
          rgba[i * 4 + 1] = bgra[i * 4 + 1] * a ~/ 255;
          rgba[i * 4 + 2] = bgra[i * 4] * a ~/ 255;
          rgba[i * 4 + 3] = a;
        }
        final decoded = Completer<ui.Image>();
        ui.decodeImageFromPixels(
          rgba,
          w,
          h,
          ui.PixelFormat.rgba8888,
          decoded.complete,
        );
        final image = await decoded.future;

        final mesh = DrawingMesh.fromAlpha(alpha: alpha, width: w, height: h);
        expect(mesh.isEmpty, isFalse, reason: name);

        final bindings = <RegionBinding>[];
        BodyAxis? axis;
        if (r.tier == AnimTier.regions) {
          final toTemplate = Affine2.fromList(r.alignment!.toTemplate)
              .afterTranslate(
                r.textureRect.x.toDouble(),
                r.textureRect.y.toDouble(),
              );
          axis = BodyAxis.fromTemplate(mesh, toTemplate, lesson.template.bbox);
          for (final region in anim.regions) {
            final b = RegionBinding.bind(region, mesh, toTemplate);
            if (b != null) bindings.add(b);
          }
        }
        final swim = SwimDeformer(
          mesh,
          params: anim.params,
          regions: bindings,
          tailHeavy: r.tier == AnimTier.regions,
          axis: axis,
        );

        final dir = Directory('build/swim/$name')..createSync(recursive: true);
        final positions = Float32List(mesh.rest.length);
        for (var f = 0; f < frames; f++) {
          swim.apply(f / frames * loopSeconds, positions);
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder);
          canvas.drawRect(
            Offset.zero & size,
            Paint()
              ..shader = ui.Gradient.linear(
                Offset.zero,
                Offset(0, size.height),
                const [Color(0xFF8FD3F4), Color(0xFF2E86C1)],
              ),
          );
          DrawingPainter(
            image: image,
            mesh: mesh,
            positions: positions,
          ).paint(canvas, size);
          final frame = await recorder.endRecording().toImage(
            size.width.toInt(),
            size.height.toInt(),
          );
          final png = await frame.toByteData(format: ui.ImageByteFormat.png);
          File(
            '${dir.path}/f${f.toString().padLeft(2, '0')}.png',
          ).writeAsBytesSync(png!.buffer.asUint8List());
          frame.dispose();
        }
        File('${dir.path}/info.txt').writeAsStringSync(
          'tier=${r.tier.name} regions=${bindings.length} '
          'triangles=${mesh.triangleCount}\n',
        );
        image.dispose();
      }
    });
  });
}
