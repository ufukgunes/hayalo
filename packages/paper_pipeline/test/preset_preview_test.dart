import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:paper_pipeline/paper_pipeline.dart';

/// Renders one film strip per preset (`build/presets/<preset>.png`, eight
/// frames of a 2 s loop) from a processed photo, for a visual check of the
/// motion. Also proves the PNG texture → mesh → deformer → painter chain the
/// mobile app uses.
void main() {
  const frames = 8;
  const cell = Size(220, 220);
  final lesson = decodeLesson(
    File('../../content/lessons/sea/fish_01/lesson.json').readAsStringSync(),
  ).value!;
  final anim = decodeAnimSpec(
    File('../../content/lessons/sea/fish_01/anim.json').readAsStringSync(),
  ).value!;

  testWidgets('film strips for swim, hop, wiggle and sticker', (tester) async {
    await tester.runAsync(() async {
      final drawing = processDrawing(
        File(
          '../../test_assets/photos/fish_03_crayon_fill.jpg',
        ).readAsBytesSync(),
        lesson: lesson,
      )!;
      expect(drawing.tier, AnimTier.regions);

      final codec = await ui.instantiateImageCodec(drawing.texturePng);
      final image = (await codec.getNextFrame()).image;
      final rgba = (await image.toByteData())!.buffer.asUint8List();
      final alpha = Uint8List(image.width * image.height);
      for (var i = 0; i < alpha.length; i++) {
        alpha[i] = rgba[i * 4 + 3];
      }
      final mesh = DrawingMesh.fromAlpha(
        alpha: alpha,
        width: image.width,
        height: image.height,
      );
      expect((image.width, image.height), (drawing.width, drawing.height));
      expect(mesh.isEmpty, isFalse);

      final dir = Directory('build/presets')..createSync(recursive: true);
      for (final preset in [
        AnimPreset.swim,
        AnimPreset.hop,
        AnimPreset.wiggle,
        AnimPreset.walk,
        AnimPreset.fly,
        AnimPreset.sticker,
      ]) {
        final deformer = buildDeformer(
          mesh: mesh,
          preset: preset,
          params: anim.params,
          regions: anim.regions,
          toTemplate: Affine2.fromList(drawing.toTemplate!),
          templateBox: lesson.template.bbox,
        );
        final positions = Float32List(mesh.rest.length);
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawRect(
          Offset.zero & Size(cell.width * frames, cell.height),
          Paint()..color = const Color(0xFF8ECAE6),
        );
        for (var f = 0; f < frames; f++) {
          deformer.apply(f / frames * kAnimLoopSeconds, positions);
          canvas
            ..save()
            ..translate(f * cell.width, 0);
          DrawingPainter(
            image: image,
            mesh: mesh,
            positions: positions,
            padding: 0.22,
          ).paint(canvas, cell);
          canvas.restore();
        }
        final strip = await recorder.endRecording().toImage(
          (cell.width * frames).toInt(),
          cell.height.toInt(),
        );
        final png = await strip.toByteData(format: ui.ImageByteFormat.png);
        File(
          '${dir.path}/${preset.name}.png',
        ).writeAsBytesSync(png!.buffer.asUint8List());
        strip.dispose();
      }
      image.dispose();
    });
  });
}
