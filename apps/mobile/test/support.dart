import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayalo/l10n/app_localizations.dart';
import 'package:hayalo/src/app.dart';
import 'package:hayalo/src/data/clip_writer.dart';
import 'package:hayalo/src/data/content_catalog.dart';
import 'package:hayalo/src/data/database.dart';
import 'package:hayalo/src/data/purchases.dart';
import 'package:hayalo/src/state/app_state.dart';
import 'package:hayalo/src/ui/art_book.dart';
import 'package:hayalo/src/ui/clip_maker.dart';
import 'package:hayalo/src/ui/parent_gate.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paper_pipeline/paper_pipeline.dart';

const String fishDir = '../../content/lessons/sea/fish_01';

String fishSource() => File('$fishDir/lesson.json').readAsStringSync();

/// The fish lesson under another id/title: enough to fill a test map.
String lessonSource(
  String id,
  String title, {
  int order = 1,
  bool free = true,
}) {
  final json = jsonDecode(fishSource()) as Map<String, Object?>;
  json['free'] = free;
  json['id'] = id;
  json['path'] = id.split('.').first;
  json['order'] = order;
  json['title'] = {'tr': title, 'en': '$title (en)'};
  return jsonEncode(json);
}

/// A store that sells instantly and remembers what was bought.
class FakeStore implements PurchaseService {
  final StreamController<PurchaseUpdate> _updates =
      StreamController.broadcast();
  final StreamController<PurchaseEnd> _ended = StreamController.broadcast();
  final List<String> bought = [];

  /// How the next purchases end instead of being bought.
  PurchaseEnd? end;

  @override
  Stream<PurchaseEnd> get ended => _ended.stream;
  bool available = true;

  /// Whether the store still offers this family the yearly plan's trial.
  bool trial = true;

  @override
  Future<List<StoreProduct>> loadProducts() async => available
      ? [
          const StoreProduct(
            id: 'family_monthly',
            title: 'Monthly',
            price: '₺99,99',
          ),
          StoreProduct(
            id: 'family_yearly',
            title: 'Yearly',
            price: '₺499,99',
            freeTrial: trial,
          ),
          const StoreProduct(
            id: 'family_lifetime',
            title: 'Lifetime',
            price: '₺999,99',
          ),
        ]
      : const [];

  @override
  Future<bool> buy(String productId) async {
    if (end case final end?) {
      _ended.add(end);
      return true; // Like the App Store: started, then nothing came of it.
    }
    bought.add(productId);
    _updates.add(PurchaseUpdate(productId: productId, active: true));
    return true;
  }

  @override
  Future<void> restore() async {
    for (final id in bought) {
      _updates.add(PurchaseUpdate(productId: id, active: true));
    }
  }

  /// The App Store's offer code sheet: off unless a test turns it on.
  bool codes = false;
  int redeemSheets = 0;

  @override
  bool get canRedeemCode => codes;

  @override
  Future<void> redeemCode() async => redeemSheets++;

  @override
  Stream<PurchaseUpdate> get updates => _updates.stream;

  @override
  void dispose() {
    unawaited(_updates.close());
    unawaited(_ended.close());
  }
}

/// Two paths: sea (3 lessons) and animals (2 lessons). With [paid], only
/// the first lesson of each path is free.
ContentCatalog testCatalog({bool paid = false}) {
  const paths = {
    'sea': ['sea.fish_01', 'sea.crab_01', 'sea.whale_01'],
    'animals': ['animals.cat_01', 'animals.dog_01'],
  };
  final sources = <String, String>{};
  for (final ids in paths.values) {
    for (final (i, id) in ids.indexed) {
      sources[id] = lessonSource(
        id,
        id.split('.').last,
        order: i + 1,
        free: !paid || i == 0,
      );
    }
  }
  return ContentCatalog.fromSources(
    jsonEncode({
      'schema': 1,
      'paths': [
        {
          'id': 'sea',
          'order': 1,
          'title': {'tr': 'Deniz', 'en': 'Sea'},
          'scene': 'ocean',
          'lessons': paths['sea'],
        },
        {
          'id': 'animals',
          'order': 2,
          'title': {'tr': 'Hayvanlar', 'en': 'Animals'},
          'scene': 'forest',
          'lessons': paths['animals'],
        },
      ],
    }),
    sources,
    // Every test lesson animates like the fish (swim + flapping tail).
    animSources: {
      for (final id in sources.keys)
        id: File('$fishDir/anim.json').readAsStringSync(),
    },
  );
}

class FakeNarrator implements Narrator {
  final List<String> played = [];
  int stops = 0;

  @override
  Future<void> play(String assetKey) async => played.add(assetKey);

  @override
  Future<void> stop() async => stops++;
}

/// A real photo from the synthetic pipeline set.
Uint8List samplePhoto() =>
    File('../../test_assets/photos/fish_01_marker_clean.jpg').readAsBytesSync();

/// An empty sheet of paper on a desk: nothing to cut out.
Uint8List blankSheetPhoto() =>
    File('../../test_assets/other/blank_sheet.jpg').readAsBytesSync();

/// Makes no video: hands back [file] at once (or after [gate] completes),
/// remembering what it was asked for.
class FakeClipMaker implements ClipMaker {
  ClipFile? file = const ClipFile('clips/hayalo.mp4', 'video/mp4');

  /// Completes the clip when completed; `null`: at once.
  Completer<void>? gate;
  final List<(int, ClipLook)> made = [];

  @override
  Future<ClipFile?> make(
    Artwork artwork,
    ClipLook look, {
    ValueChanged<double>? onProgress,
    bool Function()? cancelled,
  }) async {
    made.add((artwork.id, look));
    onProgress?.call(0.5);
    await gate?.future;
    if (cancelled?.call() ?? false) return null;
    return file;
  }
}

/// Makes no PDF: remembers the book it was asked for.
class FakeArtBookMaker implements ArtBookMaker {
  final List<(List<ArtBookPage>, ArtBookText)> made = [];

  @override
  Future<ClipFile?> make(List<ArtBookPage> pages, ArtBookText text) async {
    made.add((pages, text));
    return const ClipFile('books/hayalo-art-book.pdf', 'application/pdf');
  }
}

class TestApp {
  TestApp(this.database, this.photoRoot, this.content);

  final AppDatabase database;
  final Directory photoRoot;
  final ContentCatalog content;
  final FakeNarrator narrator = FakeNarrator();
  final FakeStore store = FakeStore();
  int captures = 0;

  /// Times the store's rating sheet was requested.
  int reviews = 0;

  final FakeClipMaker clips = FakeClipMaker();
  final FakeArtBookMaker books = FakeArtBookMaker();

  /// What reached the system share sheet: the file and its text.
  final List<(ClipFile, String)> shared = [];

  /// Web pages opened.
  final List<Uri> links = [];

  /// Photos handed to the pipeline, with the corners set by hand (if any).
  final List<List<double>?> processed = [];

  /// Replaces the real pipeline, e.g. to simulate a failure.
  DrawingProcessor? processor;

  /// Logical screen size (a phone by default).
  Size screen = const Size(390, 844);

  /// The app's own theme unless set (the store screenshot tool sets one
  /// that can draw emoji).
  ThemeData? theme;

  /// What the fake camera returns; `null` simulates a cancelled capture.
  Uint8List? photo = samplePhoto();

  /// Starts (or, called again, restarts) the app on a phone-sized screen.
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final environment = await AppEnvironment.load(
      database: database,
      photoRoot: photoRoot,
      content: content,
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: HayaloApp(
          key: UniqueKey(),
          environment: environment,
          narrator: narrator,
          cameraView: (_) => const FakeCameraView(),
          purchases: store,
          requestReview: () async => reviews++,
          clipMaker: clips,
          artBookMaker: books,
          openLink: (url) async {
            links.add(url);
            return true;
          },
          theme: theme,
          shareFile: (file, {required text, origin}) async =>
              shared.add((file, text)),
          capture: (_) async {
            captures++;
            return photo;
          },
          // The real pipeline, run inline (it is synchronous FFI).
          processor: (bytes, {lesson, paperCorners}) async {
            processed.add(paperCorners);
            final custom = processor;
            if (custom != null) {
              return custom(bytes, lesson: lesson, paperCorners: paperCorners);
            }
            return processDrawing(
              bytes,
              lesson: lesson,
              paperCorners: paperCorners,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

TestApp createTestApp({ContentCatalog? content}) {
  final database = AppDatabase(NativeDatabase.memory());
  final photoRoot = Directory.systemTemp.createTempSync('hayalo_test_');
  addTearDown(() async {
    await database.close();
    try {
      photoRoot.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows: a thumbnail may still be open in the image decoder.
    }
  });
  return TestApp(database, photoRoot, content ?? testCatalog());
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Goes through first-launch onboarding; ends in the first lesson.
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

/// Stands in for the camera: a sheet of paper lying on a desk.
class FakeCameraView extends StatelessWidget {
  const FakeCameraView({super.key});

  @override
  Widget build(BuildContext context) => const CustomPaint(
    key: Key('fake-camera'),
    painter: _DeskPainter(),
    child: SizedBox.expand(),
  );
}

class _DeskPainter extends CustomPainter {
  const _DeskPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFF7A5A40))
      ..translate(size.width / 2, size.height / 2)
      ..rotate(0.05)
      ..drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width * 0.86,
          height: size.width * 1.2,
        ),
        Paint()..color = const Color(0xFFF4F1EA),
      );
  }

  @override
  bool shouldRepaint(_DeskPainter oldDelegate) => false;
}

/// Lets real asynchronous work (file I/O, image decoding) finish, which the
/// fake clock of a widget test does not do on its own.
Future<void> letLoad(WidgetTester tester, {int rounds = 10}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
  }
}

/// Taps without waiting for animations to end: for screens that animate
/// forever (a live drawing).
Future<void> tapLive(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Solves the parental gate that is currently on screen. [live]: a screen
/// that animates forever is underneath, so do not wait for it to settle.
Future<void> passGate(WidgetTester tester, {bool live = false}) async {
  final finder = find.byKey(const Key('gate-question'));
  final question = tester.widget<Text>(finder).data!;
  final m = RegExp(r'(\d+) × (\d+)').firstMatch(question);
  final int answer;
  if (m != null) {
    answer = int.parse(m.group(1)!) * int.parse(m.group(2)!);
  } else {
    // The words variant: find the number written that way.
    final l10n = AppLocalizations.of(tester.element(finder));
    answer = [
      for (var n = 100; n < 1000; n++) n,
    ].firstWhere((n) => question == l10n.gateWords(numberInWords(l10n, n)!));
  }
  await tester.enterText(find.byKey(const Key('gate-answer')), '$answer');
  await tester.tap(find.byKey(const Key('gate-ok')));
  if (live) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  } else {
    await tester.pumpAndSettle();
  }
}

/// Real fonts make the screenshots in `build/screens/` readable; without
/// them the tests still pass, text just renders as boxes.
Future<void> loadFonts() async {
  Future<void> load(String family, List<String> candidates) async {
    for (final path in candidates) {
      final file = File(path);
      if (!file.existsSync()) continue;
      final bytes = file.readAsBytesSync();
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
      return;
    }
  }

  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
  await load('Roboto', [
    'C:/Windows/Fonts/segoeui.ttf',
    '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
  ]);
  await load('MaterialIcons', [
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

Future<void> screenshot(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('shot')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/screens').createSync(recursive: true);
    File('build/screens/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> addAliveArtwork(AppDatabase db, int profileId, String tier) => db
    .into(db.artworks)
    .insert(
      ArtworksCompanion.insert(
        profileId: profileId,
        photoPath: 'photos/missing.jpg',
        animTier: Value(tier),
        createdAt: DateTime(2026, 11),
      ),
    );

/// From the first lesson's player: finish it and photograph the drawing.
Future<void> drawFish(WidgetTester tester, {bool firstPhoto = true}) async {
  for (var i = 1; i < 9; i++) {
    await tapKey(tester, 'player-next');
  }
  await tapKey(tester, 'player-done');
  await tapKey(tester, 'done-photo');
  if (firstPhoto) {
    await tapKey(tester, 'camera-explain-continue');
    await passGate(tester);
  }
  await letLoad(tester);
}
