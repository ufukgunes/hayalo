import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import '../data/screen_awake.dart';
import '../state/app_state.dart';
import 'camera_view.dart';
import 'theme.dart';
import 'widgets.dart';

/// What the trace screen pops with when the child finished the lesson there.
/// Otherwise it pops with the step it was on.
const int kTraceFinished = -1;

/// Overlay colours: they must stand out against white paper and the child's
/// own grey pencil lines.
const LessonPaintStyle _overlayStyle = LessonPaintStyle(
  pastColor: Color(0xFF8D99AE),
  activeColor: Color(0xFFFF006E),
  guideColor: Color(0xFF3A86FF),
  widthScale: 1.5,
);

/// AR trace mode (SPEC §6.4): the camera looks down at the paper and the
/// lesson's lines lie over it, half transparent, so the child can draw along
/// them. The lines can be dragged and pinched to fit the sheet; the lock
/// stops a drawing hand from moving them or pressing buttons.
class TraceScreen extends ConsumerStatefulWidget {
  const TraceScreen({required this.lessonId, this.initialStep = 0, super.key});

  final String lessonId;
  final int initialStep;

  @override
  ConsumerState<TraceScreen> createState() => _TraceScreenState();
}

class _TraceScreenState extends ConsumerState<TraceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(vsync: this);
  final ScreenAwake _awake = ScreenAwake();
  late final Lesson? _lesson = ref
      .read(contentProvider)
      .lesson(widget.lessonId);
  late final LessonGeometry? _geometry = ref
      .read(contentProvider)
      .geometry(widget.lessonId);

  late int _step = widget.initialStep.clamp(
    0,
    math.max(0, (_lesson?.steps.length ?? 1) - 1),
  );
  double _opacity = 0.75;
  bool _locked = false;
  bool _hint = true;
  bool _started = false;

  // Where the lines sit over the camera picture.
  Offset _offset = Offset.zero;
  double _scale = 1;
  Offset _gestureFocal = Offset.zero;
  Offset _gestureOffset = Offset.zero;
  double _gestureScale = 1;

  @override
  void initState() {
    super.initState();
    _awake.hold();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || _lesson == null) return;
    _started = true;
    _play();
  }

  @override
  void dispose() {
    _awake.release();
    _anim.dispose();
    super.dispose();
  }

  /// Draws the current step's lines once, then keeps them on screen.
  void _play() {
    final step = _lesson!.steps[_step];
    _anim.duration = Duration(milliseconds: math.max(1, step.durationMs));
    unawaited(_anim.forward(from: 0));
    final narrator = ref.read(narratorProvider);
    final clip = step.audio[context.lang];
    if (!ref.read(appProvider).settings.soundOn || clip == null) {
      unawaited(narrator.stop());
      return;
    }
    unawaited(
      narrator.play(ref.read(contentProvider).assetKey(_lesson.id, clip)),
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

  void _leave([int? result]) {
    unawaited(ref.read(narratorProvider).stop());
    Navigator.of(context).pop(result ?? _step);
  }

  void _onScaleStart(ScaleStartDetails d) {
    _gestureFocal = d.focalPoint;
    _gestureOffset = _offset;
    _gestureScale = _scale;
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    setState(() {
      _scale = (_gestureScale * d.scale).clamp(0.4, 3.0);
      _offset = _gestureOffset + (d.focalPoint - _gestureFocal);
    });
  }

  LessonPaintStyle _style(bool mirrored) {
    Color fade(Color c) => c.withValues(alpha: c.a * _opacity);
    // Opacity is baked into the colours: an Opacity widget would repaint
    // the overlay through an offscreen layer on every animation frame.
    return LessonPaintStyle(
      pastColor: fade(_overlayStyle.pastColor),
      activeColor: fade(_overlayStyle.activeColor),
      guideColor: fade(_overlayStyle.guideColor),
      widthScale: _overlayStyle.widthScale,
      mirrored: mirrored,
    );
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
    final mirrored = ref.watch(
      appProvider.select((s) => s.activeProfile?.leftHanded ?? false),
    );
    final count = lesson.steps.length;
    final isLast = _step == count - 1;
    final style = _style(mirrored);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_locked) _leave();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            ref.watch(cameraViewProvider)(context),
            GestureDetector(
              key: const Key('trace-area'),
              behavior: HitTestBehavior.opaque,
              onScaleStart: _locked ? null : _onScaleStart,
              onScaleUpdate: _locked ? null : _onScaleUpdate,
              child: RepaintBoundary(
                child: Center(
                  child: Transform.translate(
                    offset: _offset,
                    child: Transform.scale(
                      scale: _scale,
                      child: FractionallySizedBox(
                        widthFactor: 0.92,
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: AnimatedBuilder(
                            animation: _anim,
                            builder: (context, _) => CustomPaint(
                              key: const Key('trace-canvas'),
                              painter: LessonPainter(
                                geometry: geometry,
                                frame: LessonFrame(
                                  step: _step,
                                  progress: _anim.value,
                                ),
                                style: style,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_locked)
              _UnlockButton(onUnlock: () => setState(() => _locked = false))
            else ...[
              _TopBar(
                step: l10n.playerStep(_step + 1, count),
                onClose: _leave,
                onLock: () => setState(() {
                  _locked = true;
                  _hint = false;
                }),
              ),
              if (_hint) _Hint(onClose: () => setState(() => _hint = false)),
              _BottomPanel(
                instruction: lesson.steps[_step].instruction.resolve(
                  context.lang,
                ),
                isFirst: _step == 0,
                isLast: isLast,
                opacity: _opacity,
                onOpacity: (v) => setState(() => _opacity = v),
                onPrevious: () => _goTo(_step - 1),
                onReplay: _play,
                onNext: () => _goTo(_step + 1),
                onDone: () => _leave(kTraceFinished),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.step,
    required this.onClose,
    required this.onLock,
  });

  final String step;
  final VoidCallback onClose;
  final VoidCallback onLock;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            IconButton.filledTonal(
              key: const Key('trace-close'),
              tooltip: context.l10n.close,
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                step,
                key: const Key('trace-step'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Spacer(),
            IconButton.filledTonal(
              key: const Key('trace-lock'),
              tooltip: context.l10n.traceLock,
              onPressed: onLock,
              icon: const Icon(Icons.lock_open_rounded),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Hint extends StatelessWidget {
  const _Hint({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 76, 16, 0),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            child: Row(
              children: [
                const HayaloMascot(size: 56),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.traceHint,
                    key: const Key('trace-hint'),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                IconButton(
                  key: const Key('trace-hint-close'),
                  tooltip: context.l10n.close,
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.instruction,
    required this.isFirst,
    required this.isLast,
    required this.opacity,
    required this.onOpacity,
    required this.onPrevious,
    required this.onReplay,
    required this.onNext,
    required this.onDone,
  });

  final String instruction;
  final bool isFirst;
  final bool isLast;
  final double opacity;
  final ValueChanged<double> onOpacity;
  final VoidCallback onPrevious;
  final VoidCallback onReplay;
  final VoidCallback onNext;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xE6FFF8EC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  instruction,
                  key: const Key('trace-instruction'),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton.filledTonal(
                      key: const Key('trace-previous'),
                      tooltip: l10n.playerPrevious,
                      iconSize: 30,
                      onPressed: isFirst ? null : onPrevious,
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      key: const Key('trace-replay'),
                      tooltip: l10n.playerReplay,
                      iconSize: 30,
                      onPressed: onReplay,
                      icon: const Icon(Icons.replay_rounded),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: isLast
                          ? FilledButton.icon(
                              key: const Key('trace-done'),
                              onPressed: onDone,
                              style: FilledButton.styleFrom(
                                backgroundColor: HayaloColors.leaf,
                              ),
                              icon: const Icon(Icons.check_rounded, size: 28),
                              label: Text(l10n.playerDone),
                            )
                          : FilledButton.icon(
                              key: const Key('trace-next'),
                              onPressed: onNext,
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
                Row(
                  children: [
                    Tooltip(
                      message: l10n.traceOpacity,
                      child: const Icon(Icons.opacity_rounded),
                    ),
                    Expanded(
                      child: Slider(
                        key: const Key('trace-opacity-slider'),
                        min: 0.2,
                        value: opacity,
                        label: l10n.traceOpacity,
                        onChanged: onOpacity,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// While locked only this answers, and only to a long press: a resting or
/// drawing hand on the screen does nothing.
class _UnlockButton extends StatelessWidget {
  const _UnlockButton({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomRight,
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: GestureDetector(
          key: const Key('trace-unlock'),
          onLongPress: onUnlock,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_rounded, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  context.l10n.traceUnlock,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
