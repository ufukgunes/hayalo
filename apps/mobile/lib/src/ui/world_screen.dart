import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../state/app_state.dart';
import 'alive_screen.dart';
import 'lesson_access.dart';
import 'live_drawing.dart';
import 'theme.dart';
import 'widgets.dart';

/// Scenes of "My World", in the order of their tabs.
const List<String> kWorldScenes = [
  'ocean',
  'forest',
  'sky',
  'room',
  'valley',
  'space',
  'fairyland',
];

/// Always offered; the others once a path that is out uses them.
const Set<String> _alwaysScenes = {'ocean', 'forest', 'sky', 'room'};

const Map<String, String> _sceneEmoji = {
  'ocean': '🌊',
  'forest': '🌳',
  'sky': '☁️',
  'room': '🏠',
  'valley': '🌋',
  'space': '🪐',
  'fairyland': '🏰',
};

/// "My World" (SPEC §6.7): the drawings live in their scenes and move with
/// their presets. Lessons not drawn yet wait as shadows; tapping one opens
/// it. Dragging moves a drawing, tapping makes it jump.
class WorldScreen extends ConsumerWidget {
  const WorldScreen({required this.scene, super.key});

  final String scene;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final app = ref.watch(appProvider);
    final content = ref.watch(contentProvider);
    final mirrored = app.activeProfile?.leftHanded ?? false;

    final residents = [
      for (final a in app.artworks.reversed)
        if (app.world[a.id]?.sceneId == scene) a,
    ];
    final drawn = {for (final a in app.artworks) a.lessonId};
    final shadows = [
      for (final path in content.pathsFor(context.lang))
        for (final lesson in content.lessonsOf(path))
          if (content.animFor(lesson.id).scene == scene &&
              !drawn.contains(lesson.id))
            lesson,
    ];
    final names = {
      'ocean': l10n.sceneOcean,
      'forest': l10n.sceneForest,
      'sky': l10n.sceneSky,
      'room': l10n.sceneRoom,
      'valley': l10n.sceneValley,
      'space': l10n.sceneSpace,
      'fairyland': l10n.sceneFairyland,
    };
    // A monthly pack's scene appears with the pack.
    final used = {
      for (final path in content.pathsFor(context.lang))
        for (final id in path.lessons) content.animFor(id).scene,
      for (final item in app.world.values) item.sceneId,
    };
    final scenes = [
      for (final s in kWorldScenes)
        if (_alwaysScenes.contains(s) || used.contains(s) || s == scene) s,
    ];

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: ScenePainter(scene)),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final size = Size(box.maxWidth, box.maxHeight);
                final side = math.min(size.width, size.height) * 0.3;
                return Stack(
                  children: [
                    for (final (i, a) in residents.indexed)
                      _Resident(
                        key: ValueKey('resident-${a.id}'),
                        artwork: a,
                        item: app.world[a.id]!,
                        area: size,
                        side: side,
                        phase: i * 1.7,
                        // Drawings aligned with a lesson face its way; they
                        // turn round when they swim or walk back.
                        canTurn: a.animTier == 'regions' && !mirrored,
                      ),
                    if (shadows.isNotEmpty)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 96,
                        height: side * 0.8,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          children: [
                            for (final lesson in shadows)
                              _Shadow(lesson: lesson, size: side * 0.8),
                          ],
                        ),
                      ),
                    if (residents.isEmpty)
                      Align(
                        alignment: const Alignment(0, -0.3),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const HayaloMascot(size: 80),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Text(
                                    l10n.worldEmpty,
                                    key: const Key('world-empty'),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.topLeft,
                child: IconButton.filledTonal(
                  key: const Key('world-close'),
                  tooltip: l10n.back,
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              // One row that scrolls sideways: the shadows sit just above.
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final s in scenes)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          key: Key('scene-$s'),
                          avatar: Text(_sceneEmoji[s]!),
                          label: Text(names[s]!),
                          selected: s == scene,
                          onSelected: (_) => context.go('/world?scene=$s'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One drawing living in the scene: its own preset, a slow stroll for the
/// ones that move, a jump when tapped.
class _Resident extends ConsumerStatefulWidget {
  const _Resident({
    required this.artwork,
    required this.item,
    required this.area,
    required this.side,
    required this.phase,
    required this.canTurn,
    super.key,
  });

  final Artwork artwork;
  final WorldItem item;
  final Size area;
  final double side;
  final double phase;
  final bool canTurn;

  @override
  ConsumerState<_Resident> createState() => _ResidentState();
}

class _ResidentState extends ConsumerState<_Resident>
    with TickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  late final AnimationController _jump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  double _seconds = 0;
  Offset? _drag;

  bool get _strolls => switch (widget.artwork.preset) {
    'swim' || 'walk' || 'fly' => true,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    if (_strolls) unawaited(_ticker.start());
  }

  @override
  void dispose() {
    _ticker.dispose();
    _jump.dispose();
    super.dispose();
  }

  void _tick(Duration elapsed) => setState(
    () => _seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond,
  );

  @override
  Widget build(BuildContext context) {
    final area = widget.area;
    final side = widget.side * widget.item.scale;
    final t = _seconds * 0.35 + widget.phase;
    final stroll = _strolls ? math.sin(t) * area.width * 0.12 : 0.0;
    // Moving right while the drawing faces left (lesson drawings do).
    final turned = widget.canTurn && _strolls && math.cos(t) > 0;
    final centre =
        _drag ??
        Offset(widget.item.x * area.width, widget.item.y * area.height);

    return Positioned(
      left: centre.dx + stroll - side / 2,
      top: centre.dy - side / 2,
      width: side,
      height: side,
      child: GestureDetector(
        key: Key('world-${widget.artwork.id}'),
        onTap: () => unawaited(_jump.forward(from: 0)),
        onPanStart: (_) => setState(() => _drag = centre),
        onPanUpdate: (d) => setState(() => _drag = _drag! + d.delta),
        onPanEnd: (_) {
          final at = _drag!;
          setState(() => _drag = null);
          unawaited(
            ref
                .read(appProvider.notifier)
                .moveInWorld(
                  widget.artwork.id,
                  at.dx / area.width,
                  at.dy / area.height,
                ),
          );
        },
        child: AnimatedBuilder(
          animation: _jump,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, -math.sin(math.pi * _jump.value) * side * 0.4),
            child: child,
          ),
          child: Transform.flip(
            flipX: turned,
            child: LiveDrawingView(artwork: widget.artwork),
          ),
        ),
      ),
    );
  }
}

/// A lesson not drawn yet: its outline as a soft shadow. Tapping opens it
/// (or says why it cannot be opened yet).
class _Shadow extends ConsumerWidget {
  const _Shadow({required this.lesson, required this.size});

  final Lesson lesson;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: GestureDetector(
      key: Key('shadow-${lesson.id}'),
      onTap: () => openLesson(context, ref, lesson),
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _SilhouettePainter(lesson.template)),
      ),
    ),
  );
}

class _SilhouettePainter extends CustomPainter {
  _SilhouettePainter(this.template);

  final LessonTemplate template;

  @override
  void paint(Canvas canvas, Size size) {
    final box = template.bbox;
    final scale = math.min(size.width / box.width, size.height / box.height);
    canvas
      ..translate(
        (size.width - box.width * scale) / 2,
        (size.height - box.height * scale) / 2,
      )
      ..scale(scale)
      ..translate(-box.left, -box.top);
    final path = Path();
    for (final poly in template.silhouette) {
      if (poly.length < 3) continue;
      path.addPolygon([for (final p in poly) Offset(p.x, p.y)], true);
    }
    canvas
      ..drawPath(path, Paint()..color = const Color(0x40000000))
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 / scale
          ..color = const Color(0x66FFFFFF),
      );
  }

  @override
  bool shouldRepaint(_SilhouettePainter oldDelegate) =>
      oldDelegate.template != template;
}

/// Backdrops of the scenes, drawn in code (placeholder art).
class ScenePainter extends CustomPainter {
  const ScenePainter(this.scene);

  final String scene;

  @override
  void paint(Canvas canvas, Size size) {
    final (top, bottom) = kSceneColors[scene] ?? kSceneColors['room']!;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(rect),
    );
    final w = size.width;
    final h = size.height;
    final paint = Paint();
    switch (scene) {
      case 'ocean':
        paint.color = const Color(0xFFF4D58D);
        canvas.drawOval(
          Rect.fromLTWH(-w * 0.2, h * 0.86, w * 1.4, h * 0.4),
          paint,
        );
        paint.color = const Color(0xFF2A9D8F);
        for (final x in [0.12, 0.3, 0.78, 0.9]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(w * x, h * 0.7, w * 0.03, h * 0.2),
              const Radius.circular(8),
            ),
            paint,
          );
        }
        paint.color = const Color(0x66FFFFFF);
        for (final (x, y, r) in [
          (0.2, 0.3, 8.0),
          (0.7, 0.2, 12.0),
          (0.5, 0.5, 6.0),
        ]) {
          canvas.drawCircle(Offset(w * x, h * y), r, paint);
        }
      case 'forest':
        paint.color = const Color(0xFF74C69D);
        canvas.drawRect(Rect.fromLTWH(0, h * 0.72, w, h * 0.28), paint);
        for (final x in [0.08, 0.3, 0.72, 0.92]) {
          paint.color = const Color(0xFF8D6E63);
          canvas.drawRect(
            Rect.fromLTWH(w * x - 6, h * 0.55, 12, h * 0.18),
            paint,
          );
          paint.color = const Color(0xFF40916C);
          canvas.drawCircle(Offset(w * x, h * 0.52), w * 0.09, paint);
        }
      case 'sky':
        paint.color = const Color(0xFFFFFFFF);
        for (final (x, y) in [(0.2, 0.2), (0.7, 0.35), (0.4, 0.6)]) {
          canvas
            ..drawCircle(Offset(w * x, h * y), w * 0.07, paint)
            ..drawCircle(Offset(w * (x + 0.07), h * y), w * 0.09, paint)
            ..drawCircle(Offset(w * (x + 0.15), h * y), w * 0.06, paint);
        }
      case 'space':
        // A night sky with stars, a ringed planet and the moon's surface.
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF26305E), Color(0xFF4A4C8F)],
            ).createShader(rect),
        );
        paint.color = const Color(0xFFFFF6C8);
        for (final (x, y, r) in [
          (0.1, 0.12, 2.5),
          (0.3, 0.07, 2.0),
          (0.52, 0.17, 3.0),
          (0.9, 0.42, 2.5),
          (0.14, 0.38, 2.0),
          (0.42, 0.31, 1.8),
          (0.68, 0.5, 2.2),
          (0.24, 0.6, 2.5),
          (0.86, 0.63, 2.0),
          (0.55, 0.68, 1.8),
          (0.06, 0.76, 2.2),
        ]) {
          canvas.drawCircle(Offset(w * x, h * y), r * w / 200, paint);
        }
        final planet = Offset(w * 0.78, h * 0.2);
        paint.color = const Color(0xFFE9A66B);
        canvas.drawCircle(planet, w * 0.09, paint);
        canvas.drawOval(
          Rect.fromCenter(center: planet, width: w * 0.34, height: w * 0.07),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.014
            ..color = const Color(0xFFF6D19B),
        );
        paint.color = const Color(0xFFB8B3C9);
        canvas.drawOval(
          Rect.fromLTWH(-w * 0.2, h * 0.8, w * 1.4, h * 0.4),
          paint,
        );
        paint.color = const Color(0xFF9F99B5);
        for (final (x, y, r) in [(0.2, 0.86, 0.07), (0.56, 0.88, 0.05)]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(w * x, h * y),
              width: w * r * 2,
              height: w * r,
            ),
            paint,
          );
        }
      case 'fairyland':
        // A rainbow over green hills, a little castle on the far one.
        for (final (i, c) in const [
          Color(0xFFF4A6A6),
          Color(0xFFF9D38C),
          Color(0xFFF6EE9B),
          Color(0xFFB5E3A5),
          Color(0xFFA8D2F5),
          Color(0xFFC9B6F2),
        ].indexed) {
          final d = w * (1.25 - i * 0.07);
          canvas.drawArc(
            Rect.fromCenter(
              center: Offset(w * 0.42, h * 0.72),
              width: d,
              height: d,
            ),
            math.pi,
            math.pi,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = w * 0.035
              ..color = c,
          );
        }
        paint.color = const Color(0xFF9ED39A);
        canvas.drawOval(
          Rect.fromLTWH(-w * 0.3, h * 0.69, w * 1.0, h * 0.5),
          paint,
        );
        paint.color = const Color(0xFFE8D8F5);
        canvas
          ..drawRect(Rect.fromLTWH(w * 0.7, h * 0.6, w * 0.16, h * 0.09), paint)
          ..drawRect(
            Rect.fromLTWH(w * 0.67, h * 0.56, w * 0.05, h * 0.13),
            paint,
          )
          ..drawRect(
            Rect.fromLTWH(w * 0.84, h * 0.56, w * 0.05, h * 0.13),
            paint,
          );
        paint.color = const Color(0xFFD98FB5);
        for (final x in [0.695, 0.865]) {
          canvas.drawPath(
            Path()
              ..moveTo(w * (x - 0.035), h * 0.56)
              ..lineTo(w * x, h * 0.52)
              ..lineTo(w * (x + 0.035), h * 0.56)
              ..close(),
            paint,
          );
        }
        paint.color = const Color(0xFF8CC98A);
        canvas.drawOval(
          Rect.fromLTWH(w * 0.25, h * 0.68, w * 1.0, h * 0.5),
          paint,
        );
        paint.color = const Color(0xCCFFFFFF);
        for (final (x, y) in [
          (0.15, 0.2),
          (0.6, 0.12),
          (0.88, 0.3),
          (0.3, 0.45),
        ]) {
          canvas.drawCircle(Offset(w * x, h * y), w * 0.012, paint);
        }
      case 'valley':
        // A smoking volcano behind, a palm tree and ferns in front.
        paint.color = const Color(0xFFA47551);
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.42, h * 0.73)
            ..lineTo(w * 0.62, h * 0.4)
            ..lineTo(w * 0.74, h * 0.4)
            ..lineTo(w * 0.96, h * 0.73)
            ..close(),
          paint,
        );
        paint.color = const Color(0xFFF4845F);
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.62, h * 0.4)
            ..lineTo(w * 0.74, h * 0.4)
            ..lineTo(w * 0.72, h * 0.47)
            ..lineTo(w * 0.69, h * 0.43)
            ..lineTo(w * 0.66, h * 0.49)
            ..lineTo(w * 0.64, h * 0.44)
            ..close(),
          paint,
        );
        paint.color = const Color(0xAAFFFFFF);
        canvas
          ..drawCircle(Offset(w * 0.68, h * 0.35), w * 0.045, paint)
          ..drawCircle(Offset(w * 0.73, h * 0.29), w * 0.06, paint)
          ..drawCircle(Offset(w * 0.8, h * 0.23), w * 0.075, paint);
        paint.color = const Color(0xFF8DBF6A);
        canvas.drawRect(Rect.fromLTWH(0, h * 0.72, w, h * 0.28), paint);
        paint.color = const Color(0xFF8D6E63);
        canvas.drawRect(
          Rect.fromLTWH(w * 0.16 - 7, h * 0.5, 14, h * 0.23),
          paint,
        );
        paint.color = const Color(0xFF4F9D5D);
        for (final a in [-2.9, -2.3, -1.7, -1.1, -0.5]) {
          canvas
            ..save()
            ..translate(w * 0.16, h * 0.5)
            ..rotate(a)
            ..drawOval(Rect.fromLTWH(0, -w * 0.025, w * 0.15, w * 0.05), paint)
            ..restore();
        }
        for (final x in [0.06, 0.34, 0.9]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(w * x, h * 0.73),
              width: w * 0.14,
              height: w * 0.07,
            ),
            paint,
          );
        }
      default:
        paint.color = const Color(0xFFE9C46A);
        canvas.drawRect(Rect.fromLTWH(0, h * 0.75, w, h * 0.25), paint);
        paint.color = const Color(0xFFBDE0FE);
        canvas.drawRect(
          Rect.fromLTWH(w * 0.6, h * 0.12, w * 0.28, h * 0.2),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(ScenePainter oldDelegate) => oldDelegate.scene != scene;
}
