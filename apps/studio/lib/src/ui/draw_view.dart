import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import '../controller/studio_controller.dart';
import 'widgets.dart';

/// Drawing tab: freehand strokes go into the selected step. Earlier steps are
/// shown grey, later ones are hidden, exactly like the lesson player.
class DrawView extends StatefulWidget {
  const DrawView({required this.controller, super.key});

  final StudioController controller;

  @override
  State<DrawView> createState() => _DrawViewState();
}

class _DrawViewState extends State<DrawView> {
  /// Stroke being drawn; a notifier so only the overlay repaints per sample.
  final ValueNotifier<List<LessonPoint>> _current = ValueNotifier(const []);
  double _pressureSum = 0;
  int _pressureCount = 0;
  bool _showTemplate = false;

  StudioController get c => widget.controller;

  @override
  void dispose() {
    _current.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent e, Size size) {
    if (c.step.mode != StepMode.draw) return;
    _pressureSum = 0;
    _pressureCount = 0;
    _current.value = [CanvasTransform(size).toCanvas(e.localPosition)];
    _sample(e);
  }

  void _move(PointerMoveEvent e, Size size) {
    if (_current.value.isEmpty) return;
    _current.value = [
      ..._current.value,
      CanvasTransform(size).toCanvas(e.localPosition),
    ];
    _sample(e);
  }

  void _sample(PointerEvent e) {
    // Mice report a constant pressure; only real pens vary it.
    if (e.pressureMax > e.pressureMin && e.pressure > 0) {
      _pressureSum +=
          (e.pressure - e.pressureMin) / (e.pressureMax - e.pressureMin);
      _pressureCount++;
    }
  }

  void _up() {
    final points = _current.value;
    _current.value = const [];
    if (points.isEmpty) return;
    c.addStroke(
      points,
      pressure: _pressureCount == 0 ? null : _pressureSum / _pressureCount,
    );
  }

  @override
  Widget build(BuildContext context) {
    final drawable = c.step.mode == StepMode.draw;
    return Column(
      children: [
        _Toolbar(
          controller: c,
          showTemplate: _showTemplate,
          onTemplate: (v) => setState(() => _showTemplate = v),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = constraints.biggest;
                  return Listener(
                    key: const Key('draw-canvas'),
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (e) => _down(e, size),
                    onPointerMove: (e) => _move(e, size),
                    onPointerUp: (_) => _up(),
                    onPointerCancel: (_) => _current.value = const [],
                    child: MouseRegion(
                      cursor: drawable
                          ? SystemMouseCursors.precise
                          : SystemMouseCursors.forbidden,
                      child: CustomPaint(
                        painter: const GridPainter(),
                        foregroundPainter: _showTemplate
                            ? TemplatePainter(c.lesson.template)
                            : null,
                        child: CustomPaint(
                          painter: LessonPainter(
                            geometry: c.geometry,
                            frame: LessonFrame(step: c.selectedStep),
                          ),
                          foregroundPainter: _InkPainter(
                            _current,
                            width: c.penWidth,
                            guide: c.penKind == StrokeKind.guide,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        if (!drawable)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'This is a "${c.step.mode.name}" step: it has no strokes. '
              'Select a draw step to add lines.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        if (drawable) _StrokeChips(controller: c),
      ],
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.controller,
    required this.showTemplate,
    required this.onTemplate,
  });

  final StudioController controller;
  final bool showTemplate;
  final ValueChanged<bool> onTemplate;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SegmentedButton<StrokeKind>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: StrokeKind.line,
                label: Text('Line'),
                icon: Icon(Icons.edit, size: 16),
              ),
              ButtonSegment(
                value: StrokeKind.guide,
                label: Text('Guide'),
                icon: Icon(Icons.architecture, size: 16),
              ),
            ],
            selected: {c.penKind},
            onSelectionChanged: (s) => c.setPen(kind: s.first),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Width ${c.penWidth.round()}'),
              SizedBox(
                width: 150,
                child: Slider(
                  min: 2,
                  max: 30,
                  divisions: 28,
                  value: c.penWidth,
                  onChanged: (v) => c.setPen(width: v.roundToDouble()),
                ),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Pen pressure'),
            selected: c.usePressure,
            onSelected: (v) => c.setPen(pressure: v),
          ),
          FilterChip(
            label: const Text('Silhouette + bbox'),
            selected: showTemplate,
            onSelected: onTemplate,
          ),
        ],
      ),
    );
  }
}

/// Stroke in progress, drawn in lesson canvas units.
class _InkPainter extends CustomPainter {
  _InkPainter(this.points, {required this.width, required this.guide})
    : super(repaint: points);

  final ValueNotifier<List<LessonPoint>> points;
  final double width;
  final bool guide;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = points.value;
    if (pts.isEmpty) return;
    canvas.save();
    CanvasTransform(size).apply(canvas);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = guide ? const Color(0x881F6FEB) : const Color(0xFF1F6FEB);
    if (pts.length == 1) {
      canvas.drawCircle(
        Offset(pts.first.x, pts.first.y),
        width / 2,
        paint..style = PaintingStyle.fill,
      );
    } else {
      canvas.drawPath(polygonPath(pts, close: false), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_InkPainter oldDelegate) =>
      oldDelegate.width != width || oldDelegate.guide != guide;
}

/// Strokes of the selected step, with regrouping actions.
class _StrokeChips extends StatelessWidget {
  const _StrokeChips({required this.controller});

  final StudioController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final i = c.selectedStep;
    final strokes = c.step.strokes;
    if (strokes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 10),
        child: Text('Draw on the sheet to add strokes to this step.'),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (var s = 0; s < strokes.length; s++)
            PopupMenuButton<VoidCallback>(
              key: Key('stroke-$s'),
              tooltip: 'Stroke actions',
              onSelected: (action) => action(),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: () => c.toggleStrokeKind(i, s),
                  child: Text(strokes[s].isGuide ? 'Make line' : 'Make guide'),
                ),
                PopupMenuItem(
                  enabled: s > 0,
                  value: () => c.shiftStroke(i, s, -1),
                  child: const Text('Draw earlier'),
                ),
                PopupMenuItem(
                  enabled: s < strokes.length - 1,
                  value: () => c.shiftStroke(i, s, 1),
                  child: const Text('Draw later'),
                ),
                PopupMenuItem(
                  value: () => c.moveStrokeToStep(i, s, -1),
                  child: const Text('Move to previous step'),
                ),
                PopupMenuItem(
                  value: () => c.moveStrokeToStep(i, s, 1),
                  child: const Text('Move to next step'),
                ),
                PopupMenuItem(
                  enabled: s > 0,
                  value: () => c.splitStep(i, s),
                  child: const Text('Split step here'),
                ),
                PopupMenuItem(
                  value: () => c.removeStroke(i, s),
                  child: const Text('Delete'),
                ),
              ],
              child: Chip(
                visualDensity: VisualDensity.compact,
                avatar: Icon(
                  strokes[s].isGuide ? Icons.architecture : Icons.edit,
                  size: 14,
                ),
                label: Text(
                  '${s + 1} · w${strokes[s].width.round()} · '
                  '${strokes[s].points.length} pts',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
