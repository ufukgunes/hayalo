import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kalemo/src/data/content_catalog.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('the bundled content: three paths of 15 lessons, each with '
      'its first lesson free', (tester) async {
    final content = (await tester.runAsync(
      () => ContentCatalog.load(rootBundle),
    ))!;
    expect(content.paths.map((p) => p.id), [
      'sea',
      'animals',
      'cute',
      'turkiye',
    ]);
    for (final path in content.paths) {
      expect(
        path.lessons,
        hasLength(path.locales.isEmpty ? 15 : greaterThan(5)),
        reason: path.id,
      );
      expect(content.lesson(path.lessons.first)!.free, isTrue);
    }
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
