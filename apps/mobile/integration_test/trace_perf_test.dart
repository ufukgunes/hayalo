import 'dart:io';

import 'package:camera/camera.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kalemo/src/app.dart';
import 'package:kalemo/src/data/content_catalog.dart';
import 'package:kalemo/src/data/database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// Frame times of trace mode with the real camera (SPEC Phase 4: 60 fps).
/// Run in profile mode on a device; the camera permission must be granted
/// beforehand (`adb shell pm grant com.guneslabs.kalemo
/// android.permission.CAMERA`), since a test cannot tap the system dialog.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('trace mode frame times with the live camera', (tester) async {
    final content = await ContentCatalog.load(rootBundle);
    final lessonId = content.firstLessonFor(const [])!;

    // A child who is past onboarding and has allowed the camera.
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.loadSettings();
    await database.updateSettings(
      const AppSettingsEntriesCompanion(
        locale: Value('en'),
        onboardingDone: Value(true),
        cameraExplained: Value(true),
      ),
    );
    await database
        .into(database.childProfiles)
        .insert(
          ChildProfilesCompanion.insert(
            name: 'Ada',
            avatarId: 'fox',
            ageBand: '7-8',
            interests: const [],
            createdAt: DateTime(2026),
          ),
        );
    final photos = await (await getTemporaryDirectory()).createTemp('perf_');
    final environment = await AppEnvironment.load(
      database: database,
      photoRoot: Directory(photos.path),
      content: content,
    );
    await tester.pumpWidget(
      KalemoApp(
        environment: environment,
        capture: (_) async => null,
        processor: (_, {lesson, paperCorners}) async => null,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('lesson-$lessonId')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('player-trace')));
    for (
      var i = 0;
      i < 100 && find.byType(CameraPreview).evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(CameraPreview), findsOneWidget, reason: 'no camera');

    // From here frames come from the engine at its own pace, as in the app.
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
    await binding.watchPerformance(() async {
      // Camera only, overlay still.
      await Future<void>.delayed(const Duration(seconds: 2));
      // Steps drawing themselves over the camera, a drag of the lines.
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const Key('trace-next')));
        await Future<void>.delayed(const Duration(milliseconds: 2500));
      }
      await tester.timedDrag(
        find.byKey(const Key('trace-area')),
        const Offset(60, 80),
        const Duration(milliseconds: 800),
      );
      await Future<void>.delayed(const Duration(seconds: 1));
    }, reportKey: 'trace_frames');
  });
}
