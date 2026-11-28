import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hayalo/l10n/app_localizations.dart';
import 'package:hayalo/src/ui/parent_screen.dart';
import 'package:lesson_core/lesson_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadFonts);

  group('sharing a drawing as a video', () {
    testWidgets('a parent passes the gate and the clip reaches the share '
        'sheet', (tester) async {
      final app = createTestApp()..screen = const Size(390, 1000);
      await app.pump(tester);
      await onboard(tester);
      await drawFish(tester);

      app.clips.gate = Completer<void>();
      await tapLive(tester, 'alive-share');
      await passGate(tester, live: true);
      expect(find.text('Video hazırlanıyor…'), findsOneWidget);
      expect(find.byKey(const Key('clip-progress')), findsOneWidget);
      await screenshot(tester, 'p7_clip_progress');

      app.clips.gate!.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('clip-progress')), findsNothing);
      expect(app.shared, hasLength(1));
      final (file, text) = app.shared.single;
      expect(file.mimeType, 'video/mp4');
      expect(text, 'Kâğıda çizildi, Hayalo ile canlandı.');

      // The clip is drawn on the drawing's own scene, with the tagline.
      final (_, look) = app.clips.made.single;
      expect(look.tagline, 'Çiz, canlansın.');
      expect(look.brand, 'Hayalo');
    });

    testWidgets('a child stopped by the gate shares nothing', (tester) async {
      final app = createTestApp()..screen = const Size(390, 1000);
      await app.pump(tester);
      await onboard(tester);
      await drawFish(tester);

      await tapLive(tester, 'alive-share');
      await tapLive(tester, 'gate-cancel');
      expect(app.clips.made, isEmpty);
      expect(app.shared, isEmpty);
      expect(find.byKey(const Key('alive-world')), findsOneWidget);
    });

    testWidgets('cancelling stops the clip; a failed one says so', (
      tester,
    ) async {
      final app = createTestApp()..screen = const Size(390, 1000);
      await app.pump(tester);
      await onboard(tester);
      await drawFish(tester);

      app.clips.gate = Completer<void>();
      await tapLive(tester, 'alive-share');
      await passGate(tester, live: true);
      await tapLive(tester, 'clip-cancel');
      app.clips.gate!.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('clip-progress')), findsNothing);
      expect(app.shared, isEmpty);

      app.clips
        ..gate = null
        ..file = null;
      await tapLive(tester, 'alive-share');
      await passGate(tester, live: true);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Video hazırlanamadı.'), findsOneWidget);
      expect(app.shared, isEmpty);
    });
  });

  test('every skill of every lesson has a name in every language', () {
    for (final dir in Directory('../../content/lessons').listSync()) {
      for (final lesson
          in (dir as Directory).listSync().whereType<Directory>()) {
        final parsed = decodeLesson(
          File('${lesson.path}/lesson.json').readAsStringSync(),
        ).value!;
        expect(kSkills, containsAll(parsed.skills), reason: parsed.id);
      }
    }
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final id in kSkills) {
        expect(skillName(l10n, id), isNot(id), reason: '$id in $locale');
      }
    }
  });
}
