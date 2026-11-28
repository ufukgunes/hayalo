import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:hayalo/src/data/database.dart';
import 'package:hayalo/src/data/photo_store.dart';
import 'package:hayalo/src/ui/art_book.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Pages in a PDF the `pdf` package wrote.
int pdfPages(List<int> bytes) =>
    RegExp(r'/Type\s*/Page[^s]').allMatches(String.fromCharCodes(bytes)).length;

void main() {
  setUpAll(loadFonts);

  const text = ArtBookText(
    title: 'Ada',
    subtitle: '2026 çizimleri',
    summary: '3 çizim',
    closing: 'Çizmeye devam!',
    tagline: 'Çiz, canlansın.',
  );

  testWidgets('the book: a cover, two drawings a page, and a last page; '
      'drawings whose files are gone are left out', (tester) async {
    final root = Directory.systemTemp.createTempSync('hayalo_book_');
    addTearDown(() => root.deleteSync(recursive: true));
    final store = PhotoStore(root);
    final texture = img.Image(width: 200, height: 150, numChannels: 4);
    img.fillCircle(
      texture,
      x: 100,
      y: 75,
      radius: 60,
      color: img.ColorRgba8(40, 90, 220, 255),
    );
    store.file('photos/p1/1_tex.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(img.encodePng(texture));
    store.file('photos/p1/2.jpg').writeAsBytesSync(samplePhoto());
    Artwork artwork(int id, {String? texture, String photo = 'x.jpg'}) =>
        Artwork(
          id: id,
          profileId: 1,
          photoPath: photo,
          texturePath: texture,
          createdAt: DateTime(2026, 3, id),
        );
    final pages = [
      ArtBookPage(
        artwork(1, texture: 'photos/p1/1_tex.png'),
        caption: 'Balık',
        date: '1 Mart 2026',
      ),
      ArtBookPage(
        artwork(2, photo: 'photos/p1/2.jpg'),
        caption: 'Kendi çizimim',
        date: '2 Mart 2026',
      ),
      ArtBookPage(artwork(3), caption: 'Kayıp', date: '3 Mart 2026'),
    ];
    final maker = DeviceArtBookMaker(
      store: store,
      bundle: rootBundle,
      directory: () async => root,
    );
    final file = await tester.runAsync(() => maker.make(pages, text));

    expect(file!.mimeType, 'application/pdf');
    final bytes = File(file.path).readAsBytesSync();
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    // Cover, one page with the two drawings found, the last page.
    expect(pdfPages(bytes), 3);
    // The photo was made small: the book stays light.
    expect(bytes.length, lessThan(2 * 1024 * 1024));
    Directory('build/art_book').createSync(recursive: true);
    File('build/art_book/sample.pdf').writeAsBytesSync(bytes);
  });

  testWidgets('nothing on disk: no book', (tester) async {
    final root = Directory.systemTemp.createTempSync('hayalo_book_');
    addTearDown(() => root.deleteSync(recursive: true));
    final maker = DeviceArtBookMaker(
      store: PhotoStore(root),
      directory: () async => root,
    );
    final page = ArtBookPage(
      Artwork(
        id: 1,
        profileId: 1,
        photoPath: 'gone.jpg',
        createdAt: DateTime(2026),
      ),
      caption: '',
      date: '',
    );
    expect(await tester.runAsync(() => maker.make([page], text)), isNull);
  });

  testWidgets('a parent makes the art book of a year and shares it', (
    tester,
  ) async {
    final app = createTestApp()..screen = const Size(390, 1600);
    await app.pump(tester);
    await onboard(tester);
    final db = app.database;
    final ada = (await db.loadProfiles()).single;
    for (final (i, day) in [
      DateTime(2025, 12, 30),
      DateTime(2026, 1, 5),
      DateTime(2026, 2, 9),
    ].indexed) {
      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              profileId: ada.id,
              lessonId: Value(i == 1 ? null : 'sea.fish_01'),
              photoPath: 'photos/missing.jpg',
              createdAt: day,
            ),
          );
    }
    await app.pump(tester);
    await tapKey(tester, 'map-parent');
    await passGate(tester);
    expect(find.byKey(const Key('parent-art-book-2025')), findsOneWidget);
    await screenshot(tester, 'p7_parent_art_book');

    await tapKey(tester, 'parent-art-book-2026');
    final (pages, text) = app.books.made.single;
    expect(text.title, 'Ada');
    expect(text.subtitle, '2026 çizimleri');
    expect(text.summary, '2 çizim');
    // Oldest first, with the lesson's title or "my own drawing".
    expect(pages.map((p) => p.caption), ['Kendi çizimim', 'fish_01']);
    expect(pages.first.date, '5 Ocak 2026');
    expect(find.byKey(const Key('art-book-progress')), findsNothing);
    final (file, shareText) = app.shared.single;
    expect(file.mimeType, 'application/pdf');
    expect(shareText, 'Hayalo ile çizilmiş bir yıl.');
  });
}
