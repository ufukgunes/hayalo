import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayalo/src/data/database.dart';
import 'package:hayalo/src/state/access.dart';
import 'package:hayalo/src/state/quests.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Artwork drawing({
  String? lesson,
  String tier = 'regions',
  DateTime? at,
  int id = 1,
}) => Artwork(
  id: id,
  profileId: 1,
  lessonId: lesson,
  photoPath: 'p.jpg',
  animTier: tier,
  createdAt: at ?? DateTime(2026, 11, 28, 10),
);

DailyQuest quest(String day, {String? lesson, int? artworkId}) =>
    DailyQuest(profileId: 1, day: day, lessonId: lesson, artworkId: artworkId);

void main() {
  setUpAll(loadFonts);

  group('the daily task', () {
    final content = testCatalog();
    String? pick(
      String day, {
      Set<String> done = const {},
      Set<String>? open,
    }) => pickQuestLesson(
      content: content,
      paths: content.paths,
      profileId: 1,
      day: day,
      open: (l) => open?.contains(l.id) ?? true,
      done: done,
    );
    final days = [
      for (var d = 1; d <= 30; d++) '2026-11-${'$d'.padLeft(2, '0')}',
    ];

    test(
      'is the same all day, and some days a drawing of the child\'s own',
      () {
        for (final day in days) {
          expect(pick(day), pick(day));
        }
        expect(days.map(pick), contains(null));
        expect(days.map(pick), contains('sea.fish_01'));
      },
    );

    test('is always a lesson the child may draw', () {
      for (final day in days) {
        final id = pick(day, open: {'sea.crab_01'});
        expect(id, anyOf(isNull, 'sea.crab_01'));
      }
      for (final day in days) {
        expect(pick(day, open: const {}), isNull);
      }
    });

    test('is the next lesson, or on some days one to draw again', () {
      final picks = days
          .map((d) => pick(d, done: {'sea.fish_01'}))
          .whereType<String>()
          .toSet();
      expect(picks, containsAll(['sea.crab_01', 'sea.fish_01']));
    });

    test('is done only by a drawing of that day, that lesson, that came '
        'alive', () {
      final q = quest('2026-11-28', lesson: 'sea.fish_01');
      expect(questDoneBy(q, drawing(lesson: 'sea.fish_01')), isTrue);
      expect(
        questDoneBy(q, drawing(lesson: 'sea.fish_01', tier: 'wholeBody')),
        isTrue,
      );
      // A photo of something else (only a sticker), another day, another
      // lesson, a free drawing: not done.
      expect(
        questDoneBy(q, drawing(lesson: 'sea.fish_01', tier: 'sticker')),
        isFalse,
      );
      expect(
        questDoneBy(
          q,
          drawing(lesson: 'sea.fish_01', at: DateTime(2026, 11, 27, 23)),
        ),
        isFalse,
      );
      expect(questDoneBy(q, drawing(lesson: 'sea.crab_01')), isFalse);
      expect(questDoneBy(q, drawing()), isFalse);
      expect(questDoneBy(quest('2026-11-28'), drawing()), isTrue);
    });

    test('counts days in a row; today not yet done does not break it', () {
      final quests = {
        for (final d in ['2026-11-25', '2026-11-26', '2026-11-27'])
          d: quest(d, artworkId: 1),
        '2026-11-28': quest('2026-11-28'),
      };
      expect(questStreak(quests, DateTime(2026, 11, 28, 9)), 3);
      quests['2026-11-28'] = quest('2026-11-28', artworkId: 2);
      expect(questStreak(quests, DateTime(2026, 11, 28, 20)), 4);
      expect(questStreak(quests, DateTime(2026, 11, 30)), 0);
    });
  });

  test('badges come from drawings that came alive, tasks, paths and the '
      'world', () {
    final content = testCatalog();
    Set<String> earned({
      List<Artwork> artworks = const [],
      Map<String, DailyQuest> quests = const {},
      Map<String, LessonProgress> progress = const {},
      int world = 0,
    }) => earnedBadges(
      content: content,
      artworks: artworks,
      quests: quests,
      progress: progress,
      worldItems: world,
    );

    expect(earned(), isEmpty);
    expect(earned(artworks: [drawing(tier: 'sticker')]), isEmpty);
    expect(earned(artworks: [drawing()]), {'first_drawing'});
    expect(
      earned(artworks: [for (var i = 0; i < 5; i++) drawing(id: i)]),
      containsAll(['first_drawing', 'drawings_5', 'own_3']),
    );
    expect(
      earned(
        quests: {
          for (var d = 1; d <= 3; d++) '2026-11-0$d': quest('x', artworkId: d),
        },
      ),
      {'quests_3'},
    );
    expect(earned(world: 10), {'world_10'});
    LessonProgress done(String id) => LessonProgress(
      profileId: 1,
      lessonId: id,
      status: LessonStatus.done,
      stepsDone: 9,
    );
    expect(
      earned(
        progress: {
          for (final id in ['animals.cat_01', 'animals.dog_01']) id: done(id),
        },
      ),
      {'path_animals'},
    );
    expect(allBadges(content, 'tr'), containsAll(['path_sea', 'path_animals']));
  });

  testWidgets('a task done with a drawing that came alive: celebrated, '
      'ticked on the map, and the first badge on the shelf', (tester) async {
    final app = createTestApp()..screen = const Size(390, 1000);
    await app.pump(tester);
    await onboard(tester);
    final db = app.database;
    final profile = (await db.loadProfiles()).single;
    // Today's task is the fish; the paywall was offered already.
    await db
        .into(db.dailyQuests)
        .insertOnConflictUpdate(
          DailyQuestsCompanion.insert(
            profileId: profile.id,
            day: dateKey(DateTime.now()),
            lessonId: const Value('sea.fish_01'),
          ),
        );
    await db.updateSettings(
      const AppSettingsEntriesCompanion(paywallShown: Value(true)),
    );
    await app.pump(tester);

    expect(find.text('Bugünün çizimi: fish_01'), findsOneWidget);
    expect(find.byKey(const Key('quest-start')), findsOneWidget);
    await screenshot(tester, 'p7_quest');

    await tapKey(tester, 'quest-start');
    await drawFish(tester);
    expect(find.text('Günün görevini tamamladın!'), findsOneWidget);
    expect(find.text('Yeni rozet: İlk çizim'), findsOneWidget);
    await screenshot(tester, 'p7_alive_celebration');

    await tapLive(tester, 'alive-continue');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quest-done')), findsOneWidget);

    await tapKey(tester, 'map-badges');
    final shelf = find.byKey(const Key('badge-first_drawing'));
    expect(
      find.descendant(of: shelf, matching: find.text('İlk çizimin canlandı.')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('badge-drawings_5')),
        matching: find.text('Henüz değil'),
      ),
      findsOneWidget,
    );
    await screenshot(tester, 'p7_badges');
  });

  test('a schema 4 database upgrades and keeps its data', () async {
    final dir = Directory.systemTemp.createTempSync('hayalo_db_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/hayalo.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.loadSettings();
    await db.updateSettings(
      const AppSettingsEntriesCompanion(reviewAsked: Value(true)),
    );
    await db.customStatement('DROP TABLE daily_quests');
    await db.customStatement('DROP TABLE earned_badges');
    await db.customStatement('PRAGMA user_version = 4');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    expect((await db.loadSettings()).reviewAsked, isTrue);
    expect(await db.loadQuests(1), isEmpty);
    expect(await db.loadBadges(1), isEmpty);
    await db.close();
  });
}
