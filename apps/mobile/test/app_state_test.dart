import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayalo/src/data/content_catalog.dart';
import 'package:hayalo/src/data/database.dart';
import 'package:hayalo/src/data/photo_store.dart';
import 'package:hayalo/src/state/app_state.dart';

import 'support.dart';

Future<ProviderContainer> container(
  AppDatabase db,
  Directory photos, {
  DateTime Function()? clock,
}) async {
  final c = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      contentProvider.overrideWithValue(testCatalog()),
      photoStoreProvider.overrideWithValue(PhotoStore(photos)),
      initialAppStateProvider.overrideWithValue(await loadAppState(db)),
      if (clock != null) clockProvider.overrideWithValue(clock),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('hayalo_state_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('lesson statuses follow the path order', () {
    final content = testCatalog();
    LessonProgress row(String id, LessonStatus status) => LessonProgress(
      profileId: 1,
      lessonId: id,
      status: status,
      stepsDone: 0,
    );

    expect(lessonStatuses(content, const {}), {
      'sea.fish_01': LessonStatus.available,
      'sea.crab_01': LessonStatus.locked,
      'sea.whale_01': LessonStatus.locked,
      'animals.cat_01': LessonStatus.available,
      'animals.dog_01': LessonStatus.locked,
    });
    final later = lessonStatuses(content, {
      'sea.fish_01': row('sea.fish_01', LessonStatus.done),
      'sea.crab_01': row('sea.crab_01', LessonStatus.inProgress),
    });
    expect(later['sea.fish_01'], LessonStatus.done);
    expect(later['sea.crab_01'], LessonStatus.inProgress);
    expect(later['sea.whale_01'], LessonStatus.locked);
    expect(later['animals.dog_01'], LessonStatus.locked);
  });

  test('everything survives a restart (database on disk)', () async {
    final file = File('${tmp.path}/hayalo.sqlite');
    var now = DateTime(2026, 11, 26, 10);

    var db = AppDatabase(NativeDatabase(file));
    var c = await container(db, tmp, clock: () => now);
    var app = c.read(appProvider.notifier);
    expect(c.read(appProvider).settings.onboardingDone, isFalse);
    expect(c.read(appProvider).settings.locale, isNull);

    await app.setLocale('tr');
    final id = await app.saveProfile(
      name: '  Ada ',
      avatarId: 'owl',
      ageBand: '7-8',
      leftHanded: true,
      interests: ['sea', 'cute'],
    );
    await app.completeOnboarding();
    await app.recordStep('sea.fish_01', 4);
    await app.completeLesson('sea.fish_01', 9);
    await app.recordStep('sea.crab_01', 2);
    await app.setSoundOn(false);
    final first = await app.addPhoto(samplePhoto(), lessonId: 'sea.fish_01');
    now = now.add(const Duration(days: 1));
    final second = await app.addPhoto(samplePhoto());
    expect(c.read(appProvider).artworks.map((a) => a.id), [
      second!.id,
      first!.id,
    ]);

    // Finishing again keeps the first completion date; a finished lesson
    // does not fall back to "in progress".
    await app.completeLesson('sea.fish_01', 9);
    await app.recordStep('sea.fish_01', 1);
    c.dispose();
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    c = await container(db, tmp);
    app = c.read(appProvider.notifier);
    final state = c.read(appProvider);
    expect(state.settings.locale, 'tr');
    expect(state.settings.onboardingDone, isTrue);
    expect(state.settings.soundOn, isFalse);
    // A single profile is selected automatically.
    expect(state.activeProfileId, id);
    final profile = state.activeProfile!;
    expect(profile.name, 'Ada');
    expect(profile.leftHanded, isTrue);
    expect(profile.interests, ['sea', 'cute']);
    expect(state.progress['sea.fish_01']!.status, LessonStatus.done);
    expect(
      state.progress['sea.fish_01']!.completedAt,
      DateTime(2026, 11, 26, 10),
    );
    expect(state.progress['sea.crab_01']!.stepsDone, 2);
    expect(state.artworks, hasLength(2));
    expect(state.artworks.first.lessonId, isNull);
    for (final a in state.artworks) {
      expect(a.photoPath, startsWith('photos/p$id/'));
      expect(
        c.read(photoStoreProvider).file(a.photoPath).lengthSync(),
        samplePhoto().length,
      );
    }
  });

  test(
    'profiles: at most five, blank names rejected, data kept apart',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final c = await container(db, tmp);
      final app = c.read(appProvider.notifier);

      Future<int?> add(String name) => app.saveProfile(
        name: name,
        avatarId: 'fox',
        ageBand: '5-6',
        leftHanded: false,
      );

      expect(await add('   '), isNull);
      final ids = [for (var i = 1; i <= 5; i++) (await add('Kid $i'))!];
      expect(await add('Kid 6'), isNull);
      expect(c.read(appProvider).profiles, hasLength(5));
      expect(c.read(appProvider).activeProfileId, ids.last);

      await app.recordStep('sea.fish_01', 3);
      await app.addPhoto(samplePhoto());
      await app.selectProfile(ids.first);
      expect(c.read(appProvider).progress, isEmpty);
      expect(c.read(appProvider).artworks, isEmpty);
      await app.selectProfile(ids.last);
      expect(c.read(appProvider).progress.keys, ['sea.fish_01']);
      expect(c.read(appProvider).artworks, hasLength(1));

      // Editing keeps interests unless they are given.
      await app.saveProfile(
        id: ids.last,
        name: 'Deniz',
        avatarId: 'cat',
        ageBand: '9-10',
        leftHanded: true,
      );
      final edited = c.read(appProvider).activeProfile!;
      expect(edited.name, 'Deniz');
      expect(edited.ageBand, '9-10');
      expect(c.read(appProvider).profiles, hasLength(5));
    },
  );

  group('content', () {
    test('the bundled catalog loads from the app assets', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final content = await ContentCatalog.load(rootBundle);
      expect(content.paths.map((p) => p.id), contains('sea'));
      final fish = content.lesson('sea.fish_01')!;
      expect(fish.title.resolve('tr'), 'Balık');
      expect(content.geometry('sea.fish_01')!.steps, hasLength(9));
      expect(content.firstLessonFor(const []), 'sea.fish_01');
    });

    test('every lesson on disk is bundled and listed in a path', () {
      const root = '../../content';
      final pubspec = File('$root/pubspec.yaml').readAsStringSync();
      final paths = File('$root/paths.json').readAsStringSync();
      final lessons = Directory('$root/lessons')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.uri.pathSegments.last == 'lesson.json');
      expect(lessons, isNotEmpty);
      for (final file in lessons) {
        final segments = file.parent.uri.pathSegments
            .where((s) => s.isNotEmpty)
            .toList();
        final name = segments.last;
        final path = segments[segments.length - 2];
        expect(
          pubspec,
          contains('- lessons/$path/$name/\n'),
          reason: 'add the folder to content/pubspec.yaml',
        );
        expect(paths, contains('"$path.$name"'));
        // Narration folders need their own asset entries.
        final audio = Directory('${file.parent.path}/audio');
        if (!audio.existsSync()) continue;
        for (final lang in audio.listSync().whereType<Directory>()) {
          final code = lang.uri.pathSegments.where((s) => s.isNotEmpty).last;
          expect(pubspec, contains('- lessons/$path/$name/audio/$code/\n'));
        }
      }
    });

    test('broken, foreign and newer-schema lessons are hidden', () {
      final newer = jsonDecode(lessonSource('sea.new_01', 'New')) as Map;
      newer['schema'] = 99;
      final content = ContentCatalog.fromSources(
        jsonEncode({
          'schema': 1,
          'paths': [
            {
              'id': 'sea',
              'order': 1,
              'title': {'tr': 'Deniz', 'en': 'Sea'},
              'lessons': [
                'sea.missing_01',
                'sea.broken_01',
                'sea.new_01',
                'sea.wrong_01',
                'sea.fish_01',
              ],
            },
            {
              'id': 'cute',
              'order': 2,
              'title': {'tr': 'Sevimli', 'en': 'Cute'},
              'lessons': ['cute.gone_01'],
            },
          ],
        }),
        {
          'sea.broken_01': '{"schema": 1',
          'sea.new_01': jsonEncode(newer),
          // File content belongs to another lesson id.
          'sea.wrong_01': lessonSource('sea.other_01', 'Other'),
          'sea.fish_01': fishSource(),
        },
      );
      expect(content.paths.first.lessons, ['sea.fish_01']);
      expect(content.paths.last.lessons, isEmpty);
      expect(content.lesson('sea.new_01'), isNull);
      // An interest without lessons falls back to a path that has some.
      expect(content.firstLessonFor(const ['cute']), 'sea.fish_01');
      expect(
        ContentCatalog.fromSources('{}', const {}).firstLessonFor(const []),
        isNull,
      );
    });
  });

  test('tr and en ARB files have the same messages', () {
    Map<String, Object?> arb(String locale) =>
        jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
            as Map<String, Object?>;
    Set<String> keys(Map<String, Object?> m) => {
      for (final k in m.keys)
        if (!k.startsWith('@')) k,
    };
    final en = arb('en');
    final tr = arb('tr');
    expect(keys(tr), keys(en));
    for (final k in keys(en)) {
      // Only the tens/ones joiner may be a lone space (Turkish).
      if (k != 'gateTensJoin') {
        expect((tr[k]! as String).trim(), isNotEmpty, reason: k);
      }
      // Same placeholders in both languages.
      Set<String> holes(Object? v) => {
        for (final m in RegExp(r'\{(\w+)\}').allMatches(v! as String))
          m.group(1)!,
      };
      expect(holes(tr[k]), holes(en[k]), reason: k);
    }
  });
}
