import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayalo/src/app.dart';
import 'package:hayalo/src/data/database.dart';
import 'package:hayalo/src/data/links.dart';
import 'package:hayalo/src/data/narrator.dart';
import 'package:hayalo/src/data/review.dart';
import 'package:hayalo/src/data/store_purchases.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../test/support.dart' show passGate;

/// The app with its real services (store, narration, browser, camera) on a
/// device: a lesson, the parents' area, the paywall and its links. No store
/// account is needed: without products the paywall says so.
///
/// On Android grant the camera first (`adb shell pm grant
/// com.guneslabs.hayalo android.permission.CAMERA`); the iOS simulator has
/// no camera, so that part is skipped there.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final report = <String, Object?>{};

  Future<void> shot(WidgetTester tester, String name) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    final image = await boundary.toImage(pixelRatio: 1.5);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    report['$name.png'] = base64Encode(png!.buffer.asUint8List());
    image.dispose();
  }

  Future<void> waitFor(WidgetTester tester, Finder finder, String why) async {
    for (var i = 0; i < 300 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsOneWidget, reason: why);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await waitFor(tester, finder, 'no $key on screen');
    await tester.ensureVisible(finder);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(finder);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('the app runs with its real services', (tester) async {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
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
        cameraExplained: Value(true),
      ),
    );
    final environment = await AppEnvironment.load(
      database: database,
      photoRoot: await (await getTemporaryDirectory()).createTemp('smoke_'),
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: HayaloApp(
          environment: environment,
          capture: (_) async => null,
          processor: (_, {lesson, paperCorners}) async => null,
          narrator: JustAudioNarrator(),
          purchases: StorePurchases(),
          requestReview: requestStoreReview,
        ),
      ),
    );
    await waitFor(tester, find.byKey(const Key('map-parent')), 'no map');
    await tester.pump(const Duration(seconds: 1));
    await shot(tester, 'smoke_map');

    // A lesson, with narration.
    final lesson = environment.content.firstLessonFor(const [])!;
    await tapKey(tester, 'lesson-$lesson');
    await tapKey(tester, 'player-next');
    await shot(tester, 'smoke_lesson');

    if (Platform.isAndroid) {
      // Trace mode: the real camera, away from the app and back.
      await tapKey(tester, 'player-trace');
      final preview = find.byType(CameraPreview);
      await waitFor(tester, preview, 'no camera');
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await Future<void>.delayed(const Duration(seconds: 2));
      for (final s in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pump(const Duration(seconds: 1));
      await waitFor(tester, preview, 'the camera did not come back');
      final controller = tester.widget<CameraPreview>(preview).controller;
      expect(controller.value.isInitialized, isTrue);
      expect(controller.value.hasError, isFalse);
      report['cameraCameBack'] = true;
      tester.state<NavigatorState>(find.byType(Navigator).last).pop();
      await tester.pump(const Duration(seconds: 1));
    }
    await tapKey(tester, 'player-close');

    // The paywall, with whatever this device's store answers.
    await tapKey(tester, 'map-parent');
    await passGate(tester);
    await tapKey(tester, 'parent-paywall');
    final unavailable = find.byKey(const Key('paywall-unavailable'));
    final product = find.byKey(const Key('product-family_yearly'));
    for (
      var i = 0;
      i < 300 && unavailable.evaluate().isEmpty && product.evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    report['products'] = product.evaluate().isNotEmpty;
    expect(
      unavailable.evaluate().length + product.evaluate().length,
      1,
      reason: 'the paywall still waits for the store',
    );
    expect(find.byKey(const Key('paywall-privacy')), findsOneWidget);
    expect(
      find.byKey(const Key('paywall-terms')),
      Platform.isIOS ? findsOneWidget : findsNothing,
    );
    await shot(tester, 'smoke_paywall');
    binding.reportData = report;

    // Last, because it puts the browser in front of the app.
    final opened = await openInBrowser(privacyPolicyUrl('en'));
    report['linkOpened'] = opened;
    expect(opened, isTrue, reason: 'the privacy policy did not open');
  });
}
