import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:hayalo/src/data/clip_writer.dart';
import 'package:hayalo/src/data/content_catalog.dart';
import 'package:hayalo/src/data/database.dart';
import 'package:hayalo/src/data/photo_store.dart';
import 'package:hayalo/src/ui/clip_maker.dart';
import 'package:path_provider/path_provider.dart';

/// The boxes of an MP4 we check: duration (s) and the video's size.
({double seconds, int width, int height}) readMp4(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  double? seconds;
  int? width;
  int? height;
  void walk(int start, int end) {
    var at = start;
    while (at + 8 <= end) {
      var size = data.getUint32(at);
      final type = String.fromCharCodes(bytes.sublist(at + 4, at + 8));
      var body = at + 8;
      // iOS writes the media box with a 64-bit size (1) before `moov`; 0
      // means "to the end".
      if (size == 1 && at + 16 <= end) {
        size = data.getUint64(at + 8);
        body = at + 16;
      } else if (size == 0) {
        size = end - at;
      }
      if (size < 8 || at + size > end) return;
      switch (type) {
        case 'moov' || 'trak':
          walk(body, at + size);
        case 'mvhd':
          final v1 = bytes[body] == 1;
          final scale = data.getUint32(body + (v1 ? 20 : 12));
          final duration = v1
              ? data.getUint64(body + 24)
              : data.getUint32(body + 16);
          seconds = duration / scale;
        case 'tkhd':
          final v1 = bytes[body] == 1;
          final w = data.getUint32(body + (v1 ? 88 : 76)) >> 16;
          final h = data.getUint32(body + (v1 ? 92 : 80)) >> 16;
          if (w > 0 && h > 0) (width, height) = (w, h);
      }
      at += size;
    }
  }

  walk(0, bytes.length);
  return (seconds: seconds!, width: width!, height: height!);
}

/// Runs on a device (see CLAUDE.md): the platform's video encoder, which
/// widget tests cannot reach.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the device writes a drawing clip as an MP4', (tester) async {
    final root = await (await getTemporaryDirectory()).createTemp('clip_it_');
    final store = PhotoStore(root);
    final texture = img.Image(width: 300, height: 200, numChannels: 4);
    img.fillCircle(
      texture,
      x: 150,
      y: 100,
      radius: 90,
      color: img.ColorRgba8(220, 40, 40, 255),
    );
    store.file('photos/p1/1.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(img.encodePng(texture));
    final artwork = Artwork(
      id: 1,
      profileId: 1,
      lessonId: 'sea.fish_01',
      photoPath: 'photos/p1/1.jpg',
      texturePath: 'photos/p1/1.png',
      animTier: 'wholeBody',
      createdAt: DateTime(2026, 11, 28),
    );
    final maker = DeviceClipMaker(
      store: store,
      content: await ContentCatalog.load(rootBundle),
      directory: () async => root,
    );

    final watch = Stopwatch()..start();
    final file = await maker.make(
      artwork,
      const ClipLook(
        top: Color(0xFFBDE9F7),
        bottom: Color(0xFF5BB8D6),
        brand: 'Hayalo',
        tagline: 'Çiz, canlansın.',
      ),
    );
    final ms = watch.elapsedMilliseconds;

    expect(
      file?.mimeType,
      'video/mp4',
      reason: 'the encoder failed and the GIF fallback ran (see the log)',
    );
    final bytes = File(file!.path).readAsBytesSync();
    expect(String.fromCharCodes(bytes.sublist(4, 8)), 'ftyp');
    final mp4 = readMp4(bytes);
    expect(mp4.seconds, closeTo(6, 0.1));
    expect((mp4.width, mp4.height), (kClipWidth, kClipHeight));
    binding.reportData = {
      'clipMs': ms,
      'clipBytes': bytes.length,
      'clipSeconds': mp4.seconds,
    };
    // ignore: avoid_print
    print('clip: ${bytes.length} bytes, ${mp4.seconds} s, made in $ms ms');

    // A clip after a cancelled one still works.
    await const PlatformClipWriter().start(
      path: '${root.path}/cancelled.mp4',
      width: kClipWidth,
      height: kClipHeight,
      fps: kClipFps,
    );
    await const PlatformClipWriter().cancel();
    expect(File('${root.path}/cancelled.mp4').existsSync(), isFalse);
    root.deleteSync(recursive: true);
  });
}
