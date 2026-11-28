import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/clip_writer.dart';
import '../data/content_catalog.dart';
import '../data/database.dart';
import '../data/photo_store.dart';
import '../state/app_state.dart';
import 'live_drawing.dart';
import 'theme.dart';
import 'widgets.dart';

/// The shareable clip (SPEC §11): a vertical video of the drawing moving,
/// with a small logo and the tagline in a corner.
const int kClipWidth = 720;
const int kClipHeight = 1280;
const int kClipFps = 30;

/// About the 5 s SPEC §11 asks for, rounded to whole loops of the motion,
/// so a clip played on repeat has no seam.
const double kClipTargetSeconds = 6;

/// The GIF fallback: one loop, smaller and slower (GIFs are big).
const int kGifWidth = 360;
const int kGifHeight = 640;
const int kGifFps = 15;

/// The layout is drawn on a board of this size and scaled to the output.
const Size kClipBoard = Size(720, 1280);

/// Everything around the drawing.
@immutable
class ClipLook {
  const ClipLook({
    required this.top,
    required this.bottom,
    required this.brand,
    required this.tagline,
    this.textDirection = TextDirection.ltr,
  });

  /// Backdrop gradient (the drawing's scene).
  final Color top;
  final Color bottom;

  /// "Kalemo".
  final String brand;

  /// "Draw it. Watch it come alive."
  final String tagline;

  final TextDirection textDirection;
}

/// Makes a clip of an artwork. [onProgress] goes from 0 to 1; [cancelled]
/// is asked between frames. `null`: cancelled, or nothing to show.
abstract interface class ClipMaker {
  Future<ClipFile?> make(
    Artwork artwork,
    ClipLook look, {
    ValueChanged<double>? onProgress,
    bool Function()? cancelled,
  });
}

final clipMakerProvider = Provider<ClipMaker>(
  (ref) => DeviceClipMaker(
    store: ref.watch(photoStoreProvider),
    content: ref.watch(contentProvider),
  ),
);

/// Paints one frame of the clip on [canvas] of [size] (9:16).
void paintClipFrame(
  Canvas canvas,
  Size size, {
  required LiveDrawing drawing,
  required Float32List positions,
  required double seconds,
  required ClipLook look,
}) {
  canvas
    ..save()
    ..scale(size.width / kClipBoard.width);
  final board = Offset.zero & kClipBoard;
  canvas.drawRect(
    board,
    Paint()
      ..shader = ui.Gradient.linear(board.topCenter, board.bottomCenter, [
        look.top,
        look.bottom,
      ]),
  );

  const area = Rect.fromLTWH(40, 120, 640, 920);
  canvas
    ..save()
    ..translate(area.left, area.top);
  DrawingPainter(
    image: drawing.image,
    mesh: drawing.mesh,
    positions: positions,
    padding: drawingPadding(drawing.preset),
  ).paint(canvas, area.size);
  if (drawing.preset == AnimPreset.sticker) {
    paintSparkles(canvas, area.size, seconds);
  }
  canvas.restore();

  _paintBadge(canvas, look);
  canvas.restore();
}

/// The app's own font (see [kalemoTheme]); the system's where it is missing.
const String _font = 'Roboto';

/// Mascot, name and tagline on a white card in the bottom corner.
void _paintBadge(Canvas canvas, ClipLook look) {
  final brand = TextPainter(
    text: TextSpan(
      text: look.brand,
      style: const TextStyle(
        fontFamily: _font,
        fontSize: 40,
        height: 1.15,
        fontWeight: FontWeight.w800,
        color: KalemoColors.ink,
      ),
    ),
    textDirection: look.textDirection,
  )..layout();
  final tagline = TextPainter(
    text: TextSpan(
      text: look.tagline,
      style: const TextStyle(
        fontFamily: _font,
        fontSize: 27,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: KalemoColors.deepSea,
      ),
    ),
    textDirection: look.textDirection,
  )..layout(maxWidth: 470);
  const pad = 20.0;
  const gap = 14.0;
  const mascot = Size(54, 90);
  final textWidth = math.max(brand.width, tagline.width);
  final width = pad + mascot.width + gap + textWidth + pad + 6;
  final height =
      math.max(mascot.height, brand.height + tagline.height) + 2 * pad - 8;
  final rtl = look.textDirection == TextDirection.rtl;
  const margin = 32.0;
  final left = rtl ? kClipBoard.width - margin - width : margin;
  final top = kClipBoard.height - margin - height;
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, width, height),
      const Radius.circular(30),
    ),
    Paint()..color = Colors.white.withValues(alpha: 0.92),
  );
  final mascotLeft = rtl ? left + width - pad - mascot.width : left + pad;
  canvas
    ..save()
    ..translate(mascotLeft, top + (height - mascot.height) / 2);
  const MascotPainter().paint(canvas, mascot);
  canvas.restore();
  final textLeft = rtl
      ? mascotLeft - gap - textWidth
      : mascotLeft + mascot.width + gap;
  final textTop = top + (height - brand.height - tagline.height) / 2;
  double align(TextPainter t) =>
      rtl ? textLeft + textWidth - t.width : textLeft;
  brand.paint(canvas, Offset(align(brand), textTop));
  tagline.paint(canvas, Offset(align(tagline), textTop + brand.height));
  brand.dispose();
  tagline.dispose();
}

/// Renders frames of [drawing] as raw RGBA.
class ClipFrames {
  ClipFrames(this.drawing, this.look)
    : _positions = Float32List.fromList(drawing.mesh.rest);

  final LiveDrawing drawing;
  final ClipLook look;
  final Float32List _positions;

  Future<Uint8List> render(double seconds, int width, int height) async {
    drawing.deformer.apply(seconds, _positions);
    final recorder = ui.PictureRecorder();
    paintClipFrame(
      Canvas(recorder),
      Size(width.toDouble(), height.toDouble()),
      drawing: drawing,
      positions: _positions,
      seconds: seconds,
      look: look,
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    picture.dispose();
    try {
      final data = await image.toByteData();
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }
}

/// Frames in a clip of whole loops close to [kClipTargetSeconds].
int clipFrameCount(double loopSeconds, {int fps = kClipFps}) {
  final loops = math.max(1, (kClipTargetSeconds / loopSeconds).round());
  return (loops * loopSeconds * fps).round();
}

class _Cancelled implements Exception {
  const _Cancelled();
}

/// Renders on this device: an MP4 through [writer], or a GIF (in pure Dart)
/// when the device cannot write the video.
class DeviceClipMaker implements ClipMaker {
  DeviceClipMaker({
    required this.store,
    required this.content,
    this.writer = const PlatformClipWriter(),
    Future<Directory> Function()? directory,
  }) : _directory = directory ?? getTemporaryDirectory;

  final PhotoStore store;
  final ContentCatalog content;
  final ClipWriter writer;
  final Future<Directory> Function() _directory;

  @override
  Future<ClipFile?> make(
    Artwork artwork,
    ClipLook look, {
    ValueChanged<double>? onProgress,
    bool Function()? cancelled,
  }) async {
    final drawing = await loadArtworkDrawing(
      artwork,
      store: store,
      content: content,
    );
    if (drawing == null) return null;
    final dir = Directory(p.join((await _directory()).path, 'clips'))
      ..createSync(recursive: true);
    final frames = ClipFrames(drawing, look);
    void check() {
      if (cancelled?.call() ?? false) throw const _Cancelled();
    }

    try {
      try {
        return await _video(frames, dir, onProgress, check);
      } on _Cancelled {
        rethrow;
      } on Object catch (e) {
        debugPrint('clip: no video ($e); making a GIF');
        return await _gif(frames, dir, onProgress, check);
      }
    } on _Cancelled {
      return null;
    } finally {
      drawing.dispose();
    }
  }

  Future<ClipFile> _video(
    ClipFrames frames,
    Directory dir,
    ValueChanged<double>? onProgress,
    void Function() check,
  ) async {
    final path = p.join(dir.path, 'kalemo.mp4');
    final count = clipFrameCount(frames.drawing.loopSeconds);
    await writer.start(
      path: path,
      width: kClipWidth,
      height: kClipHeight,
      fps: kClipFps,
    );
    // The platform encodes frame i while Dart renders frame i + 1.
    Future<void>? encoding;
    try {
      for (var i = 0; i < count; i++) {
        check();
        final rgba = await frames.render(i / kClipFps, kClipWidth, kClipHeight);
        await encoding;
        encoding = writer.add(rgba);
        onProgress?.call((i + 1) / count);
      }
      await encoding;
      await writer.finish();
    } on Object {
      try {
        await encoding;
      } on Object {
        // Already failing.
      }
      await writer.cancel();
      rethrow;
    }
    return ClipFile(path, 'video/mp4');
  }

  Future<ClipFile> _gif(
    ClipFrames frames,
    Directory dir,
    ValueChanged<double>? onProgress,
    void Function() check,
  ) async {
    final count = (frames.drawing.loopSeconds * kGifFps).round();
    final rgba = <Uint8List>[];
    for (var i = 0; i < count; i++) {
      check();
      rgba.add(await frames.render(i / kGifFps, kGifWidth, kGifHeight));
      onProgress?.call(0.5 * (i + 1) / count);
    }
    final bytes = await Isolate.run(
      () => encodeGif(rgba, kGifWidth, kGifHeight, kGifFps),
    );
    check();
    final path = p.join(dir.path, 'kalemo.gif');
    File(path).writeAsBytesSync(bytes, flush: true);
    onProgress?.call(1);
    return ClipFile(path, 'image/gif');
  }
}

/// An endlessly looping GIF of RGBA [frames].
Uint8List encodeGif(List<Uint8List> frames, int width, int height, int fps) {
  final encoder = img.GifEncoder(samplingFactor: 20);
  final delay = (100 / fps).round(); // hundredths of a second
  for (final frame in frames) {
    encoder.addFrame(
      img.Image.fromBytes(
        width: width,
        height: height,
        bytes: frame.buffer,
        bytesOffset: frame.offsetInBytes,
        numChannels: 4,
      ),
      duration: delay,
    );
  }
  return encoder.finish()!;
}
