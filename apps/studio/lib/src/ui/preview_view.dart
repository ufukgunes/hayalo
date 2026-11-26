import 'package:flutter/scheduler.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import '../controller/studio_controller.dart';
import 'widgets.dart';

/// Preview tab: plays the lesson with the same renderer and timing the mobile
/// lesson player uses.
class PreviewView extends StatefulWidget {
  const PreviewView({required this.controller, super.key});

  final StudioController controller;

  @override
  State<PreviewView> createState() => _PreviewViewState();
}

class _PreviewViewState extends State<PreviewView>
    with SingleTickerProviderStateMixin {
  /// Pause on a completed step before the next one starts.
  static const int _restMs = 700;

  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  int _step = 0;
  double _elapsedMs = 0;
  bool _finished = false;
  double _speed = 1;
  String _locale = kLaunchLocales.first;
  bool _mirrored = false;

  StudioController get c => widget.controller;

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1000;
    _last = now;
    final steps = c.lesson.steps;
    if (steps.isEmpty) return;
    setState(() {
      _elapsedMs += dt * _speed;
      final duration = steps[_step.clamp(0, steps.length - 1)].durationMs;
      if (_elapsedMs >= duration + _restMs) {
        if (_step >= steps.length - 1) {
          _finished = true;
          _ticker.stop();
        } else {
          _step++;
          _elapsedMs = 0;
        }
      }
    });
  }

  void _play() {
    if (_finished) _restart();
    _last = Duration.zero;
    if (!_ticker.isActive) _ticker.start();
    setState(() {});
  }

  void _pause() {
    _ticker.stop();
    setState(() {});
  }

  void _restart() {
    _step = 0;
    _elapsedMs = 0;
    _finished = false;
  }

  void _go(int delta) {
    final count = c.lesson.steps.length;
    setState(() {
      _finished = false;
      _step = (_step + delta).clamp(0, count - 1);
      _elapsedMs = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lesson = c.lesson;
    final count = lesson.steps.length;
    final step = _step.clamp(0, count - 1);
    final current = lesson.steps[step];
    final frame = _finished
        ? const LessonFrame.finished()
        : LessonFrame(
            step: step,
            // The speed is already applied to the elapsed time.
            progress: stepProgress(
              elapsedMs: _elapsedMs.round(),
              durationMs: current.durationMs,
            ),
          );
    final text = current.instruction.resolve(_locale);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton.filled(
                key: const Key('preview-play'),
                tooltip: _ticker.isActive ? 'Pause' : 'Play',
                onPressed: _ticker.isActive ? _pause : _play,
                icon: Icon(_ticker.isActive ? Icons.pause : Icons.play_arrow),
              ),
              IconButton(
                tooltip: 'Restart',
                onPressed: () => setState(_restart),
                icon: const Icon(Icons.replay),
              ),
              IconButton(
                tooltip: 'Previous step',
                onPressed: () => _go(-1),
                icon: const Icon(Icons.skip_previous),
              ),
              Text(_finished ? 'Done' : 'Step ${step + 1} / $count'),
              IconButton(
                tooltip: 'Next step',
                onPressed: () => _go(1),
                icon: const Icon(Icons.skip_next),
              ),
              SegmentedButton<double>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 0.5, label: Text('0.5×')),
                  ButtonSegment(value: 1, label: Text('1×')),
                  ButtonSegment(value: 1.5, label: Text('1.5×')),
                ],
                selected: {_speed},
                onSelectionChanged: (s) => setState(() => _speed = s.first),
              ),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  for (final l in kLaunchLocales)
                    ButtonSegment(value: l, label: Text(l)),
                ],
                selected: {_locale},
                onSelectionChanged: (s) => setState(() => _locale = s.first),
              ),
              FilterChip(
                label: const Text('Left-handed (mirror)'),
                selected: _mirrored,
                onSelected: (v) => setState(() => _mirrored = v),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: const GridPainter(),
                child: CustomPaint(
                  painter: LessonPainter(
                    geometry: c.geometry,
                    frame: frame,
                    style: LessonPaintStyle(mirrored: _mirrored),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Text(
            _finished
                ? 'Finished drawing (guides hidden).'
                : text.isEmpty
                ? '(no instruction for "$_locale")'
                : text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
  }
}
