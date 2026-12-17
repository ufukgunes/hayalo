import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/screen_awake.dart';
import '../state/app_state.dart';
import 'capture_flow.dart';
import 'trace_screen.dart';
import 'theme.dart';
import 'widgets.dart';

/// Lesson player: each step is animated once, then waits while the child
/// draws it on paper. Earlier steps are grey, the current one is coloured.
class LessonPlayerScreen extends ConsumerStatefulWidget {
  const LessonPlayerScreen({required this.lessonId, super.key});

  final String lessonId;

  @override
  ConsumerState<LessonPlayerScreen> createState() => _LessonPlayerState();
}

class _LessonPlayerState extends ConsumerState<LessonPlayerScreen>
    with SingleTickerProviderStateMixin {
  static const List<double> _speeds = [0.5, 1, 1.5];

  late final AnimationController _anim = AnimationController(vsync: this);
  late final Lesson? _lesson = ref
      .read(contentProvider)
      .lesson(widget.lessonId);
  late final LessonGeometry? _geometry = ref
      .read(contentProvider)
      .geometry(widget.lessonId);

  // Read up front: `ref` cannot be used in dispose().
  late final AppController _app;
  late final Narrator _narrator;
  late final AppLifecycleListener _lifecycle;

  /// The screen stays on while the child draws a step on paper, but not
  /// forever on a phone left on the table.
  static const Duration _awakeFor = Duration(minutes: 10);
  final ScreenAwake _awake = ScreenAwake();
  Timer? _awakeTimer;

  /// Time spent in the lesson, for the parent panel.
  final Stopwatch _time = Stopwatch()..start();

  int _step = 0;
  double _speed = 1;
  bool _started = false;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    _app = ref.read(appProvider.notifier);
    _narrator = ref.read(narratorProvider);
    // In the background nobody is drawing along: no time, no voice. Trace
    // mode lies over this screen, so this covers it too.
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _time.stop();
        unawaited(_narrator.stop());
      },
      onShow: _time.start,
    );
  }

  void _stayAwake() {
    _awake.hold();
    _awakeTimer?.cancel();
    _awakeTimer = Timer(_awakeFor, _awake.release);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lesson = _lesson;
    if (_started || lesson == null) return;
    _started = true;
    // Resume where the child left off.
    final stored = ref.read(appProvider).progress[lesson.id];
    if (stored?.status == LessonStatus.inProgress) {
      _step = stored!.stepsDone.clamp(0, lesson.steps.length - 1);
    }
    _play();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _awakeTimer?.cancel();
    _awake.release();
    unawaited(_app.addActiveTime(_time.elapsed));
    _anim.dispose();
    super.dispose();
  }

  Duration _duration(LessonStep step) => Duration(
    milliseconds: (step.durationMs / _speed).round().clamp(1, 600000),
  );

  /// Animates the current step from the start and narrates it.
  void _play() {
    _stayAwake();
    final step = _lesson!.steps[_step];
    _anim.duration = _duration(step);
    unawaited(_anim.forward(from: 0));
    _narrate();
  }

  void _narrate() {
    final narrator = ref.read(narratorProvider);
    final lesson = _lesson!;
    final clip = lesson.steps[_step].audio[context.lang];
    if (!ref.read(appProvider).settings.soundOn || clip == null) {
      unawaited(narrator.stop());
      return;
    }
    unawaited(
      narrator.play(ref.read(contentProvider).assetKey(lesson.id, clip)),
    );
  }

  void _goTo(int step) {
    final lesson = _lesson!;
    final next = step.clamp(0, lesson.steps.length - 1);
    if (next == _step) return;
    setState(() => _step = next);
    unawaited(ref.read(appProvider.notifier).recordStep(lesson.id, next));
    _play();
  }

  void _setSpeed(double speed) {
    setState(() => _speed = speed);
    final wasRunning = _anim.isAnimating;
    _anim.duration = _duration(_lesson!.steps[_step]);
    if (wasRunning) unawaited(_anim.forward());
  }

  Future<void> _toggleSound() async {
    final on = ref.read(appProvider).settings.soundOn;
    await ref.read(appProvider.notifier).setSoundOn(!on);
    if (mounted) _narrate();
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    final lesson = _lesson!;
    unawaited(ref.read(narratorProvider).stop());
    await ref
        .read(appProvider.notifier)
        .completeLesson(lesson.id, lesson.steps.length);
    if (mounted) context.go('/done/${lesson.id}');
  }

  /// Trace mode: the lesson over the camera picture. The child can step
  /// through it there; the player continues from where they left off.
  Future<void> _openTrace() async {
    final lesson = _lesson!;
    if (!await ensureCameraAllowed(context, ref) || !mounted) return;
    _anim.stop();
    unawaited(ref.read(narratorProvider).stop());
    // A plain route, not a go_router one: the step changes made there
    // refresh the router, which would drop a pushed route's result.
    final result = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => TraceScreen(lessonId: lesson.id, initialStep: _step),
      ),
    );
    if (!mounted) return;
    if (result == kTraceFinished) {
      await _finish();
    } else if (result != null && result != _step) {
      _goTo(result);
    } else {
      _anim.value = 1;
    }
  }

  void _close() {
    unawaited(ref.read(narratorProvider).stop());
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lesson = _lesson;
    final geometry = _geometry;
    if (lesson == null || geometry == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.playerLessonMissing)),
      );
    }
    final app = ref.watch(appProvider);
    final soundOn = app.settings.soundOn;
    final mirrored = app.activeProfile?.leftHanded ?? false;
    final count = lesson.steps.length;
    final isLast = _step == count - 1;
    final instruction = lesson.steps[_step].instruction.resolve(context.lang);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            key: const Key('player-close'),
            tooltip: l10n.close,
            onPressed: _close,
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(lesson.title.resolve(context.lang)),
          actions: [
            IconButton(
              key: const Key('player-trace'),
              tooltip: l10n.playerTrace,
              onPressed: _openTrace,
              icon: const Icon(Icons.center_focus_strong_rounded),
            ),
            // Only where there is narration to hear (recordings are added
            // per lesson and language).
            if (lesson.steps.any((s) => s.audio[context.lang] != null))
              IconButton(
                key: const Key('player-sound'),
                tooltip: soundOn ? l10n.playerSoundOn : l10n.playerSoundOff,
                onPressed: _toggleSound,
                icon: Icon(
                  soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                ),
              ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                _StepBar(count: count, current: _step),
                const SizedBox(height: 4),
                Text(
                  l10n.playerStep(_step + 1, count),
                  key: const Key('player-step'),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: const [
                            BoxShadow(color: Color(0x1A000000), blurRadius: 12),
                          ],
                        ),
                        child: AnimatedBuilder(
                          animation: _anim,
                          builder: (context, _) => CustomPaint(
                            key: const Key('player-canvas'),
                            painter: LessonPainter(
                              geometry: geometry,
                              frame: LessonFrame(
                                step: _step,
                                progress: _anim.value,
                              ),
                              style: LessonPaintStyle(
                                activeColor: HayaloColors.deepSea,
                                mirrored: mirrored,
                                // The drawing fills the card, not a corner
                                // of the paper.
                                fitToLines: true,
                              ),
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 64),
                  child: Center(
                    child: Text(
                      instruction,
                      key: const Key('player-instruction'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton.filledTonal(
                      key: const Key('player-previous'),
                      tooltip: l10n.playerPrevious,
                      iconSize: 32,
                      onPressed: _step == 0 ? null : () => _goTo(_step - 1),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      key: const Key('player-replay'),
                      tooltip: l10n.playerReplay,
                      iconSize: 32,
                      onPressed: _play,
                      icon: const Icon(Icons.replay_rounded),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: isLast
                          ? FilledButton.icon(
                              key: const Key('player-done'),
                              onPressed: _finish,
                              style: FilledButton.styleFrom(
                                backgroundColor: HayaloColors.leaf,
                              ),
                              icon: const Icon(Icons.check_rounded, size: 28),
                              label: Text(l10n.playerDone),
                            )
                          : FilledButton.icon(
                              key: const Key('player-next'),
                              onPressed: () => _goTo(_step + 1),
                              iconAlignment: IconAlignment.end,
                              icon: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 28,
                              ),
                              label: Text(l10n.next),
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Semantics(
                  label: l10n.playerSpeed,
                  child: SegmentedButton<double>(
                    showSelectedIcon: false,
                    segments: [
                      for (final s in _speeds)
                        ButtonSegment(
                          value: s,
                          label: Text(
                            '${s == s.roundToDouble() ? s.toInt() : s}×',
                            key: Key('player-speed-$s'),
                          ),
                        ),
                    ],
                    selected: {_speed},
                    onSelectionChanged: (s) => _setSpeed(s.first),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < count; i++)
        Expanded(
          child: Container(
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: i <= current ? HayaloColors.pencil : HayaloColors.sand,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
    ],
  );
}

/// Shown after "I'm done": praise, then photograph the drawing so it can
/// come alive.
class LessonDoneScreen extends ConsumerWidget {
  const LessonDoneScreen({required this.lessonId, super.key});

  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final name = ref.watch(appProvider).activeProfile?.name ?? '';
    final geometry = ref.watch(contentProvider).geometry(lessonId);
    return Scaffold(
      body: CenteredScroll(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const HayaloMascot(size: 150),
              if (geometry != null) ...[
                const SizedBox(width: 16),
                SizedBox(
                  width: 150,
                  height: 150,
                  child: LessonThumbnail(geometry: geometry),
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          ScreenTitle(l10n.doneTitle(name)),
          const SizedBox(height: 8),
          Text(
            l10n.doneBody,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            key: const Key('done-photo'),
            onPressed: () async {
              final artwork = await addPhotoFlow(
                context,
                ref,
                lessonId: lessonId,
              );
              if (artwork != null && context.mounted) {
                context.go('/alive/${artwork.id}');
              }
            },
            icon: const Icon(Icons.photo_camera_rounded),
            label: Text(l10n.doneTakePhoto),
          ),
          const SizedBox(height: 12),
          TextButton(
            key: const Key('done-map'),
            onPressed: () => context.go('/'),
            child: Text(l10n.doneBackToMap),
          ),
        ],
      ),
    );
  }
}
