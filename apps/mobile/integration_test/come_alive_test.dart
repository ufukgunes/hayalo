import 'dart:convert';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hayalo/src/app.dart';
import 'package:hayalo/src/data/content_catalog.dart';
import 'package:hayalo/src/data/database.dart';
import 'package:hayalo/src/data/drawing_processor.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paper_pipeline/paper_pipeline.dart';
import 'package:path_provider/path_provider.dart';

import '../test/synthetic_photo.dart';

/// Runs on a real device or emulator (see CLAUDE.md), where the widget tests
/// cannot reach: is the native OpenCV library in the build, does the pipeline
/// run on its isolate, and does the device's renderer draw the moving mesh?
///
/// The "photo" is drawn in code, so no camera and no test assets are needed.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The app as raw RGBA, one pixel per logical pixel.
  Future<(ui.Image, Uint8List)> grab(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    final image = await boundary.toImage();
    final data = await image.toByteData();
    return (image, data!.buffer.asUint8List());
  }

  testWidgets('a photographed drawing comes alive on this device', (
    tester,
  ) async {
    final content = await ContentCatalog.load(rootBundle);
    final lessonId = content.firstLessonFor(const [])!;
    final lesson = content.lesson(lessonId)!;
    final photo = await syntheticPhoto(content.geometry(lessonId)!);

    // 1. The pipeline on its background isolate. The first run also loads
    //    the native library; the second is the steady state.
    final runsMs = <int>[];
    ProcessedDrawing? direct;
    for (var i = 0; i < 2; i++) {
      final watch = Stopwatch()..start();
      direct = await processInBackground(photo, lesson: lesson);
      runsMs.add(watch.elapsedMilliseconds);
    }
    expect(
      direct,
      isNotNull,
      reason:
          'the pipeline returned nothing: the native OpenCV library is '
          'missing from this build, or it crashed (see the device log)',
    );
    expect(direct!.paperFound, isTrue);
    expect(direct.tier, AnimTier.regions, reason: 'iou ${direct.alignScore}');
    expect(direct.alignScore, greaterThan(0.65));

    // 2. The whole app: map → gallery → photo → come-alive screen.
    final tier = <AnimTier>[];
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    // A child who has been through onboarding and the camera explanation
    // (the widget tests cover both; typing into fields from a test does not
    // work on every phone).
    await database
        .into(database.childProfiles)
        .insert(
          ChildProfilesCompanion.insert(
            name: 'Ada',
            avatarId: 'octopus',
            ageBand: '6-7',
            interests: const ['sea'],
            createdAt: DateTime(2026, 11),
          ),
        );
    await database.loadSettings();
    await database.updateSettings(
      const AppSettingsEntriesCompanion(
        locale: Value('en'),
        onboardingDone: Value(true),
        // The camera explanation and its parental gate were seen before.
        cameraExplained: Value(true),
      ),
    );
    final environment = await AppEnvironment.load(
      database: database,
      photoRoot: await (await getTemporaryDirectory()).createTemp('hayalo_it_'),
      content: content,
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: HayaloApp(
          environment: environment,
          capture: (_) async => photo,
          processor: (bytes, {lesson, paperCorners}) async {
            final drawing = await processInBackground(
              bytes,
              lesson: lesson,
              paperCorners: paperCorners,
            );
            if (drawing != null) tier.add(drawing.tier);
            return drawing;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapKey(tester, 'map-gallery');
    await tester.tap(find.byKey(const Key('gallery-add')));

    // The pipeline and the texture decoding take real time; the live drawing
    // then animates forever, so from here on only `pump`, never
    // `pumpAndSettle`.
    final live = find.byKey(const Key('live-drawing'));
    for (var i = 0; i < 300 && live.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(live, findsOneWidget, reason: 'the drawing never came alive');
    // A free drawing (added from the gallery): no lesson to align with.
    expect(tier, [AnimTier.wholeBody]);
    expect(find.text('Your drawing came alive!'), findsOneWidget);

    // 3. The renderer: the textured mesh must really be on screen (white
    //    paper inside the outline, dark lines) and must be moving.
    final area = tester.getRect(live);
    await tester.pump(const Duration(milliseconds: 300));
    final (first, a) = await grab(tester);
    await tester.pump(const Duration(milliseconds: 500));
    final (second, b) = await grab(tester);

    var white = 0;
    var dark = 0;
    var moved = 0;
    var total = 0;
    final width = first.width;
    for (var y = area.top.ceil(); y < area.bottom.floor(); y++) {
      for (var x = area.left.ceil(); x < area.right.floor(); x++) {
        final i = (y * width + x) * 4;
        final r = a[i];
        final g = a[i + 1];
        final bl = a[i + 2];
        total++;
        if (r > 232 && g > 232 && bl > 232) white++;
        if (r < 90 && g < 90 && bl < 90) dark++;
        if ((r - b[i]).abs() + (g - b[i + 1]).abs() + (bl - b[i + 2]).abs() >
            60) {
          moved++;
        }
      }
    }
    final png = await second.toByteData(format: ui.ImageByteFormat.png);
    binding.reportData = {
      'alive.png': base64Encode(png!.buffer.asUint8List()),
      'pipelineRunsMs': runsMs,
      'pipelineStagesMs': direct.timingsMs,
      'alignScore': direct.alignScore,
      'whiteShare': white / total,
      'darkPixels': dark,
      'movedPixels': moved,
    };
    first.dispose();
    second.dispose();

    expect(white / total, greaterThan(0.03), reason: 'no drawing on screen');
    expect(dark, greaterThan(30), reason: 'no drawn lines on screen');
    expect(moved, greaterThan(50), reason: 'the drawing does not move');
  });
}
