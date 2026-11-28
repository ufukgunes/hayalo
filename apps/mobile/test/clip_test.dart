import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kalemo/src/data/clip_writer.dart';
import 'package:kalemo/src/data/content_catalog.dart';
import 'package:kalemo/src/data/database.dart';
import 'package:kalemo/src/data/photo_store.dart';
import 'package:kalemo/src/ui/clip_maker.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Keeps the frames instead of encoding them.
class RecordingWriter implements ClipWriter {
  RecordingWriter({this.failOnStart = false});

  final bool failOnStart;
  final List<Uint8List> frames = [];
  String? path;
  (int, int, int)? format;
  bool finished = false;
  int cancels = 0;

  @override
  Future<void> start({
    required String path,
    required int width,
    required int height,
    required int fps,
  }) async {
    if (failOnStart) throw Exception('no encoder on this device');
    this.path = path;
    format = (width, height, fps);
  }

  @override
  Future<void> add(Uint8List rgba) async => frames.add(rgba);

  @override
  Future<void> finish() async {
    finished = true;
    File(path!).writeAsBytesSync([0]);
  }

  @override
  Future<void> cancel() async => cancels++;
}

const ClipLook look = ClipLook(
  top: Color(0xFFBDE9F7),
  bottom: Color(0xFF5BB8D6),
  brand: 'Kalemo',
  tagline: 'Çiz, canlansın.',
);

/// RGBA of the pixel at ([x], [y]).
List<int> pixel(Uint8List rgba, int width, int x, int y) {
  final i = (y * width + x) * 4;
  return rgba.sublist(i, i + 4);
}

void main() {
  setUpAll(loadFonts);

  late Directory root;
  late PhotoStore store;
  late ContentCatalog content;
  late Artwork artwork;

  setUp(() {
    root = Directory.systemTemp.createTempSync('kalemo_clip_');
    addTearDown(() => root.deleteSync(recursive: true));
    store = PhotoStore(root);
    content = testCatalog();
    // A red "drawing" cut out of its paper: a disc on transparency.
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
    artwork = Artwork(
      id: 1,
      profileId: 1,
      lessonId: 'sea.fish_01',
      photoPath: 'photos/p1/1.jpg',
      texturePath: 'photos/p1/1.png',
      animTier: 'wholeBody',
      createdAt: DateTime(2026, 11, 28),
    );
  });

  testWidgets('the clip is three whole loops of the drawing on its scene, '
      'with the badge in the corner', (tester) async {
    final writer = RecordingWriter();
    final maker = DeviceClipMaker(
      store: store,
      content: content,
      writer: writer,
      directory: () async => root,
    );
    final progress = <double>[];
    final file = await tester.runAsync(
      () => maker.make(artwork, look, onProgress: progress.add),
    );

    expect(file!.mimeType, 'video/mp4');
    expect(file.path, endsWith('kalemo.mp4'));
    expect(writer.format, (kClipWidth, kClipHeight, kClipFps));
    expect(writer.frames, hasLength(180), reason: '6 s at 30 fps');
    expect(writer.finished, isTrue);
    expect(progress.last, 1);

    final first = writer.frames.first;
    expect(first.length, kClipWidth * kClipHeight * 4);
    // Backdrop: the scene's sky at the top.
    final sky = pixel(first, kClipWidth, 360, 4);
    for (final (i, c) in [0xBD, 0xE9, 0xF7, 255].indexed) {
      expect(sky[i], closeTo(c, 2));
    }
    // The drawing in the middle.
    final middle = pixel(first, kClipWidth, 360, 580);
    expect(middle[0], greaterThan(180));
    expect(middle[1], lessThan(90));
    // The white badge in the bottom-left corner.
    final badge = pixel(first, kClipWidth, 60, 1225);
    expect(badge[0] + badge[1] + badge[2], greaterThan(3 * 230));
    // It moves, and comes back to where it started after each loop.
    expect(writer.frames[15], isNot(equals(first)));
    expect(writer.frames[60], equals(first));

    // A look at the frame (build/clip/frame.png).
    final png = img.encodePng(
      img.Image.fromBytes(
        width: kClipWidth,
        height: kClipHeight,
        bytes: writer.frames[15].buffer,
        numChannels: 4,
      ),
    );
    Directory('build/clip').createSync(recursive: true);
    File('build/clip/frame.png').writeAsBytesSync(png);
  });

  testWidgets('without a video encoder the clip is a looping GIF', (
    tester,
  ) async {
    final maker = DeviceClipMaker(
      store: store,
      content: content,
      writer: RecordingWriter(failOnStart: true),
      directory: () async => root,
    );
    final file = await tester.runAsync(() => maker.make(artwork, look));

    expect(file!.mimeType, 'image/gif');
    final gif = img.decodeGif(File(file.path).readAsBytesSync())!;
    expect(gif.width, kGifWidth);
    expect(gif.height, kGifHeight);
    expect(gif.numFrames, 30, reason: 'one 2 s loop at 15 fps');
    expect(gif.loopCount, 0, reason: 'forever');
  });

  testWidgets('a cancelled clip stops and leaves nothing behind', (
    tester,
  ) async {
    final writer = RecordingWriter();
    final maker = DeviceClipMaker(
      store: store,
      content: content,
      writer: writer,
      directory: () async => root,
    );
    final file = await tester.runAsync(
      () =>
          maker.make(artwork, look, cancelled: () => writer.frames.length >= 5),
    );
    expect(file, isNull);
    expect(writer.frames, hasLength(5));
    expect(writer.cancels, 1);
    expect(writer.finished, isFalse);
  });

  testWidgets('a drawing whose files are gone makes no clip', (tester) async {
    final maker = DeviceClipMaker(
      store: store,
      content: content,
      writer: RecordingWriter(),
      directory: () async => root,
    );
    final gone = artwork.copyWith(texturePath: const Value(null));
    expect(await tester.runAsync(() => maker.make(gone, look)), isNull);
  });

  test('clips are whole loops close to six seconds', () {
    expect(clipFrameCount(2), 180);
    expect(clipFrameCount(2 / 1.5), 200); // speed 1.5: five loops, 6.7 s
    expect(clipFrameCount(2 / 0.7), 171); // speed 0.7: two loops, 5.7 s
    expect(clipFrameCount(10), 300); // never less than one loop
  });

  test('the GIF encoder keeps every frame', () {
    final red = Uint8List(4 * 4 * 4);
    for (var i = 0; i < red.length; i += 4) {
      red
        ..[i] = 255
        ..[i + 3] = 255;
    }
    final bytes = encodeGif([red, red, red], 4, 4, 15);
    expect(img.decodeGif(bytes)!.numFrames, 3);
  });
}
