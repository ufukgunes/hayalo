import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kalemo/src/data/database.dart';
import 'package:kalemo/src/data/content_catalog.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Future<void> onboard(
  WidgetTester tester, {
  String language = 'tr',
  String name = 'Ada',
  bool leftHanded = false,
  List<String> interests = const ['sea'],
}) async {
  await tapKey(tester, 'language-$language');
  await tapKey(tester, 'onboarding-next');
  await tester.enterText(find.byKey(const Key('profile-name')), name);
  await tester.pumpAndSettle();
  await tapKey(tester, 'avatar-octopus');
  if (leftHanded) await tapKey(tester, 'profile-left-handed');
  await tapKey(tester, 'onboarding-next');
  for (final id in interests) {
    await tapKey(tester, 'interest-$id');
  }
  await tapKey(tester, 'onboarding-start');
}

LessonPainter playerPainter(WidgetTester tester) =>
    tester.widget<CustomPaint>(find.byKey(const Key('player-canvas'))).painter!
        as LessonPainter;

void main() {
  setUpAll(loadFonts);

  testWidgets('first launch: onboarding → lesson → done → photo → gallery', (
    tester,
  ) async {
    final app = createTestApp();
    await app.pump(tester);

    // Language. The device language (en) applies until one is chosen.
    expect(find.text('Choose your language'), findsOneWidget);
    await screenshot(tester, '1_language');
    await tapKey(tester, 'language-tr');
    expect(find.text('Kâğıt ve kalemini al!'), findsOneWidget);
    await screenshot(tester, '2_paper');
    await tapKey(tester, 'onboarding-next');

    // Profile: no name, no next.
    expect(find.text('Kim çizecek?'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('onboarding-next')))
          .onPressed,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('profile-name')), 'Ada');
    await tester.pumpAndSettle();
    await tapKey(tester, 'avatar-octopus');
    await screenshot(tester, '3_profile');
    await tapKey(tester, 'onboarding-next');

    // Back keeps what was typed.
    await tapKey(tester, 'onboarding-back');
    expect(find.text('Ada'), findsOneWidget);
    await tapKey(tester, 'onboarding-next');

    await tapKey(tester, 'interest-animals');
    await screenshot(tester, '4_interests');
    await tapKey(tester, 'onboarding-start');

    // Straight into the first lesson of the chosen interest.
    final profile = (await app.database.loadProfiles()).single;
    expect(profile.name, 'Ada');
    expect(profile.avatarId, 'octopus');
    expect(profile.interests, ['animals']);
    expect((await app.database.loadSettings()).onboardingDone, isTrue);
    expect(find.text('cat_01'), findsOneWidget);
    expect(find.text('1 / 9'), findsOneWidget);

    final lesson = app.content.lesson('animals.cat_01')!;
    String instruction(int step) =>
        lesson.steps[step].instruction.resolve('tr');
    expect(find.text(instruction(0)), findsOneWidget);
    expect(playerPainter(tester).frame, const LessonFrame(step: 0));

    // Next step: animates from empty to complete, then waits.
    await tester.tap(find.byKey(const Key('player-next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(playerPainter(tester).frame.step, 1);
    expect(playerPainter(tester).frame.progress, inExclusiveRange(0, 1));
    await screenshot(tester, '5_player');
    await tester.pumpAndSettle();
    expect(playerPainter(tester).frame, const LessonFrame(step: 1));
    expect(find.text('2 / 9'), findsOneWidget);
    expect(find.text(instruction(1)), findsOneWidget);

    // Half speed takes twice as long.
    await tester.tap(find.byKey(const Key('player-speed-0.5')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('player-replay')));
    await tester.pump();
    await tester.pump(Duration(milliseconds: lesson.steps[1].durationMs));
    expect(playerPainter(tester).frame.progress, closeTo(0.5, 0.02));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('player-speed-1.5')));
    await tester.pump();

    await tapKey(tester, 'player-previous');
    expect(find.text('1 / 9'), findsOneWidget);
    expect(find.byKey(const Key('player-done')), findsNothing);

    // Progress is stored as the child advances.
    for (var i = 1; i < lesson.steps.length; i++) {
      await tapKey(tester, 'player-next');
    }
    expect(find.text('9 / 9'), findsOneWidget);
    var progress = (await app.database.loadProgress(profile.id))[lesson.id]!;
    expect(progress.status, LessonStatus.inProgress);
    expect(progress.stepsDone, 8);

    await tapKey(tester, 'player-done');
    expect(find.text('Harikasın, Ada!'), findsOneWidget);
    progress = (await app.database.loadProgress(profile.id))[lesson.id]!;
    expect(progress.status, LessonStatus.done);
    expect(progress.completedAt, isNotNull);
    await screenshot(tester, '6_done');

    // Photo: explanation → parental gate → camera, only the first time.
    await tapKey(tester, 'done-photo');
    expect(find.text('Kamera erişimi'), findsOneWidget);
    await tapKey(tester, 'camera-explain-continue');
    expect(find.text('Sadece yetişkinler'), findsOneWidget);
    await screenshot(tester, '7_gate');

    // A wrong answer keeps the gate closed and asks something new.
    await tester.enterText(find.byKey(const Key('gate-answer')), '1');
    await tester.tap(find.byKey(const Key('gate-ok')));
    await tester.pumpAndSettle();
    expect(find.text('Doğru değil. Bunu dene.'), findsOneWidget);
    expect(app.captures, 0);
    await passGate(tester);

    expect(app.captures, 1);
    expect(find.text('Çizimlerim'), findsOneWidget);
    final artwork = (await app.database.loadArtworks(profile.id)).single;
    expect(artwork.lessonId, lesson.id);
    expect(
      app.photoRoot
          .listSync(recursive: true)
          .whereType<File>()
          .single
          .lengthSync(),
      app.photo!.length,
    );
    expect(find.byKey(Key('artwork-${artwork.id}')), findsOneWidget);
    expect(find.text('cat_01'), findsOneWidget);

    // A drawing made outside a lesson: no explanation or gate any more.
    await tapKey(tester, 'gallery-add');
    expect(app.captures, 2);
    expect(find.text('Kendi çizimim'), findsOneWidget);
    expect(await app.database.loadArtworks(profile.id), hasLength(2));

    // A cancelled capture adds nothing.
    app.photo = null;
    await tapKey(tester, 'gallery-add');
    expect(await app.database.loadArtworks(profile.id), hasLength(2));

    // Let the thumbnails decode (real file I/O) for the screenshot.
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    await screenshot(tester, '8_gallery');
  });

  testWidgets('map: paths unlock one lesson at a time, interests first', (
    tester,
  ) async {
    // Tall enough to build every island of the (lazy) map list.
    final app = createTestApp()..screen = const Size(390, 1600);
    await app.pump(tester);
    await onboard(tester, interests: ['animals']);
    await tapKey(tester, 'player-close');

    // Chosen interest on top.
    expect(
      tester.getTopLeft(find.text('Hayvanlar')).dy,
      lessThan(tester.getTopLeft(find.text('Deniz')).dy),
    );
    // First lesson of each path is open, the rest locked.
    expect(find.byKey(const Key('badge-locked')), findsNWidgets(3));
    expect(find.byKey(const Key('badge-done')), findsNothing);
    await screenshot(tester, '9_map');

    await tapKey(tester, 'lesson-animals.dog_01');
    expect(find.text('Önce bundan önceki çizimi bitir.'), findsOneWidget);
    expect(find.byKey(const Key('player-canvas')), findsNothing);

    // Leaving mid-lesson resumes at the same step.
    await tapKey(tester, 'lesson-animals.cat_01');
    await tapKey(tester, 'player-next');
    await tapKey(tester, 'player-next');
    await tapKey(tester, 'player-close');
    expect(find.byKey(const Key('badge-in-progress')), findsOneWidget);
    await tapKey(tester, 'lesson-animals.cat_01');
    expect(find.text('3 / 9'), findsOneWidget);

    for (var i = 3; i < 9; i++) {
      await tapKey(tester, 'player-next');
    }
    await tapKey(tester, 'player-done');
    await tapKey(tester, 'done-map');
    expect(find.byKey(const Key('badge-done')), findsOneWidget);
    expect(find.byKey(const Key('badge-locked')), findsNWidgets(2));
    await screenshot(tester, '10_map_progress');

    // The next lesson is open now.
    await tapKey(tester, 'lesson-animals.dog_01');
    expect(find.text('dog_01'), findsOneWidget);
    expect(find.text('1 / 9'), findsOneWidget);
  });

  testWidgets('profiles: gate, second child, own progress, restart', (
    tester,
  ) async {
    final app = createTestApp();
    await app.pump(tester);
    await onboard(tester, language: 'en', name: 'Ada', leftHanded: true);

    // Left-handed: the lesson is mirrored.
    expect(playerPainter(tester).style.mirrored, isTrue);
    await tapKey(tester, 'player-next');
    await tapKey(tester, 'player-close');
    expect(find.text('Ada'), findsOneWidget);

    // Adding a profile is for parents.
    await tapKey(tester, 'map-profile');
    expect(find.text('Who is drawing today?'), findsOneWidget);
    await tapKey(tester, 'profile-add');
    await tapKey(tester, 'gate-cancel');
    expect(find.text('New profile'), findsNothing);
    await tapKey(tester, 'profile-add');
    await passGate(tester);
    expect(find.text('New profile'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('profile-name')), 'Can');
    await tester.pumpAndSettle();
    await tapKey(tester, 'avatar-frog');
    await tapKey(tester, 'profile-save');

    // Can starts fresh and right-handed.
    expect(find.text('Can'), findsOneWidget);
    expect(find.byKey(const Key('badge-in-progress')), findsNothing);
    await tapKey(tester, 'lesson-sea.fish_01');
    expect(playerPainter(tester).style.mirrored, isFalse);
    expect(find.text('1 / 9'), findsOneWidget);
    await tapKey(tester, 'player-close');

    // Editing (behind the gate) changes the name.
    await tapKey(tester, 'map-profile');
    await screenshot(tester, '11_profiles');
    final ada = (await app.database.loadProfiles()).first;
    await tapKey(tester, 'profile-edit-${ada.id}');
    await passGate(tester);
    await tester.enterText(find.byKey(const Key('profile-name')), 'Ada Su');
    await tester.pumpAndSettle();
    await tapKey(tester, 'profile-save');
    expect(find.text('Ada Su'), findsOneWidget);
    expect(find.byKey(const Key('badge-in-progress')), findsOneWidget);

    // Restart with two profiles: pick who draws, language is remembered.
    await app.pump(tester);
    expect(find.text('Who is drawing today?'), findsOneWidget);
    await tapKey(tester, 'profile-${ada.id}');
    expect(find.byKey(const Key('badge-in-progress')), findsOneWidget);
    expect(find.text('Sea'), findsOneWidget);
  });

  testWidgets('sound: narration follows the steps and the toggle', (
    tester,
  ) async {
    // Give the second step a Turkish clip only.
    final source = lessonSource(
      'sea.fish_01',
      'Balık',
    ).replaceFirst('"id":"s2"', '"id":"s2","audio":{"tr":"audio/tr/s2.m4a"}');
    final app = createTestApp(
      content: ContentCatalog.fromSources(
        '{"schema":1,"paths":[{"id":"sea","order":1,'
        '"title":{"tr":"Deniz","en":"Sea"},"lessons":["sea.fish_01"]}]}',
        {'sea.fish_01': source},
      ),
    );
    await app.pump(tester);
    await onboard(tester);
    expect(app.content.lesson('sea.fish_01')!.steps[1].audio, isNotEmpty);
    expect(app.narrator.played, isEmpty);

    await tapKey(tester, 'player-next');
    expect(app.narrator.played, [
      'packages/kalemo_content/lessons/sea/fish_01/audio/tr/s2.m4a',
    ]);
    await tapKey(tester, 'player-replay');
    expect(app.narrator.played, hasLength(2));

    await tapKey(tester, 'player-sound');
    expect((await app.database.loadSettings()).soundOn, isFalse);
    await tapKey(tester, 'player-replay');
    expect(app.narrator.played, hasLength(2));

    await tapKey(tester, 'player-sound');
    expect(app.narrator.played, hasLength(3));
  });

  testWidgets('no lessons: the map says so instead of breaking', (
    tester,
  ) async {
    final app = createTestApp(
      content: ContentCatalog.fromSources('not json', const {}),
    );
    await app.pump(tester);
    await onboard(tester, language: 'en');
    expect(find.text('No drawings to learn yet.'), findsOneWidget);
  });
}
