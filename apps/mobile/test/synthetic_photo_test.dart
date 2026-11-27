import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:paper_pipeline/paper_pipeline.dart';

import 'support.dart';
import 'synthetic_photo.dart';

void main() {
  // The on-device integration test relies on this picture being a drawing
  // the pipeline finds and aligns; check that here, where it is cheap.
  testWidgets('the synthetic photo aligns with its lesson', (tester) async {
    final lesson = decodeLesson(fishSource()).value!;
    final photo = (await tester.runAsync(
      () => syntheticPhoto(LessonGeometry(lesson)),
    ))!;

    final aligned = processDrawing(photo, lesson: lesson)!;
    expect(aligned.paperFound, isTrue);
    expect(aligned.tier, AnimTier.regions);
    expect(aligned.alignScore, greaterThan(0.8));

    final free = processDrawing(photo)!;
    expect(free.tier, AnimTier.wholeBody);
  });
}
