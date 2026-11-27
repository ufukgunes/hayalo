// Renders the app icons from the mascot drawn in code (a placeholder until
// real art exists). Run from apps/mobile:
//
//   flutter test tool/render_icons.dart
//
// Writes the Android launcher icons (legacy + adaptive foreground), the iOS
// AppIcon set and the store icons (store/icon_512.png, store/icon_1024.png).
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kalemo/src/ui/theme.dart';
import 'package:kalemo/src/ui/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Solid backdrop shared by every variant (and the adaptive background).
const Color kIconBackground = Color(0xFF4FB3D9);

/// The artwork on a [side]×[side] square. [inset] shrinks it into the
/// middle (Android's adaptive foreground keeps a safe zone); [backdrop]
/// paints the blue square behind it.
Widget iconArt({
  required double side,
  double inset = 0,
  bool backdrop = true,
  double corner = 0,
}) {
  final art = side * (1 - 2 * inset);
  return SizedBox(
    width: side,
    height: side,
    child: Stack(
      alignment: Alignment.center,
      children: [
        if (backdrop)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(side * corner),
              child: const ColoredBox(color: kIconBackground),
            ),
          ),
        // Paper.
        Container(
          width: art * 0.78,
          height: art * 0.78,
          decoration: const BoxDecoration(
            color: KalemoColors.cream,
            shape: BoxShape.circle,
          ),
        ),
        // A doodle the pencil just drew.
        SizedBox(
          width: art,
          height: art,
          child: CustomPaint(painter: _Doodle()),
        ),
        Transform.translate(
          offset: Offset(art * 0.06, -art * 0.04),
          child: Transform.rotate(
            angle: -math.pi / 7,
            child: KalemoMascot(size: art * 0.62),
          ),
        ),
      ],
    ),
  );
}

class _Doodle extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    // Ends at the pencil's tip, as if it had just been drawn.
    final path = Path()..moveTo(s * 0.30, s * 0.76);
    for (var i = 1; i <= 32; i++) {
      final t = i / 32;
      path.lineTo(
        s * (0.30 + 0.36 * t),
        s * (0.76 - 0.02 * t + 0.03 * math.sin(t * math.pi * 4)),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.028
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = KalemoColors.deepSea,
    );
  }

  @override
  bool shouldRepaint(_Doodle oldDelegate) => false;
}

/// PNG without an alpha channel (App Store icons must not have one).
Uint8List encodeRgbPng(int width, int height, ByteData rgba) {
  final raw = BytesBuilder();
  for (var y = 0; y < height; y++) {
    raw.addByte(0); // filter: none
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      raw
        ..addByte(rgba.getUint8(i))
        ..addByte(rgba.getUint8(i + 1))
        ..addByte(rgba.getUint8(i + 2));
    }
  }
  final out = BytesBuilder()
    ..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  void chunk(String type, List<int> data) {
    final body = [...ascii.encode(type), ...data];
    out
      ..add(_u32(data.length))
      ..add(body)
      ..add(_u32(_crc32(body)));
  }

  chunk('IHDR', [..._u32(width), ..._u32(height), 8, 2, 0, 0, 0]);
  chunk('IDAT', ZLibEncoder(level: 9).convert(raw.takeBytes()));
  chunk('IEND', const []);
  return out.takeBytes();
}

List<int> _u32(int v) => [
  (v >> 24) & 0xFF,
  (v >> 16) & 0xFF,
  (v >> 8) & 0xFF,
  v & 0xFF,
];

int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final b in bytes) {
    crc ^= b;
    for (var k = 0; k < 8; k++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

Future<void> render(
  WidgetTester tester,
  Widget art,
  double side,
  List<(String, int)> outputs, {
  bool opaque = false,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(key: const Key('icon'), child: art),
      ),
    ),
  );
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('icon')),
  );
  for (final (path, pixels) in outputs) {
    final png = await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: pixels / side);
      final Uint8List bytes;
      if (opaque) {
        final rgba = await image.toByteData();
        bytes = encodeRgbPng(image.width, image.height, rgba!);
      } else {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        bytes = data!.buffer.asUint8List();
      }
      image.dispose();
      return bytes;
    });
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png!);
    // ignore: avoid_print
    print('$path ${pixels}px${opaque ? '' : ' (alpha)'}');
  }
}

void main() {
  testWidgets('render icons', (tester) async {
    const side = 1024.0;
    tester.view.physicalSize = const Size(side, side);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const res = 'android/app/src/main/res';
    const densities = {
      'mdpi': 1.0,
      'hdpi': 1.5,
      'xhdpi': 2.0,
      'xxhdpi': 3.0,
      'xxxhdpi': 4.0,
    };

    // Android legacy (48 dp): a rounded square.
    await render(tester, iconArt(side: side, inset: 0.04, corner: 0.2), side, [
      for (final e in densities.entries)
        ('$res/mipmap-${e.key}/ic_launcher.png', (48 * e.value).round()),
    ]);

    // Android adaptive foreground (108 dp, art inside the 66 dp safe zone).
    await render(
      tester,
      iconArt(side: side, inset: (108 - 66) / 2 / 108, backdrop: false),
      side,
      [
        for (final e in densities.entries)
          (
            '$res/mipmap-${e.key}/ic_launcher_foreground.png',
            (108 * e.value).round(),
          ),
      ],
    );

    // iOS and the stores: full-bleed squares without transparency.
    const iconSet = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    final contents =
        jsonDecode(File('$iconSet/Contents.json').readAsStringSync())
            as Map<String, Object?>;
    final ios = <String, int>{};
    for (final image
        in (contents['images']! as List).cast<Map<String, Object?>>()) {
      final file = image['filename'] as String?;
      if (file == null) continue;
      final points = double.parse((image['size'] as String).split('x').first);
      final scale = double.parse(
        (image['scale'] as String).replaceAll('x', ''),
      );
      ios['$iconSet/$file'] = (points * scale).round();
    }
    await render(tester, iconArt(side: side), side, [
      for (final e in ios.entries) (e.key, e.value),
      ('../../store/icon_1024.png', 1024),
      ('../../store/icon_512.png', 512),
    ], opaque: true);
  });
}
