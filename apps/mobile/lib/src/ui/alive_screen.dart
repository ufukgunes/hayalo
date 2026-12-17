import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/clip_writer.dart';
import '../data/database.dart';
import '../data/review.dart';
import '../data/share.dart';
import '../state/app_state.dart';
import 'badges_screen.dart';
import 'clip_maker.dart';
import 'live_drawing.dart';
import 'parent_gate.dart';
import 'theme.dart';
import 'widgets.dart';

/// Backdrop colours per "My World" scene (top, bottom).
const Map<String, (Color, Color)> kSceneColors = {
  'ocean': (Color(0xFFBDE9F7), Color(0xFF5BB8D6)),
  'forest': (Color(0xFFE3F4D7), Color(0xFF9BD08B)),
  'sky': (Color(0xFFE4F1FF), Color(0xFFA9CDF5)),
  'room': (Color(0xFFFFF3DC), Color(0xFFFFDFA8)),
  'valley': (Color(0xFFFFEBD6), Color(0xFFC3DFA0)),
  // Light enough for the dark text of the alive screen and the clip; the
  // world scene paints its own night sky.
  'space': (Color(0xFFE6E3FF), Color(0xFFB8B1EE)),
  'fairyland': (Color(0xFFFFE6F2), Color(0xFFE5D4FF)),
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

  /// A parent shares the drawing as a short video (SPEC §11): gate, a
  /// progress dialog while it renders, then the system share sheet.
  Future<void> _share(Artwork artwork, String scene, Rect? origin) async {
    if (!await showParentGate(context, ref.read(randomProvider)) || !mounted) {
      return;
    }
    final l10n = context.l10n;
    final (top, bottom) = kSceneColors[scene] ?? kSceneColors['room']!;
    final look = ClipLook(
      top: top,
      bottom: bottom,
      brand: l10n.appTitle,
      tagline: l10n.clipTagline,
      textDirection: Directionality.of(context),
    );
    final maker = ref.read(clipMakerProvider);
    final result = await showDialog<_ClipResult>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _ClipProgressDialog(
        make: (onProgress, cancelled) => maker.make(
          artwork,
          look,
          onProgress: onProgress,
          cancelled: cancelled,
        ),
      ),
    );
    if (!mounted || result == null) return; // Cancelled.
    final file = result.file;
    if (file == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.clipFailed)));
      return;
    }
    await ref.read(shareFileProvider)(
      file,
      text: l10n.shareText,
      origin: origin,
    );
  }

  /// Deletes the drawing, after the gate and one more question.
  Future<void> _delete(Artwork artwork) async {
    if (!await showParentGate(context, ref.read(randomProvider)) || !mounted) {
      return;
    }
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.artworkDeleteTitle),
        content: Text(l10n.artworkDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('alive-delete-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.profileDeleteConfirm),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    await ref.read(appProvider.notifier).deleteArtwork(artwork.id);
    if (mounted) context.go('/gallery');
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
                    Row(
                      children: [
                        IconButton(
                          key: const Key('alive-close'),
                          tooltip: l10n.close,
                          onPressed: () => context.go(back),
                          icon: const Icon(Icons.close_rounded),
                        ),
                        const Spacer(),
                        if (widget.fromGallery)
                          IconButton(
                            key: const Key('alive-delete'),
                            tooltip: l10n.artworkDelete,
                            onPressed: () => _delete(artwork),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        Builder(
                          builder: (context) => IconButton(
                            key: const Key('alive-share'),
                            tooltip: l10n.share,
                            onPressed: () {
                              final box =
                                  context.findRenderObject() as RenderBox?;
                              _share(
                                artwork,
                                scene,
                                box == null
                                    ? null
                                    : box.localToGlobal(Offset.zero) & box.size,
                              );
                            },
                            icon: const Icon(Icons.ios_share_rounded),
                          ),
                        ),
                      ],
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
                        const HayaloMascot(size: 96),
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
                    for (final text in celebrations(
                      l10n,
                      content,
                      context.lang,
                      app,
                      artwork.id,
                    ))
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Container(
                          key: const Key('alive-celebration'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: HayaloColors.sand,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.emoji_events_rounded,
                                color: HayaloColors.pencil,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  text,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      key: const Key('alive-world'),
                      style: FilledButton.styleFrom(
                        backgroundColor: HayaloColors.leaf,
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

/// How the clip dialog ended: [file] is `null` when nothing could be made.
class _ClipResult {
  const _ClipResult(this.file);

  final ClipFile? file;
}

/// Renders the clip with a progress bar and a way out. Pops a
/// [_ClipResult], or nothing when cancelled.
class _ClipProgressDialog extends StatefulWidget {
  const _ClipProgressDialog({required this.make});

  final Future<ClipFile?> Function(
    ValueChanged<double> onProgress,
    bool Function() cancelled,
  )
  make;

  @override
  State<_ClipProgressDialog> createState() => _ClipProgressDialogState();
}

class _ClipProgressDialogState extends State<_ClipProgressDialog> {
  final ValueNotifier<double> _progress = ValueNotifier(0);
  bool _cancelled = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    ClipFile? file;
    try {
      file = await widget.make((v) => _progress.value = v, () => _cancelled);
    } on Object catch (e) {
      debugPrint('clip: $e');
    }
    if (mounted && !_cancelled) Navigator.of(context).pop(_ClipResult(file));
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.clipMaking),
      content: ValueListenableBuilder<double>(
        valueListenable: _progress,
        builder: (context, value, _) => LinearProgressIndicator(
          key: const Key('clip-progress'),
          value: value,
          minHeight: 10,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('clip-cancel'),
          onPressed: () {
            _cancelled = true;
            Navigator.of(context).pop();
          },
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}

/// Paper confetti falling once from the top of the screen.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  static const List<Color> _colors = [
    HayaloColors.pencil,
    HayaloColors.eraser,
    HayaloColors.leaf,
    HayaloColors.deepSea,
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
