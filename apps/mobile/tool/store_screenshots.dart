// Store screenshots made from the real app (SPEC Faz 6). Run from apps/mobile:
//
//   flutter test tool/store_screenshots.dart
//
// Writes, under build/store/ (not committed):
//   raw/<lang>/      the screens as the app draws them (1290×2796)
//   ios/<locale>/    the App Store set: a caption over each screen, no alpha
//   play/<locale>/   the Google Play set (1242×2208, 9:16)
//   play/feature_graphic.png  (1024×500)
//
// The drawings are not a child's. Each one is the lesson's own drawing,
// coloured in, "photographed" on a desk and then cut out and brought to life
// by the app's real pipeline, as any photo is.
//
// Emoji (avatars, scene buttons) need a colour font this renderer can draw:
// build/store/NotoColorEmoji.ttf (SIL OFL), fetched once with
//   curl -L -o build/store/NotoColorEmoji.ttf \
//     https://raw.githubusercontent.com/googlefonts/noto-emoji/main/2D/fonts/NotoColorEmoji.ttf
// Do not run it while a release build is going: both rewrite the Android
// plugin registrant.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hayalo/src/data/content_catalog.dart';
import 'package:hayalo/src/data/database.dart';
import 'package:hayalo/src/state/access.dart';
import 'package:hayalo/src/ui/theme.dart';
import 'package:hayalo/src/ui/widgets.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support.dart';
import 'render_icons.dart' show encodeRgbPng;

const String kOut = 'build/store';
const String kEmojiFont = 'Noto Color Emoji';

/// A large phone: ×3 gives 1290×2796, the App Store's 6.9" size.
const Size kPhone = Size(430, 932);
const Size kIosShot = Size(1290, 2796);
const Size kPlayShot = Size(1242, 2208);

/// What the launch build shows (the monthly packs come later).
final DateTime kToday = DateTime(2026, 12, 20);

/// App language → (App Store locale, Play locale).
const Map<String, (String, String)> kLocales = {
  'en': ('en-US', 'en-US'),
  'tr': ('tr', 'tr-TR'),
  'it': ('it', 'it-IT'),
  'pl': ('pl', 'pl-PL'),
  'id': ('id', 'id'),
};

/// One caption per screen, in the order they are shown in the store.
const Map<String, List<String>> kCaptions = {
  'en': [
    'Draw on paper.\nWatch it come alive!',
    'Step by step,\nwith a real pencil',
    'Every drawing gets\na home in My World',
    '55 lessons: sea, animals,\ndinosaurs and more',
    'No ads. No account.\nPhotos stay on the phone.',
  ],
  'tr': [
    'Kâğıda çiz,\nekranda canlansın!',
    'Adım adım,\ngerçek kalemle',
    'Her çizim\nBenim Dünyam\'da yaşar',
    '55 ders: deniz, hayvanlar,\ndinozorlar ve dahası',
    'Reklam yok. Hesap yok.\nFotoğraflar telefonda kalır.',
  ],
  'it': [
    'Disegna su carta.\nGuardalo prendere vita!',
    'Passo dopo passo,\ncon una matita vera',
    'Ogni disegno trova casa\nnel Mio Mondo',
    '55 lezioni: mare, animali,\ndinosauri e altro',
    'Niente pubblicità. Niente account.\nLe foto restano sul telefono.',
  ],
  'pl': [
    'Narysuj na papierze.\nZobacz, jak ożywa!',
    'Krok po kroku,\nprawdziwym ołówkiem',
    'Każdy rysunek zamieszka\nw Moim Świecie',
    '55 lekcji: morze, zwierzęta,\ndinozaury i nie tylko',
    'Bez reklam. Bez konta.\nZdjęcia zostają w telefonie.',
  ],
  'id': [
    'Gambar di kertas.\nLihat gambarmu hidup!',
    'Langkah demi langkah,\ndengan pensil sungguhan',
    'Setiap gambar tinggal\ndi Duniaku',
    '55 pelajaran: laut, hewan,\ndinosaurus, dan lainnya',
    'Tanpa iklan. Tanpa akun.\nFoto tetap di ponsel.',
  ],
};

/// Backdrop (top, bottom) and caption colour of each screen's poster.
const List<(Color, Color, Color)> kPosterColors = [
  (Color(0xFFFFC533), Color(0xFFFFA630), HayaloColors.ink),
  (Color(0xFF3FB4D1), Color(0xFF1B8AA6), Colors.white),
  (Color(0xFF63C596), Color(0xFF3D9E70), Colors.white),
  (Color(0xFFFF9FB0), Color(0xFFF2738A), Colors.white),
  (Color(0xFF34475E), Color(0xFF1F2B3B), Colors.white),
];

/// The dinosaurs drawn for the pictures, in the order of their path, with
/// the pencil each is coloured in with and where it stands in Dino Valley.
const List<(String, Color, Offset)> kDinosaurs = [
  ('dinosaurs.egg_01', Color(0xFFFFE08A), Offset(0.14, 0.655)),
  ('dinosaurs.baby_01', Color(0xFFFFB3C7), Offset(0.42, 0.685)),
  ('dinosaurs.stegosaurus_01', Color(0xFFFFB877), Offset(0.76, 0.655)),
  ('dinosaurs.brachiosaurus_01', Color(0xFFB6E3A8), Offset(0.30, 0.50)),
  ('dinosaurs.triceratops_01', Color(0xFFB9C6FF), Offset(0.70, 0.50)),
  ('dinosaurs.trex_01', Color(0xFF9BD77E), Offset(0.50, 0.33)),
];

Future<void> loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    final file = File(path);
    if (!file.existsSync())
      fail('missing font $path (see the top of this file)');
    loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

/// A "photo" of [lesson] drawn with a marker and coloured in with a pencil:
/// the sheet lies slightly askew on a desk, as in `test/synthetic_photo.dart`.
Future<Uint8List> colouredPhoto(Lesson lesson, Color pencil) async {
  const width = 1600.0;
  const height = 1200.0;
  final geometry = LessonGeometry(lesson);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawRect(
      const Rect.fromLTWH(0, 0, width, height),
      Paint()..color = const Color(0xFF6B4A32),
    )
    ..translate(width / 2, height / 2)
    ..rotate(0.05)
    ..drawRect(
      Rect.fromCenter(center: Offset.zero, width: 1200, height: 850),
      Paint()..color = const Color(0xFFF7F5F0),
    )
    // The drawing: 700×700 in the middle of the sheet.
    ..translate(-350, -350);

  // Colour inside the outline, in lesson units (the painter fits the
  // 1000-unit canvas into the 700 px square).
  canvas
    ..save()
    ..scale(700 / kCanvasSize);
  final outline = Path();
  for (final polygon in lesson.template.silhouette) {
    outline.addPolygon([for (final p in polygon) Offset(p.x, p.y)], true);
  }
  canvas
    ..clipPath(outline)
    ..drawPaint(Paint()..color = pencil);
  // Pencil strokes, so the colour does not look printed.
  final random = math.Random(lesson.id.hashCode);
  final shade = Paint()
    ..color = Color.lerp(pencil, Colors.black, 0.22)!.withValues(alpha: 0.45)
    ..strokeWidth = 5
    ..strokeCap = StrokeCap.round;
  for (var x = -kCanvasSize; x < kCanvasSize * 2; x += 15) {
    final wobble = random.nextDouble() * 9;
    canvas.drawLine(
      Offset(x + wobble, 0),
      Offset(x + wobble - 430, kCanvasSize),
      shade,
    );
  }
  // Eyes and other small rings stay paper white.
  for (final step in geometry.steps) {
    for (final g in step.strokes) {
      final points = g.stroke.points;
      if (g.stroke.isGuide || points.length < 8) continue;
      final closed =
          (points.first.x - points.last.x).abs() < 2 &&
          (points.first.y - points.last.y).abs() < 2;
      final box = g.path.getBounds();
      if (closed && box.width * box.height < 9000) {
        canvas.drawPath(g.path, Paint()..color = const Color(0xFFFDFCF8));
      }
    }
  }
  canvas.restore();

  LessonPainter(
    geometry: geometry,
    frame: const LessonFrame.finished(),
    style: const LessonPaintStyle(
      activeColor: Color(0xFF1E1E1E),
      widthScale: 1.2,
    ),
  ).paint(canvas, const Size(700, 700));

  final image = await recorder.endRecording().toImage(
    width.toInt(),
    height.toInt(),
  );
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
}

void save(String path, Uint8List bytes) {
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(bytes);
}

Future<Uint8List> opaquePng(ui.Image image) async =>
    encodeRgbPng(image.width, image.height, (await image.toByteData())!);

/// [shot] under [caption] on a [size] poster: the screen in a plain phone
/// frame, as large as fits.
Future<ui.Image> poster(
  ui.Image shot,
  String caption, {
  required Size size,
  required (Color, Color, Color) colors,
}) {
  final (top, bottom, ink) = colors;
  final w = size.width;
  final h = size.height;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), [top, bottom]),
    );

  final text =
      (ui.ParagraphBuilder(
              ui.ParagraphStyle(
                textAlign: TextAlign.center,
                height: 1.14,
                maxLines: 3,
              ),
            )
            ..pushStyle(
              ui.TextStyle(
                color: ink,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.w700,
                fontSize: w * 0.076,
              ),
            )
            ..addText(caption))
          .build()
        ..layout(ui.ParagraphConstraints(width: w * 0.92));
  final textTop = h * 0.04;
  canvas.drawParagraph(text, Offset(w * 0.04, textTop));

  final shotTop = textTop + text.height + h * 0.034;
  final scale = math.min(
    w * 0.80 / shot.width,
    (h - shotTop - h * 0.03) / shot.height,
  );
  final sw = shot.width * scale;
  final sh = shot.height * scale;
  final screen = Rect.fromLTWH((w - sw) / 2, shotTop, sw, sh);
  final frame = RRect.fromRectAndRadius(
    screen.inflate(sw * 0.022),
    Radius.circular(sw * 0.105),
  );
  canvas
    ..drawRRect(
      frame.shift(Offset(0, sw * 0.02)),
      Paint()
        ..color = const Color(0x55000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sw * 0.035),
    )
    ..drawRRect(frame, Paint()..color = const Color(0xFF18212D))
    ..save()
    ..clipRRect(RRect.fromRectAndRadius(screen, Radius.circular(sw * 0.085)))
    ..drawImageRect(
      shot,
      Rect.fromLTWH(0, 0, shot.width.toDouble(), shot.height.toDouble()),
      screen,
      Paint()..filterQuality = FilterQuality.high,
    )
    ..restore();
  return recorder.endRecording().toImage(w.toInt(), h.toInt());
}

/// Saves the screen as it is now: raw, and as the store posters number [n].
Future<void> shoot(WidgetTester tester, String lang, int n, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('shot')),
  );
  final (ios, play) = kLocales[lang]!;
  await tester.runAsync(() async {
    final shot = await boundary.toImage(
      pixelRatio: kIosShot.width / kPhone.width,
    );
    save('$kOut/raw/$lang/${n}_$name.png', await opaquePng(shot));
    for (final (dir, size) in [
      ('ios/$ios', kIosShot),
      ('play/$play', kPlayShot),
    ]) {
      final image = await poster(
        shot,
        kCaptions[lang]![n - 1],
        size: size,
        colors: kPosterColors[n - 1],
      );
      save('$kOut/$dir/${n}_$name.png', await opaquePng(image));
      image.dispose();
    }
    shot.dispose();
  });
  // ignore: avoid_print
  print('$lang ${n}_$name');
}

/// Closes the parental gate if it is up (a rating is asked for after a few
/// drawings): the child just carries on.
Future<void> dismissGate(WidgetTester tester) async {
  if (find.byKey(const Key('gate-cancel')).evaluate().isEmpty) return;
  await tester.tap(find.byKey(const Key('gate-cancel')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Lets a screen with a live drawing run for a while.
Future<void> run(WidgetTester tester, double seconds) async {
  for (var i = 0; i < (seconds * 20).round(); i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpAll(() async {
    await loadFamily('Roboto', [
      'assets/fonts/Roboto-Regular.ttf',
      'assets/fonts/Roboto-Bold.ttf',
    ]);
    await loadFamily(kEmojiFont, ['$kOut/NotoColorEmoji.ttf']);
    await loadFamily('MaterialIcons', [
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
          'material_fonts/MaterialIcons-Regular.otf',
    ]);
  });

  for (final lang in kCaptions.keys) {
    testWidgets('store screens: $lang', (tester) async {
      final content = (await tester.runAsync(
        () => ContentCatalog.load(rootBundle, today: kToday),
      ))!;
      final app = createTestApp(content: content)
        ..screen = kPhone
        ..theme = hayaloTheme(emojiFont: kEmojiFont);
      await app.pump(tester);
      await onboard(tester, language: lang, interests: const ['dinosaurs']);
      await tapKey(tester, 'player-close');

      // A family a few weeks in: subscribed, with lessons done on every path.
      final db = app.database;
      final profile = (await db.loadProfiles()).single;
      await app.store.buy(Products.yearly);
      final dinosaurs = content.paths.firstWhere((p) => p.id == 'dinosaurs');
      final done = [
        for (final path in content.paths)
          ...path.lessons.take(
            path.id == 'dinosaurs'
                ? dinosaurs.lessons.indexOf('dinosaurs.trex_01')
                : const {'sea': 6, 'animals': 4, 'cute': 2}[path.id] ?? 0,
          ),
      ];
      for (final (i, id) in done.indexed) {
        await db
            .into(db.lessonProgressEntries)
            .insertOnConflictUpdate(
              LessonProgress(
                profileId: profile.id,
                lessonId: id,
                status: LessonStatus.done,
                stepsDone: content.lesson(id)!.steps.length,
                completedAt: kToday.subtract(Duration(days: 20 - i ~/ 2)),
              ),
            );
      }
      await db
          .into(db.parentStats)
          .insertOnConflictUpdate(
            ParentStat(
              profileId: profile.id,
              date: dateKey(DateTime.now()),
              seconds: 95 * 60,
              lessonsDone: 6,
            ),
          );
      await app.pump(tester);

      // Each dinosaur: the lesson, the photo, alive, into My World.
      for (final (id, pencil, _) in kDinosaurs) {
        final lesson = content.lesson(id)!;
        final hero = id == 'dinosaurs.trex_01';
        app.photo = (await tester.runAsync(
          () => colouredPhoto(lesson, pencil),
        ))!;
        await tapKey(tester, 'lesson-$id');
        var step = 0;
        while (find.byKey(const Key('player-done')).evaluate().isEmpty) {
          await tapKey(tester, 'player-next');
          step++;
          // The legs: most of the T-Rex is there, and it is still being drawn.
          if (hero && step == 5) await shoot(tester, lang, 2, 'steps');
        }
        await tapKey(tester, 'player-done');
        await tapKey(tester, 'done-photo');
        if (find
            .byKey(const Key('camera-explain-continue'))
            .evaluate()
            .isNotEmpty) {
          await tapKey(tester, 'camera-explain-continue');
          await passGate(tester);
        }
        await letLoad(tester);
        expect(
          (await db.loadArtworks(profile.id)).first.animTier, // newest first
          'regions',
          reason: '$id did not align with its lesson',
        );
        if (hero) {
          await run(tester, 0.9);
          await shoot(tester, lang, 1, 'alive');
        }
        await tapLive(tester, 'alive-world');
        await dismissGate(tester);
        await letLoad(tester, rounds: 3);
        await tapLive(tester, 'world-close');
        await tester.pumpAndSettle();
      }

      // Where each stands in the valley, then the app again as it starts.
      final artworks = await db.loadArtworks(profile.id);
      for (final (id, _, at) in kDinosaurs) {
        final artwork = artworks.firstWhere((a) => a.lessonId == id);
        await (db.update(db.worldItems)
              ..where((w) => w.artworkId.equals(artwork.id)))
            .write(WorldItemsCompanion(x: Value(at.dx), y: Value(at.dy)));
      }
      await app.pump(tester);
      await shoot(tester, lang, 4, 'lessons');

      GoRouter.of(
        tester.element(find.byKey(const Key('map-world'))),
      ).go('/world?scene=valley');
      await tester.pump();
      await letLoad(tester, rounds: 6);
      await run(tester, 1.2);
      await shoot(tester, lang, 3, 'world');
      await tapLive(tester, 'world-close');
      await tester.pumpAndSettle();

      await tapKey(tester, 'map-parent');
      await passGate(tester);
      await letLoad(tester, rounds: 6);
      await shoot(tester, lang, 5, 'parents');
    });
  }

  testWidgets('Play feature graphic', (tester) async {
    tester.view.physicalSize = const Size(1024, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF4FB3D9), Color(0xFF1B8AA6)],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Transform.rotate(
                  angle: -math.pi / 9,
                  child: const HayaloMascot(size: 300),
                ),
                const SizedBox(width: 56),
                const Text(
                  'Hayalo',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w700,
                    fontSize: 150,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      save('$kOut/play/feature_graphic.png', await opaquePng(image));
      image.dispose();
    });
  });
}
