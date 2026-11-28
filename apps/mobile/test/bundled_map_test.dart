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
    expect(content.paths.map((p) => p.id), ['sea', 'animals', 'cute']);
    for (final path in content.paths) {
      expect(path.lessons, hasLength(15), reason: path.id);
      expect(content.lesson(path.lessons.first)!.free, isTrue);
    }

    final app = createTestApp(content: content)
      ..screen = const Size(390, 2400);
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
  });
}
