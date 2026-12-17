import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayalo/src/data/database.dart';
import 'package:hayalo/src/data/links.dart';
import 'package:hayalo/src/data/photo_store.dart';
import 'package:hayalo/src/data/purchases.dart';
import 'package:hayalo/src/data/store_purchases.dart';
import 'package:hayalo/src/state/access.dart';
import 'package:hayalo/src/state/app_state.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Away from the app and back, in the order the platforms report it.
Future<void> leaveApp(WidgetTester tester) async {
  for (final s in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
  await tester.pump();
}

Future<void> returnToApp(WidgetTester tester) async {
  for (final s in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
  await tester.pump();
}

void main() {
  setUpAll(loadFonts);

  test('what the store reports for a purchase that was not confirmed', () {
    expect(purchaseEnd(PurchaseStatus.canceled), PurchaseEnd.cancelled);
    expect(purchaseEnd(PurchaseStatus.pending), PurchaseEnd.pending);
    expect(purchaseEnd(PurchaseStatus.error), PurchaseEnd.failed);
    expect(purchaseEnd(PurchaseStatus.purchased), isNull);
    expect(purchaseEnd(PurchaseStatus.restored), isNull);
  });

  testWidgets('a purchase closed, refused or waiting leaves the paywall '
      'usable', (tester) async {
    final app = createTestApp(content: testCatalog(paid: true))
      ..screen = const Size(390, 1200);
    await app.pump(tester);
    await onboard(tester);
    await tapKey(tester, 'player-close');
    await tapKey(tester, 'map-parent');
    await passGate(tester);
    await tapKey(tester, 'parent-paywall');

    app.store.end = PurchaseEnd.cancelled;
    await tapKey(tester, 'product-family_yearly');
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(SnackBar), findsNothing);

    app.store.end = PurchaseEnd.pending;
    await tapKey(tester, 'product-family_monthly');
    expect(find.textContaining('onay bekliyor'), findsOneWidget);

    app.store.end = PurchaseEnd.failed;
    await tapKey(tester, 'product-family_monthly');
    expect(find.text('Satın alma tamamlanamadı.'), findsOneWidget);

    await tapKey(tester, 'paywall-restore');
    expect(find.textContaining('mağazadan istendi'), findsOneWidget);

    app.store.end = null;
    await tapKey(tester, 'product-family_yearly');
    expect(app.store.bought, ['family_yearly']);
    expect(find.byKey(const Key('paywall-done')), findsOneWidget);
  });

  testWidgets(
    'the privacy policy and the terms open from the paywall and settings',
    (tester) async {
      final app = createTestApp(content: testCatalog(paid: true))
        ..screen = const Size(390, 1200);
      await app.pump(tester);
      await onboard(tester);
      await tapKey(tester, 'player-close');
      await tapKey(tester, 'map-parent');
      await passGate(tester);
      await tapKey(tester, 'parent-paywall');
      await screenshot(tester, 'q1_paywall_links');

      final apple =
          Theme.of(tester.element(find.byType(Scaffold).last)).platform ==
          TargetPlatform.iOS;
      await tapKey(tester, 'paywall-privacy');
      expect(app.links, [privacyPolicyUrl('tr')]);
      expect(
        find.byKey(const Key('paywall-terms')),
        apple ? findsOneWidget : findsNothing,
      );
      if (apple) {
        await tapKey(tester, 'paywall-terms');
        expect(app.links.last, appleTermsUrl);
      }

      await tapKey(tester, 'paywall-close');
      await tapKey(tester, 'parent-settings');
      await tapKey(tester, 'settings-privacy');
      await tapKey(tester, 'settings-privacy-policy');
      expect(app.links.last, privacyPolicyUrl('tr'));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('the published pages the links point to exist', (tester) async {
    expect(File('../../site/gizlilik.html').existsSync(), isTrue);
    expect(File('../../site/en/privacy.html').existsSync(), isTrue);
    expect(privacyPolicyUrl('tr').path, '/hayalo/gizlilik.html');
    expect(privacyPolicyUrl('ja').path, '/hayalo/en/privacy.html');
  });

  testWidgets('a parent deletes one drawing; a child cannot', (tester) async {
    final app = createTestApp();
    await app.pump(tester);
    await onboard(tester);
    final db = app.database;
    final id = (await db.loadProfiles()).single.id;
    final files = [
      for (final name in ['1.jpg', '1_tex.png'])
        File('${app.photoRoot.path}/photos/p$id/$name')
          ..createSync(recursive: true)
          // Not a picture: an open image file could not be deleted here.
          ..writeAsBytesSync([0]),
    ];
    for (final (photo, texture) in [
      ('photos/p$id/1.jpg', 'photos/p$id/1_tex.png'),
      ('photos/p$id/other.jpg', null),
    ]) {
      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              profileId: id,
              photoPath: photo,
              texturePath: Value(texture),
              createdAt: DateTime(2026, 11, 2),
            ),
          );
    }
    final first = (await db.loadArtworks(id)).last;
    final other = (await db.loadArtworks(id)).first;
    await db
        .into(db.worldItems)
        .insert(
          WorldItemsCompanion.insert(
            artworkId: Value(first.id),
            sceneId: 'ocean',
            x: 0.5,
            y: 0.5,
          ),
        );
    await app.pump(tester);
    await tapKey(tester, 'map-gallery');
    await tester.tap(find.byKey(Key('artwork-${first.id}')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await letLoad(tester);

    await tapLive(tester, 'alive-delete');
    await tapLive(tester, 'gate-cancel');
    expect(find.byKey(const Key('alive-delete-confirm')), findsNothing);
    expect(await db.loadArtworks(id), hasLength(2));

    await tapLive(tester, 'alive-delete');
    await passGate(tester, live: true);
    expect(find.text('Bu çizim silinsin mi?'), findsOneWidget);
    await screenshot(tester, 'q2_delete_drawing');
    await tapLive(tester, 'alive-delete-confirm');
    await tester.pumpAndSettle();

    expect((await db.loadArtworks(id)).single.id, other.id);
    expect(await db.loadWorld(id), isEmpty);
    expect(files.any((f) => f.existsSync()), isFalse);
    expect(find.byKey(Key('artwork-${first.id}')), findsNothing);
    expect(find.byKey(Key('artwork-${other.id}')), findsOneWidget);
  });

  testWidgets('editing a child in the settings does not change who draws', (
    tester,
  ) async {
    final app = createTestApp()..screen = const Size(390, 1200);
    await app.pump(tester);
    await onboard(tester);
    final db = app.database;
    final bora = await db
        .into(db.childProfiles)
        .insert(
          ChildProfilesCompanion.insert(
            name: 'Bora',
            avatarId: 'owl',
            ageBand: '7-8',
            interests: const ['sea'],
            createdAt: DateTime(2026, 11),
          ),
        );
    await app.pump(tester);
    final ada = (await db.loadProfiles()).first;
    await tapKey(tester, 'profile-${ada.id}');
    await tapKey(tester, 'map-parent');
    await passGate(tester);
    await tapKey(tester, 'parent-settings');
    await tapKey(tester, 'settings-profile-$bora');
    await tester.enterText(find.byKey(const Key('profile-name')), 'Bora Can');
    await tester.pumpAndSettle();
    await tapKey(tester, 'profile-save');
    expect(find.text('Bora Can'), findsOneWidget);
    final scope = ProviderScope.containerOf(
      tester.element(find.text('Bora Can')),
    );
    expect(scope.read(appProvider).activeProfileId, ada.id);
  });

  testWidgets('the screen stays on during a lesson and is let go after; in '
      'the background the voice stops', (tester) async {
    final calls = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('hayalo/screen'),
      (call) async {
        calls.add(call.arguments);
        return null;
      },
    );
    final app = createTestApp();
    await app.pump(tester);
    await onboard(tester); // Ends in the first lesson.
    expect(calls, [true]);

    final stops = app.narrator.stops;
    await leaveApp(tester);
    expect(app.narrator.stops, stops + 1);
    await returnToApp(tester);

    // A phone left on the table may sleep; the next step wakes it again.
    await tester.pump(const Duration(minutes: 11));
    expect(calls, [true, false]);
    await tapKey(tester, 'player-next');
    expect(calls, [true, false, true]);

    // Trace mode on top keeps the hold when it closes.
    await tapKey(tester, 'player-trace');
    await tapKey(tester, 'camera-explain-continue');
    await passGate(tester);
    await tapKey(tester, 'trace-close');
    expect(calls, [true, false, true]);

    await tapKey(tester, 'player-close');
    expect(calls, [true, false, true, false]);
  });

  test(
    'back on another day: a new task and that week\'s free lesson',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final tmp = Directory.systemTemp.createTempSync('hayalo_day_');
      addTearDown(() async {
        await db.close();
        tmp.deleteSync(recursive: true);
      });
      final content = testCatalog(paid: true);
      var now = DateTime(2026, 12, 13, 23, 50); // Sunday.
      final c = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          contentProvider.overrideWithValue(content),
          photoStoreProvider.overrideWithValue(PhotoStore(tmp)),
          initialAppStateProvider.overrideWithValue(
            await loadAppState(db, content: content, now: now),
          ),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(c.dispose);
      final app = c.read(appProvider.notifier);
      await app.saveProfile(
        name: 'Ada',
        avatarId: 'owl',
        ageBand: '7-8',
        leftHanded: false,
      );
      await app.refreshDay();
      expect(c.read(appProvider).quests.keys, ['2026-12-13']);

      // Eight weeks on, so at least one week picks another lesson.
      final gifts = {c.read(appProvider).weeklyFree};
      for (var i = 0; i < 8; i++) {
        now = now.add(const Duration(days: 7));
        await app.refreshDay();
        final state = c.read(appProvider);
        expect(state.weeklyFree, pickWeeklyFree(content, isoWeekKey(now)));
        expect(state.quests, contains(dateKey(now)));
        gifts.add(state.weeklyFree);
      }
      expect(gifts.length, greaterThan(1));
    },
  );
}
