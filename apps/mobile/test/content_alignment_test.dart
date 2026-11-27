import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:paper_pipeline/paper_pipeline.dart';

import 'synthetic_photo.dart';

/// Every bundled lesson, drawn cleanly on paper, must align with its own
/// template; otherwise its regions never move for any child. A clean drawing
/// is the best case: real ones score lower, so the margin matters.
void main() {
  const root = '../../content';
  final paths = jsonDecode(File('$root/paths.json').readAsStringSync()) as Map;
  final ids = [
    for (final p in paths['paths'] as List)
      for (final id in (p as Map)['lessons'] as List) id as String,
  ];

  for (final id in ids) {
    testWidgets('$id aligns with its own template', (tester) async {
      final dir = '$root/lessons/${id.replaceFirst('.', '/')}';
      final lesson = decodeLesson(
        File('$dir/lesson.json').readAsStringSync(),
      ).value!;
      final anim = decodeAnimSpec(
        File('$dir/anim.json').readAsStringSync(),
      ).value!;
      final photo = (await tester.runAsync(
        () => syntheticPhoto(LessonGeometry(lesson)),
      ))!;

      final result = processDrawing(photo, lesson: lesson)!;
      expect(result.paperFound, isTrue);
      expect(result.tier, AnimTier.regions, reason: 'IoU ${result.alignScore}');
      expect(result.alignScore, greaterThan(0.75));

      // Each region's pivot lands on the drawing, so the part stays attached.
      final m = result.toTemplate!;
      final toTexture = Affine2(m[0], m[1], m[2], m[3], m[4], m[5]).inverse();
      for (final r in anim.regions) {
        final pivot = r.pivot!;
        final (x, y) = toTexture.apply(pivot.x, pivot.y);
        expect(x, inInclusiveRange(-2, result.width + 2), reason: r.id);
        expect(y, inInclusiveRange(-2, result.height + 2), reason: r.id);
      }
    });
  }
}
