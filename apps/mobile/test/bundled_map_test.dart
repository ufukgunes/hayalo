import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hayalo/src/data/content_catalog.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('the bundled content at launch: four paths for everyone and a '
      'Turkish one, each with its first lesson free', (tester) async {
    final content = (await tester.runAsync(
      () => ContentCatalog.load(rootBundle, today: DateTime(2026, 12, 20)),
    ))!;
    const sizes = {
      'sea': 15,
      'animals': 15,
      'cute': 15,
      'turkiye': 7,
      'dinosaurs': 10,
    };
    expect(content.paths.map((p) => p.id), sizes.keys);
    for (final path in content.paths) {
      expect(path.lessons, hasLength(sizes[path.id]), reason: path.id);
      expect(content.lesson(path.lessons.first)!.free, isTrue);
    }
    // The dinosaurs live in their own scene, the plesiosaurus in the sea.
    expect(content.animFor('dinosaurs.trex_01').scene, 'valley');
    expect(content.animFor('dinosaurs.plesiosaurus_01').scene, 'ocean');
    // The culture path is for Turkish only.
    expect(content.pathsFor('tr').map((p) => p.id), contains('turkiye'));
    expect(content.pathsFor('ja').map((p) => p.id), isNot(contains('turkiye')));

    final app = createTestApp(content: content)..screen = const Size(390, 2400);
    await app.pump(tester);
    await onboard(tester, interests: const ['animals']);
    await tapKey(tester, 'player-close');
    expect(find.byKey(const Key('lesson-animals.cat_01')), findsOneWidget);
    await screenshot(tester, 'p7_map_bundled');
    await tester.scrollUntilVisible(
      find.byKey(const Key('lesson-cute.apple_01')),
      300,
    );
    expect(find.byKey(const Key('lesson-cute.apple_01')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('lesson-turkiye.simit_01')),
      300,
    );
    await screenshot(tester, 'p7_map_turkiye');
    await tester.scrollUntilVisible(
      find.byKey(const Key('lesson-dinosaurs.trex_01')),
      300,
    );
    await screenshot(tester, 'p7_map_dinosaurs');

    // Dino Valley: the dinosaurs wait there as shadows (not the plesiosaur).
    GoRouter.of(
      tester.element(find.byKey(const Key('lesson-dinosaurs.trex_01'))),
    ).go('/world?scene=valley');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('shadow-dinosaurs.egg_01')), findsOneWidget);
    expect(
      find.byKey(const Key('shadow-dinosaurs.plesiosaurus_01')),
      findsNothing,
    );
    expect(find.byKey(const Key('scene-valley')), findsOneWidget);
    // The packs to come have no scene yet.
    expect(find.byKey(const Key('scene-space')), findsNothing);
    await screenshot(tester, 'p7_world_valley');
  });

  testWidgets('monthly packs come out on their day: space, then fairy tales', (
    tester,
  ) async {
    Future<ContentCatalog> on(DateTime day) async => (await tester.runAsync(
      () => ContentCatalog.load(rootBundle, today: day),
    ))!;
    List<String> ids(ContentCatalog c) => [for (final p in c.paths) p.id];

    final launch = await on(DateTime(2027, 1, 14));
    expect(ids(launch), isNot(contains('space')));
    expect(launch.lesson('space.star_01'), isNull);
    final january = await on(DateTime(2027, 1, 15));
    expect(ids(january), contains('space'));
    expect(ids(january), isNot(contains('fairy')));
    final content = await on(DateTime(2027, 2, 15));
    expect(ids(content).sublist(5), ['space', 'fairy']);
    for (final id in ['space', 'fairy']) {
      final path = content.paths.firstWhere((p) => p.id == id);
      expect(path.lessons, hasLength(10), reason: id);
      expect(content.lesson(path.lessons.first)!.free, isTrue, reason: id);
    }
    expect(content.animFor('space.astronaut_01').scene, 'space');
    expect(content.animFor('fairy.dragon_01').scene, 'fairyland');

    // Once out, onboarding offers them and My World has their scenes.
    final app = createTestApp(content: content)..screen = const Size(390, 1400);
    await app.pump(tester);
    await onboard(tester, interests: const ['space']);
    expect(find.byKey(const Key('player-canvas')), findsOneWidget);
    await tapKey(tester, 'player-close');
    for (final (scene, shadow) in [
      ('space', 'space.star_01'),
      ('fairyland', 'fairy.wand_01'),
    ]) {
      GoRouter.of(
        tester.element(find.byKey(const Key('map-gallery'))),
      ).go('/world?scene=$scene');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(Key('shadow-$shadow')), findsOneWidget);
      await screenshot(tester, 'p7_world_$scene');
      GoRouter.of(tester.element(find.byKey(Key('scene-$scene')))).go('/');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
  });

  for (final (lang, title) in [('ar', 'سمكة'), ('ja', 'さかな')]) {
    testWidgets('the app in $lang: its own words, lessons included', (
      tester,
    ) async {
      final content = (await tester.runAsync(
        () => ContentCatalog.load(rootBundle),
      ))!;
      final app = createTestApp(content: content)
        ..screen = const Size(390, 900);
      await app.pump(tester);
      await onboard(tester, language: lang);
      // The first lesson, in the language chosen.
      expect(find.text(title), findsWidgets);
      await screenshot(tester, 'p7_player_$lang');
      await tapKey(tester, 'player-close');
      final rtl = Directionality.of(
        tester.element(find.byKey(const Key('quest-card'))),
      );
      expect(rtl, lang == 'ar' ? TextDirection.rtl : TextDirection.ltr);
      await screenshot(tester, 'p7_map_$lang');
    });
  }
}
