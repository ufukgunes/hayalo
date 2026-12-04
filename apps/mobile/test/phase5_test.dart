import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:hayalo/src/data/database.dart';
import 'package:hayalo/src/state/access.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Finder badgeOf(String lessonId, String badge) => find.descendant(
  of: find.byKey(Key('lesson-$lessonId')),
  matching: find.byKey(Key(badge)),
);

/// From the first lesson's player: finish it and photograph the drawing,
/// passing the camera explanation and gate. Ends on the come-alive screen.
Future<void> finishAndPhotograph(WidgetTester tester) async {
  for (var i = 1; i < 9; i++) {
    await tapKey(tester, 'player-next');
  }
  await tapKey(tester, 'player-done');
  await tapKey(tester, 'done-photo');
  await tapKey(tester, 'camera-explain-continue');
  await passGate(tester);
  await letLoad(tester);
}

void main() {
  setUpAll(loadFonts);

  testWidgets('paid lessons: badges, weekly gift, gate, paywall, purchase', (
    tester,
  ) async {
    final content = testCatalog(paid: true);
    final app = createTestApp(content: content)..screen = const Size(390, 1700);
    await app.pump(tester);
    await onboard(tester, interests: ['sea']);
    await tapKey(tester, 'player-close');

    final gift = pickWeeklyFree(content, isoWeekKey(DateTime.now()))!;
    for (final id in ['sea.crab_01', 'sea.whale_01', 'animals.dog_01']) {
      expect(
        badgeOf(id, id == gift ? 'badge-gift' : 'badge-premium'),
        findsOneWidget,
        reason: id,
      );
    }
    expect(badgeOf('sea.fish_01', 'badge-premium'), findsNothing);
    await screenshot(tester, 'p1_map_paid');

    // The gift opens even if the path has not reached it.
    await tapKey(tester, 'lesson-$gift');
    expect(find.byKey(const Key('player-canvas')), findsOneWidget);
    await tapKey(tester, 'player-close');

    // A paid lesson: the gate, then the paywall for the parent.
    final paid = ['sea.crab_01', 'sea.whale_01'].firstWhere((id) => id != gift);
    await tapKey(tester, 'lesson-$paid');
    expect(find.byKey(const Key('player-canvas')), findsNothing);
    await passGate(tester);
    expect(find.text("Hayalo'nun tamamı ailenize"), findsOneWidget);
    expect(find.byKey(const Key('product-family_yearly')), findsOneWidget);
    expect(find.text('₺499,99'), findsOneWidget);
    expect(find.text('7 gün ücretsiz, sonra yıllık'), findsOneWidget);
    await screenshot(tester, 'p2_paywall');
    expect(
      tester.getTopLeft(find.byKey(const Key('product-family_yearly'))).dy,
      lessThan(
        tester.getTopLeft(find.byKey(const Key('product-family_monthly'))).dy,
      ),
      reason: 'yearly (with the trial) comes first',
    );

    await tapKey(tester, 'product-family_yearly');
    expect(app.store.bought, ['family_yearly']);
    expect(
      find.text('Teşekkürler! Bütün çizimler artık açık.'),
      findsOneWidget,
    );
    final stored = await app.database.loadEntitlements();
    expect(stored.single.productId, 'family_yearly');
    expect(stored.single.state, 'active');

    await tapKey(tester, 'paywall-done');
    expect(find.byKey(const Key('badge-premium')), findsNothing);
    expect(find.byKey(const Key('badge-gift')), findsNothing);

    // Still unlocked after a restart.
    await app.pump(tester);
    expect(find.byKey(const Key('badge-premium')), findsNothing);
  });

  testWidgets('paywall once, after the first drawing, behind the gate', (
    tester,
  ) async {
    final app = createTestApp(content: testCatalog(paid: true));
    await app.pump(tester);
    await onboard(tester);
    await finishAndPhotograph(tester);
    expect(find.text('Çizimin canlandı!'), findsOneWidget);

    await tapLive(tester, 'alive-continue');
    await tester.pump();
    expect(find.text('Sadece yetişkinler'), findsOneWidget);
    await passGate(tester);
    expect(find.text('Çocuğunuz ilk çizimini bitirdi!'), findsOneWidget);
    expect((await app.database.loadSettings()).paywallShown, isTrue);
    await tapKey(tester, 'paywall-close');
    expect(find.byKey(const Key('map-gallery')), findsOneWidget);

    // Never again, and never from the gallery.
    final artwork = (await app.database.loadArtworks(
      (await app.database.loadProfiles()).single.id,
    )).single;
    await tapKey(tester, 'map-gallery');
    await tester.tap(find.byKey(Key('artwork-${artwork.id}')));
    await tester.pump();
    await letLoad(tester, rounds: 3);
    await tapLive(tester, 'alive-continue');
    await tester.pumpAndSettle();
    expect(find.text('Sadece yetişkinler'), findsNothing);
    expect(find.text('Çizimlerim'), findsOneWidget);
  });

  testWidgets('my world: add, live there, shadows, move, scenes', (
    tester,
  ) async {
    final app = createTestApp();
    await app.pump(tester);
    await onboard(tester);
    final profile = (await app.database.loadProfiles()).single;
    await finishAndPhotograph(tester);

    // Add to my world. A child cannot pass the paywall's gate: they carry
    // on to the world anyway.
    await tapLive(tester, 'alive-world');
    await tester.pump();
    expect(find.text('Sadece yetişkinler'), findsOneWidget);
    await tester.tap(find.byKey(const Key('gate-cancel')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await letLoad(tester);

    final artwork = (await app.database.loadArtworks(profile.id)).single;
    final placed = (await app.database.loadWorld(profile.id))[artwork.id]!;
    expect(placed.sceneId, 'ocean');
    final resident = find.byKey(Key('world-${artwork.id}'));
    expect(resident, findsOneWidget);
    expect(
      find.descendant(
        of: resident,
        matching: find.byKey(const Key('live-drawing')),
      ),
      findsOneWidget,
    );
    // Every test lesson lives in the ocean; the other four wait as shadows.
    for (final id in [
      'sea.crab_01',
      'sea.whale_01',
      'animals.cat_01',
      'animals.dog_01',
    ]) {
      expect(find.byKey(Key('shadow-$id')), findsOneWidget, reason: id);
    }
    expect(find.byKey(const Key('shadow-sea.fish_01')), findsNothing);
    await tester.pump(const Duration(milliseconds: 500));
    await screenshot(tester, 'p3_world');

    // It strolls (swim), and jumps when tapped.
    final before = tester.getCenter(resident);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.getCenter(resident).dx, isNot(closeTo(before.dx, 1)));
    // The jump moves the drawing inside its (still) touch area.
    final body = find.descendant(
      of: resident,
      matching: find.byKey(const Key('live-drawing')),
    );
    await tester.tap(resident);
    await tester.pump(); // the jump starts on this frame
    await tester.pump(const Duration(milliseconds: 300));
    final jumping = tester.getCenter(body).dy;
    await tester.pump(const Duration(milliseconds: 500));
    expect(jumping, lessThan(tester.getCenter(body).dy - 10));

    // Dragging it moves it for good.
    await tester.drag(resident, const Offset(0, -120));
    await tester.pump();
    final moved = (await app.database.loadWorld(profile.id))[artwork.id]!;
    expect(moved.y, lessThan(placed.y - 0.05));

    // A shadow further along the path says so; the next one opens.
    await tester.tap(find.byKey(const Key('shadow-animals.dog_01')));
    await tester.pump();
    expect(find.text('Önce bundan önceki çizimi bitir.'), findsOneWidget);
    // The snack bar sits over the scene chips until it has slid away: its
    // timer starts once it is in, so time has to pass frame by frame.
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }

    // Another scene: nobody there yet.
    await tester.tap(find.byKey(const Key('scene-forest')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('world-empty')), findsOneWidget);
    await tester.tap(find.byKey(const Key('scene-ocean')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const Key('shadow-sea.crab_01')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('crab_01'), findsOneWidget);
    expect(find.byKey(const Key('player-canvas')), findsOneWidget);
  });

  testWidgets('parent area: stats, then/now, retry, settings', (tester) async {
    final app = createTestApp()..screen = const Size(390, 1200);
    await app.pump(tester);
    await onboard(tester);
    final db = app.database;
    final profile = (await db.loadProfiles()).single;

    // History: the fish was first drawn in September and again now.
    await db
        .into(db.lessonProgressEntries)
        .insertOnConflictUpdate(
          LessonProgress(
            profileId: profile.id,
            lessonId: 'sea.fish_01',
            status: LessonStatus.done,
            stepsDone: 9,
            completedAt: DateTime(2026, 9, 1),
          ),
        );
    for (final date in [DateTime(2026, 9, 1), DateTime(2026, 11, 20)]) {
      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              profileId: profile.id,
              lessonId: const Value('sea.fish_01'),
              photoPath: 'photos/missing.jpg',
              createdAt: date,
            ),
          );
    }
    await db
        .into(db.parentStats)
        .insert(
          ParentStatsCompanion.insert(
            profileId: profile.id,
            date: dateKey(DateTime.now()),
            seconds: const Value(600),
            lessonsDone: const Value(2),
          ),
        );
    await app.pump(tester);

    // Done long ago: "try again" on the map.
    expect(badgeOf('sea.fish_01', 'badge-retry'), findsOneWidget);

    await tapKey(tester, 'map-parent');
    await passGate(tester);
    expect(find.text('Ebeveyn alanı'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('stat-minutes')),
        matching: find.text('10'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('stat-lessons')),
        matching: find.text('1 / 5'),
      ),
      findsOneWidget,
    );
    expect(find.text('Oval'), findsOneWidget);
    expect(find.byKey(const Key('then-now-sea.fish_01')), findsOneWidget);
    await screenshot(tester, 'p4_parent');

    // Store unreachable: the paywall says so instead of breaking.
    app.store.available = false;
    await tapKey(tester, 'parent-paywall');
    expect(find.byKey(const Key('paywall-unavailable')), findsOneWidget);
    await tapKey(tester, 'paywall-close');
    expect(find.text('Ebeveyn alanı'), findsOneWidget);

    // A family that already had its trial is not promised another.
    app.store
      ..available = true
      ..trial = false;
    await tapKey(tester, 'parent-paywall');
    expect(find.byKey(const Key('product-family_yearly')), findsOneWidget);
    expect(find.text('7 gün ücretsiz, sonra yıllık'), findsNothing);
    await tapKey(tester, 'paywall-close');

    await tapKey(tester, 'parent-settings');
    await tapKey(tester, 'settings-sound');
    expect((await db.loadSettings()).soundOn, isFalse);
    await tapKey(tester, 'settings-profile-${profile.id}');
    await tester.enterText(find.byKey(const Key('profile-name')), 'Ada Su');
    await tester.pumpAndSettle();
    await tapKey(tester, 'profile-save');
    expect(find.text('Ayarlar'), findsOneWidget, reason: 'back in settings');
    expect(find.text('Ada Su'), findsOneWidget);
    await screenshot(tester, 'p5_settings');

    await tapKey(tester, 'settings-language');
    await tester.tap(find.byKey(const Key('settings-language-en')).last);
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect((await db.loadSettings()).locale, 'en');

    await tapKey(tester, 'settings-privacy');
    expect(find.textContaining('collects no data'), findsOneWidget);
  });
}
