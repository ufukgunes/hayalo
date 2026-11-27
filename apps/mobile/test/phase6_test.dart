import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:kalemo/src/data/database.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadFonts);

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
}
