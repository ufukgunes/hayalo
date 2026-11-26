import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_render.dart';

void main() {
  test('straight line length and partial extraction', () {
    final g = StrokeGeometry(
      const Stroke(
        points: [LessonPoint(0, 0), LessonPoint(300, 400)],
        width: 8,
      ),
    );
    expect(g.length, closeTo(500, 0.01));
    expect(g.isDot, isFalse);
    final bounds = g.partial(250).getBounds();
    expect(bounds.right, closeTo(150, 0.5));
    expect(bounds.bottom, closeTo(200, 0.5));
  });

  test('single point is a timed dot', () {
    final g = StrokeGeometry(
      const Stroke(points: [LessonPoint(10, 10)], width: 12),
    );
    expect(g.isDot, isTrue);
    expect(g.timedLength, 12);
  });

  test('smoothed path keeps its endpoints', () {
    const pts = [
      LessonPoint(0, 0),
      LessonPoint(100, 0),
      LessonPoint(100, 100),
      LessonPoint(0, 100),
    ];
    final bounds = buildStrokePath(pts).getBounds();
    expect(bounds.left, 0);
    expect(bounds.top, 0);
    expect(bounds.bottom, 100);
  });

  test('step length sums its strokes', () {
    const step = LessonStep(
      id: 's',
      instruction: LocalizedText({'en': 'x'}),
      durationMs: 1,
      strokes: [
        Stroke(points: [LessonPoint(0, 0), LessonPoint(100, 0)], width: 4),
        Stroke(points: [LessonPoint(5, 5)], width: 6),
      ],
    );
    expect(StepGeometry(step).length, closeTo(106, 0.01));
  });

  test('stepProgress clamps and honours speed', () {
    expect(stepProgress(elapsedMs: 500, durationMs: 1000), 0.5);
    expect(stepProgress(elapsedMs: 500, durationMs: 1000, speed: 1.5), 0.75);
    expect(stepProgress(elapsedMs: 5000, durationMs: 1000), 1);
    expect(stepProgress(elapsedMs: -5, durationMs: 1000), 0);
  });

  test('guides are erased by the next eraseGuides step', () {
    LessonStep draw(String id, {bool guide = false}) => LessonStep(
      id: id,
      instruction: const LocalizedText({'en': 'x'}),
      durationMs: 1,
      strokes: [
        Stroke(
          points: const [LessonPoint(0, 0), LessonPoint(10, 0)],
          width: 2,
          kind: guide ? StrokeKind.guide : StrokeKind.line,
        ),
      ],
    );
    LessonStep erase(String id) => LessonStep(
      id: id,
      mode: StepMode.eraseGuides,
      instruction: const LocalizedText({'en': 'x'}),
      durationMs: 1,
      strokes: const [],
    );
    final lesson = Lesson(
      id: 'sea.x',
      path: 'sea',
      order: 1,
      difficulty: 1,
      ageMin: 5,
      free: true,
      title: const LocalizedText({'en': 'x'}),
      skills: const [],
      steps: [
        draw('a', guide: true),
        draw('b'),
        erase('c'),
        draw('d', guide: true),
        erase('e'),
        draw('f'),
      ],
      template: const LessonTemplate(bbox: BBox(0, 0, 10, 10)),
    );
    final g = LessonGeometry(lesson);
    expect(g.steps.map((s) => s.guidesErasedAt), [2, 2, 4, 4, null, null]);
    expect(g.steps[2].length, 0);
  });
}
