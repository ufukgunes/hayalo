import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import '../data/content_catalog.dart';
import '../data/database.dart';
import '../data/photo_store.dart';
import '../state/app_state.dart';

/// A drawing ready to be animated: its texture, mesh and motion.
class LiveDrawing {
  LiveDrawing({
    required this.image,
    required this.mesh,
    required this.deformer,
    required this.preset,
    this.loopSeconds = kAnimLoopSeconds,
  });

  final ui.Image image;
  final DrawingMesh mesh;
  final DrawingDeformer deformer;
  final AnimPreset preset;

  /// The motion repeats exactly after this long.
  final double loopSeconds;

  void dispose() => image.dispose();
}

/// Decodes a texture PNG and builds its mesh and deformer (SPEC §5 steps
/// 7–8). [toTemplate] is given only for a drawing aligned with its lesson.
Future<LiveDrawing> loadLiveDrawing(
  Uint8List texturePng, {
  required AnimPreset preset,
  AnimSpec spec = const AnimSpec(preset: AnimPreset.wiggle, scene: 'room'),
  Affine2? toTemplate,
  BBox? templateBox,
}) async {
  final codec = await ui.instantiateImageCodec(texturePng);
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  final rgba = (await image.toByteData())!.buffer.asUint8List();
  final alpha = Uint8List(image.width * image.height);
  for (var i = 0; i < alpha.length; i++) {
    alpha[i] = rgba[i * 4 + 3];
  }
  final mesh = DrawingMesh.fromAlpha(
    alpha: alpha,
    width: image.width,
    height: image.height,
  );
  return LiveDrawing(
    image: image,
    mesh: mesh,
    preset: preset,
    loopSeconds: spec.params.speed > 0
        ? kAnimLoopSeconds / spec.params.speed
        : kAnimLoopSeconds,
    deformer: buildDeformer(
      mesh: mesh,
      preset: preset,
      params: spec.params,
      regions: spec.regions,
      toTemplate: toTemplate,
      templateBox: templateBox,
    ),
  );
}

/// Longest side a photo is decoded at when it stands in for a texture:
/// plenty for the screen, a fraction of the memory of a 12 MP photo.
const int _photoSide = 1000;

/// The whole photo as a gently rocking sticker: for drawings the pipeline
/// could not process at all, and photos saved before it existed. Every
/// drawing comes alive, even then (SPEC §5 steps 9–10).
Future<LiveDrawing> loadPhotoSticker(Uint8List photo) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(photo);
  final codec = await ui.instantiateImageCodecWithSize(
    buffer,
    getTargetSize: (width, height) {
      final scale = math.min(1.0, _photoSide / math.max(width, height));
      return ui.TargetImageSize(
        width: (width * scale).round(),
        height: (height * scale).round(),
      );
    },
  );
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  final mesh = DrawingMesh.fromAlpha(
    alpha: Uint8List(image.width * image.height)
      ..fillRange(0, image.width * image.height, 255),
    width: image.width,
    height: image.height,
  );
  return LiveDrawing(
    image: image,
    mesh: mesh,
    preset: AnimPreset.sticker,
    deformer: StickerDeformer(mesh),
  );
}

/// The artwork ready to move: its texture with the lesson's motion, or, when
/// there is no usable texture, the whole photo as a sticker. `null` only
/// when not even the photo decodes.
Future<LiveDrawing?> loadArtworkDrawing(
  Artwork artwork, {
  required PhotoStore store,
  required ContentCatalog content,
}) async {
  final texture = artwork.texturePath;
  if (texture != null) {
    try {
      final spec = content.animFor(artwork.lessonId);
      final lesson = artwork.lessonId == null
          ? null
          : content.lesson(artwork.lessonId!);
      final aligned =
          artwork.animTier == 'regions' &&
          artwork.toTemplate?.length == 6 &&
          lesson != null;
      final drawing = await loadLiveDrawing(
        await store.file(texture).readAsBytes(),
        preset: AnimPreset.tryParse(artwork.preset ?? '') ?? spec.preset,
        spec: spec,
        toTemplate: aligned ? Affine2.fromList(artwork.toTemplate!) : null,
        templateBox: aligned ? lesson.template.bbox : null,
      );
      if (!drawing.mesh.isEmpty) return drawing;
      drawing.dispose();
    } on Object {
      // Falls back to the photo.
    }
  }
  try {
    return await loadPhotoSticker(
      await store.file(artwork.photoPath).readAsBytes(),
    );
  } on Object {
    return null;
  }
}

/// Room around a drawing for its motion (a hop or a whole turn needs the
/// most).
double drawingPadding(AnimPreset preset) =>
    preset == AnimPreset.hop || preset == AnimPreset.spin ? 0.22 : 0.12;

/// Presets that twinkle: the sticker fallback and the spin.
bool sparkles(AnimPreset preset) =>
    preset == AnimPreset.sticker || preset == AnimPreset.spin;

/// Shows an artwork moving with its preset. Until it is ready the plain
/// photo is shown; a drawing that could not be processed rocks as a sticker
/// of the whole photo. The child never sees an error (SPEC §5 step 9).
class LiveDrawingView extends ConsumerStatefulWidget {
  const LiveDrawingView({required this.artwork, super.key});

  final Artwork artwork;

  @override
  ConsumerState<LiveDrawingView> createState() => _LiveDrawingViewState();
}

class _LiveDrawingViewState extends ConsumerState<LiveDrawingView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<double> _seconds = ValueNotifier(0);
  LiveDrawing? _drawing;
  Float32List? _positions;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final drawing = await loadArtworkDrawing(
      widget.artwork,
      store: ref.read(photoStoreProvider),
      content: ref.read(contentProvider),
    );
    if (drawing == null) return; // Not even the photo decodes.
    if (!mounted) {
      drawing.dispose();
      return;
    }
    final ready = drawing;
    setState(() {
      _drawing = ready;
      _positions = Float32List.fromList(ready.mesh.rest);
    });
    unawaited(_ticker.start());
  }

  void _tick(Duration elapsed) {
    final drawing = _drawing;
    if (drawing == null) return;
    final t = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    drawing.deformer.apply(t, _positions!);
    _seconds.value = t;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    _drawing?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drawing = _drawing;
    if (drawing == null) {
      return Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.file(
            ref.watch(photoStoreProvider).file(widget.artwork.photoPath),
            key: const Key('live-photo'),
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      );
    }
    return CustomPaint(
      key: const Key('live-drawing'),
      painter: DrawingPainter(
        image: drawing.image,
        mesh: drawing.mesh,
        positions: _positions!,
        padding: drawingPadding(drawing.preset),
        repaint: _seconds,
      ),
      foregroundPainter: sparkles(drawing.preset)
          ? _SparklePainter(_seconds)
          : null,
      child: const SizedBox.expand(),
    );
  }
}

/// Twinkling stars around a drawing, [seconds] into its loop.
void paintSparkles(Canvas canvas, Size size, double seconds) {
  const stars = [
    (0.12, 0.18, 0.0),
    (0.86, 0.14, 0.7),
    (0.92, 0.62, 1.3),
    (0.08, 0.7, 0.4),
    (0.5, 0.05, 1.0),
  ];
  final paint = Paint();
  for (final (fx, fy, phase) in stars) {
    final k = 0.5 + 0.5 * math.sin(math.pi * (seconds + phase));
    final r = size.shortestSide * 0.035 * (0.4 + 0.6 * k);
    final c = Offset(fx * size.width, fy * size.height);
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r);
    canvas.drawPath(
      path,
      paint..color = const Color(0xFFFFD166).withValues(alpha: k),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.seconds) : super(repaint: seconds);

  final ValueListenable<double> seconds;

  @override
  void paint(Canvas canvas, Size size) =>
      paintSparkles(canvas, size, seconds.value);

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => false;
}
