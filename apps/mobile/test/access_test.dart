import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayalo/src/data/database.dart';
import 'package:hayalo/src/data/photo_store.dart';
import 'package:hayalo/src/state/access.dart';
import 'package:hayalo/src/state/app_state.dart';

import 'support.dart';

void main() {
  test('ISO week keys, including the edges of the year', () {
    expect(isoWeekKey(DateTime(2026, 11, 27)), '2026-W48');
    expect(isoWeekKey(DateTime(2026, 11, 23)), '2026-W48'); // Monday
    expect(isoWeekKey(DateTime(2026, 11, 29)), '2026-W48'); // Sunday
    expect(isoWeekKey(DateTime(2026, 11, 30)), '2026-W49');
    // 2026 starts on a Thursday, so it has 53 weeks.
    expect(isoWeekKey(DateTime(2027)), '2026-W53');
    expect(isoWeekKey(DateTime(2024, 12, 30)), '2025-W01');
    expect(dateKey(DateTime(2026, 3, 7)), '2026-03-07');
  });

  test('free lessons: first of each path, marked free, one per week', () {
    final paid = testCatalog(paid: true);
    final free = {
      for (final p in paid.paths)
        for (final l in paid.lessonsOf(p))
          if (isFreeLesson(paid, l)) l.id,
    };
    expect(free, {'sea.fish_01', 'animals.cat_01'});

    const paidIds = {'sea.crab_01', 'sea.whale_01', 'animals.dog_01'};
    final weeks = {
      for (var w = 1; w <= 20; w++)
        pickWeeklyFree(paid, '2026-W${w.toString().padLeft(2, '0')}'),
    };
    expect(paidIds.containsAll(weeks), isTrue);
    expect(weeks.length, greaterThan(1), reason: 'it rotates');
    expect(pickWeeklyFree(paid, '2026-W48'), pickWeeklyFree(paid, '2026-W48'));
    expect(pickWeeklyFree(testCatalog(), '2026-W48'), isNull);
  });

  test('purchases: active or not expired', () {
    final now = DateTime(2026, 11, 27);
    Entitlement e(String state, [DateTime? expires]) => Entitlement(
      productId: 'p',
      state: state,
      expiresAt: expires,
      lastVerifiedAt: now,
    );
    expect(hasFullAccess(const [], now), isFalse);
    expect(hasFullAccess([e('active')], now), isTrue);
    expect(hasFullAccess([e('expired')], now), isFalse);
    expect(hasFullAccess([e('active', DateTime(2026, 12))], now), isTrue);
    expect(hasFullAccess([e('active', DateTime(2026, 11))], now), isFalse);
  });

  test('the weekly gift opens a lesson the path has not reached', () {
    final content = testCatalog(paid: true);
    final normal = lessonStatuses(content, const {});
    expect(normal['sea.whale_01'], LessonStatus.locked);
    final gift = lessonStatuses(content, const {}, weeklyFree: 'sea.whale_01');
    expect(gift['sea.whale_01'], LessonStatus.available);
    expect(gift['sea.crab_01'], LessonStatus.locked);
  });

  test('stats, world and purchases are stored', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final tmp = Directory.systemTemp.createTempSync('hayalo_access_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final now = DateTime(2026, 11, 27, 9);
    final content = testCatalog(paid: true);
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
    final id = (await app.saveProfile(
      name: 'Ada',
      avatarId: 'fox',
      ageBand: '7-8',
      leftHanded: false,
    ))!;

    // The week's gift is chosen once and kept.
    final grant = await db.select(db.freeLessonGrants).getSingle();
    expect(grant.weekKey, '2026-W48');
    expect(c.read(appProvider).weeklyFree, grant.lessonId);

    await app.addActiveTime(const Duration(minutes: 3));
    await app.addActiveTime(const Duration(minutes: 3));
    await app.addActiveTime(const Duration(milliseconds: 400)); // a tap
    await app.addActiveTime(const Duration(hours: 5)); // left lying
    await app.completeLesson('sea.fish_01', 9);
    final stats = await db.loadStats(id, '2026-11-21');
    expect(stats.single.date, '2026-11-27');
    expect(stats.single.seconds, 360 + 3600);
    expect(stats.single.lessonsDone, 1);

    final artwork = (await app.addPhoto(samplePhoto()))!;
    final item = (await app.placeInWorld(artwork.id, 'ocean'))!;
    expect(item.x, inInclusiveRange(0.15, 0.85));
    expect(await app.placeInWorld(artwork.id, 'room'), item, reason: 'stays');
    await app.moveInWorld(artwork.id, 2, -1);
    expect((await db.loadWorld(id))[artwork.id]!.x, 0.95);
    expect((await db.loadWorld(id))[artwork.id]!.y, 0.1);

    final crab = content.lesson('sea.crab_01')!;
    final giftOrCrab = c.read(appProvider).weeklyFree == crab.id;
    expect(app.needsPurchase(crab), !giftOrCrab);
    expect(app.needsPurchase(content.lesson('sea.fish_01')!), isFalse);
    await app.setEntitlement('family_yearly', active: true);
    expect(c.read(appProvider).fullAccess, isTrue);
    expect(app.needsPurchase(crab), isFalse);
    await app.setEntitlement('family_yearly', active: false);
    expect(c.read(appProvider).fullAccess, isFalse);
  });
}
