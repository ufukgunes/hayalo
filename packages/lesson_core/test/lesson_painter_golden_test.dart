import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_render.dart';

void main() {
  final lesson = decodeLesson(
    File('../../content/lessons/sea/fish_01/lesson.json').readAsStringSync(),
  ).value!;
  final geometry = LessonGeometry(lesson);

  Widget frameWidget(
    LessonFrame frame, {
    double width = 300,
    double height = 300,
    LessonPaintStyle style = const LessonPaintStyle(),
  }) => Center(
    child: RepaintBoundary(
      child: Container(
        width: width,
        height: height,
        color: const Color(0xFFFFFFFF),
        child: CustomPaint(
          painter: LessonPainter(
            geometry: geometry,
            frame: frame,
            style: style,
          ),
        ),
      ),
    ),
  );

  // Step indices refer to content/lessons/sea/fish_01/lesson.json.
  final cases = <String, LessonFrame>{
    'fish_guide_half': const LessonFrame(step: 0, progress: 0.5),
    'fish_body_half': const LessonFrame(step: 1, progress: 0.5),
    'fish_eye_full': const LessonFrame(step: 3),
    'fish_erase_half': const LessonFrame(step: 6, progress: 0.5),
    'fish_scales_partial': const LessonFrame(step: 7, progress: 0.4),
    'fish_freeform': const LessonFrame(step: 8),
    'fish_finished': const LessonFrame.finished(),
  };

  for (final MapEntry(key: name, value: frame) in cases.entries) {
    testWidgets('golden $name', (tester) async {
      await tester.pumpWidget(frameWidget(frame));
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }

  testWidgets('non-square canvas is centered', (tester) async {
    await tester.pumpWidget(
      frameWidget(const LessonFrame.finished(), width: 400, height: 200),
    );
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/fish_wide.png'),
    );
  });

  testWidgets('mirrored for left-handed mode', (tester) async {
    await tester.pumpWidget(
      frameWidget(
        const LessonFrame(step: 3),
        style: const LessonPaintStyle(mirrored: true),
      ),
    );
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/fish_mirrored.png'),
    );
  });

  test('shouldRepaint only on change', () {
    final a = LessonPainter(
      geometry: geometry,
      frame: const LessonFrame(step: 1, progress: 0.5),
    );
    final b = LessonPainter(
      geometry: geometry,
      frame: const LessonFrame(step: 1, progress: 0.5),
    );
    final c = LessonPainter(
      geometry: geometry,
      frame: const LessonFrame(step: 1, progress: 0.6),
    );
    expect(b.shouldRepaint(a), isFalse);
    expect(c.shouldRepaint(a), isTrue);
  });
}
