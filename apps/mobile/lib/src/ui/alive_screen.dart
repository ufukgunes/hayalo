import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/review.dart';
import '../state/app_state.dart';
import 'parent_gate.dart';
import 'live_drawing.dart';
import 'theme.dart';
import 'widgets.dart';

/// Backdrop colours per "My World" scene (top, bottom).
const Map<String, (Color, Color)> kSceneColors = {
  'ocean': (Color(0xFFBDE9F7), Color(0xFF5BB8D6)),
  'forest': (Color(0xFFE3F4D7), Color(0xFF9BD08B)),
  'sky': (Color(0xFFE4F1FF), Color(0xFFA9CDF5)),
  'room': (Color(0xFFFFF3DC), Color(0xFFFFDFA8)),
};

/// The wow moment (SPEC §6.6): the photographed drawing moves on screen,
/// with confetti and praise from the mascot.
class AliveScreen extends ConsumerStatefulWidget {
  const AliveScreen({
    required this.artworkId,
    this.fromGallery = false,
    super.key,
  });

  final int artworkId;

  /// Opened from the gallery: no confetti, and "continue" goes back there.
  final bool fromGallery;

  @override
  ConsumerState<AliveScreen> createState() => _AliveScreenState();
}

class _AliveScreenState extends ConsumerState<AliveScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.fromGallery) _confetti.forward();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  /// Goes on to [target]. After the first lesson's drawing a parent is
  /// offered the paywall once, behind the gate (SPEC §8); a child who
  /// cannot pass the gate simply carries on.
  ///
  /// Later, once [kReviewAfterDrawings] drawings have come alive, a parent
  /// is asked once (again behind the gate) whether to rate the app (§11).
  Future<void> _leave(String target, {required bool lessonDrawing}) async {
    final app = ref.read(appProvider);
    final controller = ref.read(appProvider.notifier);
    if (widget.fromGallery) {
      context.go(target);
      return;
    }
    if (lessonDrawing && !app.fullAccess && !app.settings.paywallShown) {
      await controller.markPaywallShown();
      if (!mounted) return;
      final passed = await showParentGate(context, ref.read(randomProvider));
      if (!mounted) return;
      context.go(
        passed
            ? '/paywall?first=1&then=${Uri.encodeComponent(target)}'
            : target,
      );
      return;
    }
    final alive = app.artworks
        .where((a) => a.animTier == 'regions' || a.animTier == 'wholeBody')
        .length;
    if (!app.settings.reviewAsked && alive >= kReviewAfterDrawings) {
      await controller.markReviewAsked();
      if (!mounted) return;
      if (await showParentGate(context, ref.read(randomProvider)) &&
          mounted &&
          await _askForReview()) {
        await ref.read(reviewRequestProvider)();
      }
      if (!mounted) return;
    }
    context.go(target);
  }

  /// Parent-facing: why a rating helps, and a way to say no.
  Future<bool> _askForReview() async {
    final l10n = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.reviewTitle),
        content: Text(l10n.reviewBody),
        actions: [
          TextButton(
            key: const Key('review-later'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.reviewLater),
          ),
          FilledButton(
            key: const Key('review-yes'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.reviewYes),
          ),
        ],
      ),
    );
    return yes ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final app = ref.watch(appProvider);
    final artwork = app.artworks
        .where((a) => a.id == widget.artworkId)
        .firstOrNull;
    final back = widget.fromGallery ? '/gallery' : '/';
    if (artwork == null) {
      // E.g. the profile changed underneath: nothing to show, go back.
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l10n.close,
            onPressed: () => context.go(back),
            icon: const Icon(Icons.close_rounded),
          ),
        ),
      );
    }
    final content = ref.watch(contentProvider);
    final lessonId = artwork.lessonId;
    final lesson = lessonId == null ? null : content.lesson(lessonId);
    final scene = content.animFor(lessonId).scene;
    final (top, bottom) = kSceneColors[scene] ?? kSceneColors['room']!;
    final inWorld = app.world.containsKey(artwork.id);
    final name = app.activeProfile?.name ?? '';

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, bottom],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        key: const Key('alive-close'),
                        tooltip: l10n.close,
                        onPressed: () => context.go(back),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                    Expanded(
                      child: LiveDrawingView(
                        key: ValueKey(artwork.id),
                        artwork: artwork,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const KalemoMascot(size: 96),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.aliveTitle,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  l10n.alivePraise(name),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      key: const Key('alive-world'),
                      style: FilledButton.styleFrom(
                        backgroundColor: KalemoColors.leaf,
                        minimumSize: const Size.fromHeight(56),
                      ),
                      onPressed: () async {
                        await ref
                            .read(appProvider.notifier)
                            .placeInWorld(artwork.id, scene);
                        await _leave(
                          '/world?scene=$scene',
                          lessonDrawing: lesson != null,
                        );
                      },
                      icon: const Icon(Icons.public_rounded),
                      label: Text(
                        inWorld ? l10n.aliveSeeWorld : l10n.aliveAddWorld,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (lesson != null) ...[
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const Key('alive-again'),
                              onPressed: () =>
                                  context.go('/lesson/${lesson.id}'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(64, 56),
                                backgroundColor: Colors.white,
                                shape: const StadiumBorder(),
                              ),
                              icon: const Icon(Icons.replay_rounded),
                              label: Text(l10n.aliveAgain),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: FilledButton(
                            key: const Key('alive-continue'),
                            onPressed: () =>
                                _leave(back, lessonDrawing: lesson != null),
                            child: Text(l10n.aliveContinue),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            IgnorePointer(
              child: CustomPaint(painter: _ConfettiPainter(_confetti)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paper confetti falling once from the top of the screen.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  static const List<Color> _colors = [
    KalemoColors.pencil,
    KalemoColors.eraser,
    KalemoColors.leaf,
    KalemoColors.deepSea,
    Color(0xFFB388EB),
  ];

  // Fixed seed: the same shower every time (and in tests).
  static final List<List<double>> _pieces = () {
    final random = math.Random(7);
    return [
      for (var i = 0; i < 70; i++)
        [
          random.nextDouble(), // x
          random.nextDouble() * 0.6, // start delay
          0.7 + random.nextDouble() * 0.6, // fall speed
          random.nextDouble() * math.pi * 2, // spin phase
          6 + random.nextDouble() * 8, // size
          random.nextInt(_colors.length).toDouble(),
        ],
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1) return;
    final paint = Paint();
    for (final p in _pieces) {
      final local = (t - p[1] * 0.5) * p[2] * 1.6;
      if (local <= 0) continue;
      final y = -20 + local * (size.height + 40);
      if (y > size.height + 20) continue;
      final x = p[0] * size.width + 18 * math.sin(local * 9 + p[3]);
      final fade = t > 0.8 ? (1 - t) / 0.2 : 1.0;
      paint.color = _colors[p[5].toInt()].withValues(alpha: fade);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(local * 7 + p[3])
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: p[4], height: p[4] * 0.6),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => false;
}
