import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kalemo/src/data/database.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Future<void> addAliveArtwork(AppDatabase db, int profileId, String tier) => db
    .into(db.artworks)
    .insert(
      ArtworksCompanion.insert(
        profileId: profileId,
        photoPath: 'photos/missing.jpg',
        animTier: Value(tier),
        createdAt: DateTime(2026, 11),
      ),
    );

/// From the first lesson's player: finish it and photograph the drawing.
Future<void> drawFish(WidgetTester tester, {bool firstPhoto = true}) async {
  for (var i = 1; i < 9; i++) {
    await tapKey(tester, 'player-next');
  }
  await tapKey(tester, 'player-done');
  await tapKey(tester, 'done-photo');
  if (firstPhoto) {
    await tapKey(tester, 'camera-explain-continue');
    await passGate(tester);
  }
  await letLoad(tester);
}

void main() {
  setUpAll(loadFonts);

  testWidgets('after the third drawing comes alive a parent is asked once '
      'to rate the app', (tester) async {
    final app = createTestApp()..screen = const Size(390, 1000);
    await app.pump(tester);
    await onboard(tester);
    final db = app.database;
    final profile = (await db.loadProfiles()).single;
    // Two drawings came alive before (one only as a sticker), and the
    // paywall was already offered.
    await addAliveArtwork(db, profile.id, 'regions');
    await addAliveArtwork(db, profile.id, 'sticker');
    await db.updateSettings(
      const AppSettingsEntriesCompanion(paywallShown: Value(true)),
    );
    await app.pump(tester);

    // Second one alive: not yet.
    await tapKey(tester, 'lesson-sea.fish_01');
    await drawFish(tester);
    await tapLive(tester, 'alive-world');
    expect(find.byKey(const Key('gate-answer')), findsNothing);
    expect(find.byKey(const Key('world-close')), findsOneWidget);

    // Third: the gate, then a parent-facing question, then the store.
    await addAliveArtwork(db, profile.id, 'wholeBody');
    await app.pump(tester);
    await tapKey(tester, 'lesson-sea.fish_01');
    await drawFish(tester, firstPhoto: false);
    await tapLive(tester, 'alive-world');
    await passGate(tester, live: true);
    expect(find.text("Kalemo'yu beğendiniz mi?"), findsOneWidget);
    await screenshot(tester, 'p6_review');
    await tapLive(tester, 'review-yes');
    expect(app.reviews, 1);
    expect((await db.loadSettings()).reviewAsked, isTrue);
    expect(find.byKey(const Key('world-close')), findsOneWidget);

    // Never again.
    await app.pump(tester);
    await tapKey(tester, 'lesson-sea.fish_01');
    await drawFish(tester, firstPhoto: false);
    await tapLive(tester, 'alive-world');
    expect(find.byKey(const Key('gate-answer')), findsNothing);
    expect(app.reviews, 1);
  });

  test('a schema 3 database upgrades and keeps its data', () async {
    final dir = Directory.systemTemp.createTempSync('kalemo_db_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/kalemo.sqlite');

    // Today's schema, turned back into version 3: no reviewAsked column.
    var db = AppDatabase(NativeDatabase(file));
    await db.loadSettings();
    await db.updateSettings(
      const AppSettingsEntriesCompanion(paywallShown: Value(true)),
    );
    await db.customStatement(
      'ALTER TABLE app_settings_entries DROP COLUMN review_asked',
    );
    await db.customStatement('PRAGMA user_version = 3');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    final settings = await db.loadSettings();
    expect(settings.paywallShown, isTrue);
    expect(settings.reviewAsked, isFalse);
    await db.close();
  });

  testWidgets('a parent deletes a profile with everything it made', (
    tester,
  ) async {
    final app = createTestApp()..screen = const Size(390, 1200);
    await app.pump(tester);
    await onboard(tester);
    final db = app.database;
    final ada = (await db.loadProfiles()).single;

    // A second child with a drawing on disk, progress and stats.
    final bora = await db
        .into(db.childProfiles)
        .insert(
          ChildProfilesCompanion.insert(
            name: 'Bora',
            avatarId: 'crab',
            ageBand: '6-7',
            interests: const ['sea'],
            createdAt: DateTime(2026, 11),
          ),
        );
    final photo = File('${app.photoRoot.path}/photos/p$bora/1.jpg')
      ..createSync(recursive: true)
      ..writeAsBytesSync(samplePhoto());
    await db
        .into(db.artworks)
        .insert(
          ArtworksCompanion.insert(
            profileId: bora,
            lessonId: const Value('sea.fish_01'),
            photoPath: 'photos/p$bora/1.jpg',
            createdAt: DateTime(2026, 11, 2),
          ),
        );
    await db
        .into(db.parentStats)
        .insert(
          ParentStatsCompanion.insert(
            profileId: bora,
            date: '2026-11-02',
            seconds: const Value(300),
          ),
        );
    await app.pump(tester);
    await tapKey(tester, 'profile-${ada.id}'); // two children: who draws?

    await tapKey(tester, 'map-parent');
    await passGate(tester);
    await tapKey(tester, 'parent-settings');
    await tapKey(tester, 'settings-profile-$bora');
    await tapKey(tester, 'profile-delete');
    expect(find.textContaining('Bora adlı profilin'), findsOneWidget);
    await screenshot(tester, 'p6_delete_profile');
    await tapKey(tester, 'profile-delete-confirm');

    expect(find.text('Ayarlar'), findsOneWidget, reason: 'back in settings');
    expect(find.byKey(Key('settings-profile-$bora')), findsNothing);
    expect((await db.loadProfiles()).map((p) => p.id), [ada.id]);
    expect(await db.select(db.artworks).get(), isEmpty);
    expect(await db.select(db.parentStats).get(), isEmpty);
    expect(photo.parent.existsSync(), isFalse);

    // The last profile too: the app asks who is drawing (only "add" left).
    await tapKey(tester, 'settings-profile-${ada.id}');
    await tapKey(tester, 'profile-delete');
    await tapKey(tester, 'profile-delete-confirm');
    expect(await db.loadProfiles(), isEmpty);
    expect(find.byKey(const Key('profile-add')), findsOneWidget);
  });

  testWidgets('settings offer the offer code sheet only where the store has '
      'one', (tester) async {
    final app = createTestApp()..screen = const Size(390, 1200);
    await app.pump(tester);
    await onboard(tester);

    Future<void> openSettings() async {
      await app.pump(tester);
      await tapKey(tester, 'map-parent');
      await passGate(tester);
      await tapKey(tester, 'parent-settings');
    }

    await openSettings();
    expect(find.byKey(const Key('settings-redeem')), findsNothing);

    app.store.codes = true; // The App Store.
    await openSettings();
    await tapKey(tester, 'settings-redeem');
    expect(app.store.redeemSheets, 1);
  });
}
