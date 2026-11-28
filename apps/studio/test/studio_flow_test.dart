import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio/src/controller/studio_controller.dart';
import 'package:studio/src/io/export.dart';
import 'package:studio/src/io/platform_io.dart';
import 'package:studio/src/model/studio_doc.dart';
import 'package:studio/src/ui/studio_app.dart';

class FakeIo implements StudioIo {
  ExportBundle? exported;

  @override
  Future<List<PickedFile>> pickFiles({
    required List<String> extensions,
    bool multiple = false,
  }) async => const [];

  @override
  Future<String> export(ExportBundle bundle) async {
    exported = bundle;
    return 'ok';
  }
}

/// Real fonts make the screenshots in `build/screens/` readable; without
/// them the tests still pass, text just renders as boxes.
Future<void> _loadFonts() async {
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

Future<void> _screenshot(WidgetTester tester, String name) async {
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

Future<void> _pump(
  WidgetTester tester,
  StudioController controller,
  FakeIo io,
) async {
  tester.view.physicalSize = const Size(1500, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: const Key('shot'),
      child: StudioApp(controller: controller, io: io),
    ),
  );
}

/// Drags along [points], given as fractions of the drawing sheet.
Future<void> _draw(WidgetTester tester, List<Offset> points) async {
  final rect = tester.getRect(find.byKey(const Key('draw-canvas')));
  Offset at(Offset f) =>
      rect.topLeft + Offset(f.dx * rect.width, f.dy * rect.height);
  final gesture = await tester.startGesture(at(points.first));
  for (final p in points.skip(1)) {
    await gesture.moveTo(at(p));
  }
  await gesture.up();
  await tester.pump();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('draw → steps → instructions → preview → export', (tester) async {
    final c = StudioController();
    final io = FakeIo();
    await _pump(tester, c, io);

    expect(find.text('Hayalo Studio · sea.new_01'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('export'))).onPressed,
      isNull,
    );

    // Step 1: a triangle (closed outline).
    await _draw(tester, const [
      Offset(0.2, 0.2),
      Offset(0.8, 0.2),
      Offset(0.5, 0.8),
      Offset(0.2, 0.2),
    ]);
    expect(c.doc.steps[0].strokes.single.points, const [
      LessonPoint(200, 200),
      LessonPoint(800, 200),
      LessonPoint(500, 800),
      LessonPoint(200, 200),
    ]);
    await tester.enterText(
      find.byKey(const Key('instruction-0-tr')),
      'Büyük bir üçgen çiz.',
    );
    await tester.enterText(
      find.byKey(const Key('instruction-0-en')),
      'Draw a big triangle.',
    );

    // Step 2: a line inside it.
    await tester.tap(find.byKey(const Key('add-step')));
    await tester.pump();
    expect(c.selectedStep, 1);
    await _draw(tester, const [Offset(0.4, 0.4), Offset(0.6, 0.4)]);
    await tester.enterText(
      find.byKey(const Key('instruction-1-tr')),
      'İçine bir çizgi ekle.',
    );
    await tester.enterText(
      find.byKey(const Key('instruction-1-en')),
      'Add a line inside.',
    );

    // Lesson info.
    await tester.enterText(find.byKey(const Key('meta-name')), 'triangle_01');
    await tester.enterText(find.byKey(const Key('meta-title-tr')), 'Üçgen');
    await tester.enterText(find.byKey(const Key('meta-title-en')), 'Triangle');
    await tester.enterText(
      find.byKey(const Key('meta-skills')),
      'triangle, line',
    );
    await tester.pump();

    expect(find.text('Ready to export.'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('export'))).onPressed,
      isNotNull,
    );
    await _screenshot(tester, '1_draw');

    // Undo/redo from the toolbar.
    await tester.tap(find.byKey(const Key('undo')));
    await tester.pump();
    expect(c.doc.skills, isEmpty);
    await tester.tap(find.byKey(const Key('redo')));
    await tester.pump();
    expect(c.doc.skills, ['triangle', 'line']);

    // Preview plays through both steps to the finished drawing.
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 / 2'), findsOneWidget);
    expect(find.text('Büyük bir üçgen çiz.'), findsWidgets);
    await tester.tap(find.byKey(const Key('preview-play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    await _screenshot(tester, '2_preview');
    await tester.pump(const Duration(milliseconds: 2000));
    expect(find.text('Step 2 / 2'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 3000));
    expect(find.text('Done'), findsOneWidget);

    // Export: what would be written validates and round-trips.
    final bundle = (await tester.runAsync(() => buildExportBundle(c)))!;
    expect(bundle.path, 'sea');
    expect(bundle.name, 'triangle_01');
    expect(bundle.files.keys, ['lesson.json', 'anim.json', 'thumb.png']);
    final lesson = decodeLesson(utf8.decode(bundle.files['lesson.json']!));
    expect(lesson.issues, isEmpty);
    expect(lesson.value!.id, 'sea.triangle_01');
    expect(lesson.value!.steps, hasLength(2));
    expect(
      lesson.value!.steps[0].instruction.resolve('tr'),
      'Büyük bir üçgen çiz.',
    );
    expect(lesson.value!.template.silhouette, hasLength(1));
    expect(lesson.value!.template.bbox, const BBox(196, 196, 804, 804));
    expect(
      decodeAnimSpec(utf8.decode(bundle.files['anim.json']!)).isOk,
      isTrue,
    );
    expect(bundle.files['thumb.png']!.sublist(1, 4), 'PNG'.codeUnits);
  });

  testWidgets('animation tab: preset, region polygon and pivot', (
    tester,
  ) async {
    final c = StudioController(
      StudioDoc.fromLesson(
        decodeLesson(
          File(
            '../../content/lessons/sea/fish_01/lesson.json',
          ).readAsStringSync(),
        ).value!,
      ),
    );
    await _pump(tester, c, FakeIo());
    await tester.tap(find.text('Animation'));
    // The live preview animates forever, so the tab never "settles".
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Let the preview texture render (needs real async).
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();

    c.edit(c.doc.copyWith(preset: AnimPreset.swim, scene: 'ocean'));
    await tester.pump();

    await tester.tap(find.byKey(const Key('region-draw')));
    await tester.pump();
    final rect = tester.getRect(find.byKey(const Key('anim-canvas')));
    for (final f in const [
      Offset(0.73, 0.38),
      Offset(0.88, 0.38),
      Offset(0.88, 0.62),
      Offset(0.73, 0.62),
    ]) {
      await tester.tapAt(
        rect.topLeft + Offset(f.dx * rect.width, f.dy * rect.height),
      );
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('region-finish')));
    await tester.pump();

    final region = c.doc.regions.single;
    expect(region.polygon, hasLength(4));
    expect(region.polygon.first.x, closeTo(730, 3));
    expect(region.pivot!.x, closeTo(730, 3));
    expect(region.pivot!.y, closeTo(500, 3));

    await tester.tap(find.text('Set pivot'));
    await tester.pump();
    await tester.tapAt(
      rect.topLeft + Offset(0.74 * rect.width, 0.5 * rect.height),
    );
    await tester.pump();
    expect(c.doc.regions.single.pivot!.x, closeTo(740, 3));
    expect(c.animValidation.isOk, isTrue);

    await tester.pump(const Duration(milliseconds: 400));
    await _screenshot(tester, '3_animation');
  });

  testWidgets('fish lesson opens with nothing to fix', (tester) async {
    const dir = '../../content/lessons/sea/fish_01';
    final c = StudioController(
      StudioDoc.fromLesson(
        decodeLesson(File('$dir/lesson.json').readAsStringSync()).value!,
        decodeAnimSpec(File('$dir/anim.json').readAsStringSync()).value,
      ),
    );
    await _pump(tester, c, FakeIo());
    expect(find.text('Hayalo Studio · sea.fish_01'), findsOneWidget);
    expect(find.text('Ready to export.'), findsOneWidget);
    expect(find.text('STEPS (9)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('step-3')));
    await tester.pump();
    await _screenshot(tester, '4_fish');
  });
}
