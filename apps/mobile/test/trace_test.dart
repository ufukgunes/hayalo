import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayalo/src/data/database.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

LessonPainter tracePainter(WidgetTester tester) =>
    tester.widget<CustomPaint>(find.byKey(const Key('trace-canvas'))).painter!
        as LessonPainter;

String traceStep(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('trace-step'))).data!;

void main() {
  setUpAll(loadFonts);

  testWidgets('trace mode: camera, lines, opacity, move, lock, steps', (
    tester,
  ) async {
    // The screen stays on for the whole lesson, tracing or not.
    final screenCalls = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('hayalo/screen'),
      (call) async {
        screenCalls.add(call.arguments);
        return null;
      },
    );

    final app = createTestApp();
    await app.pump(tester);
    await onboard(tester, leftHanded: true);
    final profile = (await app.database.loadProfiles()).single;
    await tapKey(tester, 'player-next');
    expect(find.text('2 / 9'), findsOneWidget);

    // First use: the camera is explained to a parent behind the gate.
    await tapKey(tester, 'player-trace');
    expect(find.text('Kamera erişimi'), findsOneWidget);
    await tapKey(tester, 'camera-explain-continue');
    await passGate(tester);

    expect(find.byKey(const Key('fake-camera')), findsOneWidget);
    expect(traceStep(tester), '2 / 9');
    expect(screenCalls, [true]);
    final first = tracePainter(tester);
    expect(first.frame, const LessonFrame(step: 1));
    expect(first.style.mirrored, isTrue, reason: 'left-handed profile');
    expect(find.byKey(const Key('trace-hint')), findsOneWidget);
    await screenshot(tester, 't1_trace');
    await tapKey(tester, 'trace-hint-close');
    expect(find.byKey(const Key('trace-hint')), findsNothing);

    // A new step draws itself, then stays.
    await tester.tap(find.byKey(const Key('trace-next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(tracePainter(tester).frame.step, 2);
    expect(tracePainter(tester).frame.progress, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(traceStep(tester), '3 / 9');
    expect(
      (await app.database.loadProgress(profile.id))['sea.fish_01']!.stepsDone,
      2,
    );

    // Fainter lines.
    final strong = tracePainter(tester).style.activeColor.a;
    await tester.drag(
      find.byKey(const Key('trace-opacity-slider')),
      const Offset(-400, 0),
    );
    await tester.pumpAndSettle();
    expect(tracePainter(tester).style.activeColor.a, lessThan(strong * 0.5));

    // Drag the lines onto the paper, pinch them bigger.
    final canvas = find.byKey(const Key('trace-canvas'));
    final before = tester.getRect(canvas);
    await tester.drag(
      find.byKey(const Key('trace-area')),
      const Offset(30, -40),
    );
    await tester.pumpAndSettle();
    final moved = tester.getCenter(canvas) - before.center;
    expect(moved.dx, closeTo(30, 0.01));
    expect(moved.dy, closeTo(-40, 0.01));
    final pinchA = await tester.startGesture(
      before.center - const Offset(60, 0),
    );
    final pinchB = await tester.startGesture(
      before.center + const Offset(60, 0),
    );
    await pinchA.moveBy(const Offset(-30, 0));
    await pinchB.moveBy(const Offset(30, 0));
    await pinchA.up();
    await pinchB.up();
    await tester.pumpAndSettle();
    expect(tester.getRect(canvas).width, closeTo(before.width * 1.5, 2));

    // Locked: no buttons, the lines stay put, a tap does nothing.
    await tapKey(tester, 'trace-lock');
    expect(find.byKey(const Key('trace-next')), findsNothing);
    expect(find.byKey(const Key('trace-close')), findsNothing);
    final locked = tester.getRect(canvas);
    await tester.drag(
      find.byKey(const Key('trace-area')),
      const Offset(50, 50),
    );
    await tester.tap(find.byKey(const Key('trace-unlock')));
    await tester.pumpAndSettle();
    expect(tester.getRect(canvas), locked);
    expect(find.byKey(const Key('trace-next')), findsNothing);
    await screenshot(tester, 't2_locked');
    await tester.longPress(find.byKey(const Key('trace-unlock')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('trace-next')), findsOneWidget);

    // Leaving returns to the player at the same step.
    await tapKey(tester, 'trace-close');
    expect(find.byKey(const Key('player-canvas')), findsOneWidget);
    expect(find.text('3 / 9'), findsOneWidget);
    expect(screenCalls, [true], reason: 'the lesson goes on');

    // Second time: straight in, no explanation or gate.
    await tapKey(tester, 'player-trace');
    expect(traceStep(tester), '3 / 9');
    for (var i = 3; i < 9; i++) {
      await tapKey(tester, 'trace-next');
    }
    expect(traceStep(tester), '9 / 9');
    expect(find.byKey(const Key('trace-next')), findsNothing);
    await tapKey(tester, 'trace-done');

    // Finishing in trace mode finishes the lesson.
    expect(find.text('Harikasın, Ada!'), findsOneWidget);
    final done = (await app.database.loadProgress(profile.id))['sea.fish_01']!;
    expect(done.status, LessonStatus.done);
    expect(screenCalls, [true, false]);
  });

  testWidgets('trace mode stays closed when the parent backs out', (
    tester,
  ) async {
    final app = createTestApp();
    await app.pump(tester);
    await onboard(tester);
    await tapKey(tester, 'player-trace');
    await tapKey(tester, 'camera-explain-continue');
    await tapKey(tester, 'gate-cancel');
    expect(find.byKey(const Key('fake-camera')), findsNothing);
    expect(find.byKey(const Key('player-canvas')), findsOneWidget);
    expect((await app.database.loadSettings()).cameraExplained, isFalse);
    // Closed here: the player stores its time when it goes away, which must
    // not happen after the database is closed.
    await tapKey(tester, 'player-close');
  });
}
