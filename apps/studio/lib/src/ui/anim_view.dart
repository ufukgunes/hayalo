import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import '../controller/studio_controller.dart';
import 'widgets.dart';

const _scenes = ['ocean', 'forest', 'sky', 'room'];

enum _Tool { select, drawRegion, setPivot }

/// Animation tab: `anim.json` editor. Regions are drawn as polygons on the
/// finished drawing; the preview animates a texture rendered from the lesson
/// itself with the same mesh code the app uses on a child's photo.
class AnimView extends StatefulWidget {
  const AnimView({required this.controller, super.key});

  final StudioController controller;

  @override
  State<AnimView> createState() => _AnimViewState();
}

class _AnimViewState extends State<AnimView> {
  _Tool _tool = _Tool.select;
  List<LessonPoint> _draft = const [];

  StudioController get c => widget.controller;

  void _tap(Offset local, Size size) {
    final p = CanvasTransform(size).toCanvas(local);
    final point = LessonPoint(p.x.roundToDouble(), p.y.roundToDouble());
    switch (_tool) {
      case _Tool.drawRegion:
        setState(() => _draft = [..._draft, point]);
      case _Tool.setPivot:
        final i = c.selectedRegion;
        if (i != null) c.updateRegion(i, pivot: point);
        setState(() => _tool = _Tool.select);
      case _Tool.select:
        for (var i = c.doc.regions.length - 1; i >= 0; i--) {
          if (polygonPath(
            c.doc.regions[i].polygon,
          ).contains(Offset(point.x, point.y))) {
            c.selectRegion(i);
            return;
          }
        }
        c.selectRegion(null);
    }
  }

  void _finishRegion() {
    c.addRegion(_draft);
    setState(() {
      _draft = const [];
      _tool = _Tool.select;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_tool != _Tool.drawRegion)
                      FilledButton.tonalIcon(
                        key: const Key('region-draw'),
                        onPressed: () => setState(() {
                          _tool = _Tool.drawRegion;
                          _draft = const [];
                        }),
                        icon: const Icon(Icons.polyline, size: 18),
                        label: const Text('Draw region'),
                      )
                    else ...[
                      FilledButton(
                        key: const Key('region-finish'),
                        onPressed: _draft.length >= 3 ? _finishRegion : null,
                        child: Text('Finish (${_draft.length} points)'),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          _draft = const [];
                          _tool = _Tool.select;
                        }),
                        child: const Text('Cancel'),
                      ),
                    ],
                    Text(switch (_tool) {
                      _Tool.select => 'Click a region to select it.',
                      _Tool.drawRegion =>
                        'Click around the part that should move.',
                      _Tool.setPivot =>
                        'Click where the region is attached to the body.',
                    }, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: LayoutBuilder(
                      builder: (context, constraints) => GestureDetector(
                        key: const Key('anim-canvas'),
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (d) =>
                            _tap(d.localPosition, constraints.biggest),
                        child: CustomPaint(
                          painter: const GridPainter(),
                          foregroundPainter: _RegionsPainter(
                            regions: c.doc.regions,
                            selected: c.selectedRegion,
                            draft: _draft,
                          ),
                          child: CustomPaint(
                            painter: LessonPainter(
                              geometry: c.geometry,
                              frame: const LessonFrame.finished(),
                              style: const LessonPaintStyle(
                                activeColor: Color(0xFF8A94A3),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        SizedBox(
          width: 320,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              const SectionLabel('Live preview'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: AspectRatio(
                  aspectRatio: 1.25,
                  child: AnimPreview(controller: c),
                ),
              ),
              const SectionLabel('Preset'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    DropdownButton<AnimPreset>(
                      key: const Key('preset'),
                      value: c.doc.preset,
                      onChanged: (v) => c.edit(c.doc.copyWith(preset: v)),
                      items: [
                        for (final p in AnimPreset.values)
                          DropdownMenuItem(value: p, child: Text(p.name)),
                      ],
                    ),
                    const SizedBox(width: 16),
                    DropdownButton<String>(
                      value: _scenes.contains(c.doc.scene)
                          ? c.doc.scene
                          : _scenes.last,
                      onChanged: (v) => c.edit(c.doc.copyWith(scene: v)),
                      items: [
                        for (final s in _scenes)
                          DropdownMenuItem(value: s, child: Text(s)),
                      ],
                    ),
                  ],
                ),
              ),
              _SliderRow(
                label: 'Amplitude ${c.doc.amplitude.toStringAsFixed(2)}',
                min: 0,
                max: 0.3,
                value: c.doc.amplitude,
                onChanged: (v) => c.edit(
                  c.doc.copyWith(amplitude: (v * 100).round() / 100),
                  coalesce: 'amplitude',
                ),
              ),
              _SliderRow(
                label: 'Speed ${c.doc.speed.toStringAsFixed(1)}×',
                min: 0.2,
                max: 3,
                value: c.doc.speed,
                onChanged: (v) => c.edit(
                  c.doc.copyWith(speed: (v * 10).round() / 10),
                  coalesce: 'speed',
                ),
              ),
              SectionLabel('Regions (${c.doc.regions.length})'),
              if (c.doc.regions.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'No regions: the preset moves the whole drawing.',
                  ),
                ),
              for (var i = 0; i < c.doc.regions.length; i++)
                _RegionTile(
                  controller: c,
                  index: i,
                  pickingPivot:
                      _tool == _Tool.setPivot && c.selectedRegion == i,
                  onPickPivot: () {
                    c.selectRegion(i);
                    setState(() => _tool = _Tool.setPivot);
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.min,
    required this.max,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double min;
  final double max;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 6, 4, 0),
    child: Row(
      children: [
        SizedBox(width: 112, child: Text(label)),
        Expanded(
          child: Slider(
            min: min,
            max: max,
            value: value.clamp(min, max),
            onChanged: onChanged,
          ),
        ),
      ],
    ),
  );
}

class _RegionTile extends StatelessWidget {
  const _RegionTile({
    required this.controller,
    required this.index,
    required this.pickingPivot,
    required this.onPickPivot,
  });

  final StudioController controller;
  final int index;
  final bool pickingPivot;
  final VoidCallback onPickPivot;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final region = c.doc.regions[index];
    final selected = c.selectedRegion == index;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      elevation: 0,
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
      child: InkWell(
        onTap: () => c.selectRegion(index),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: BoundTextField(
                      label: 'id',
                      value: region.id,
                      onChanged: (v) => c.updateRegion(
                        index,
                        id: v.trim(),
                        coalesce: 'region-id/$index',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<RegionMotion>(
                    value: region.motion,
                    isDense: true,
                    onChanged: (v) => c.updateRegion(index, motion: v),
                    items: [
                      for (final m in RegionMotion.values)
                        DropdownMenuItem(value: m, child: Text(m.name)),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Delete region',
                    onPressed: () => c.removeRegion(index),
                    icon: const Icon(Icons.delete_outline, size: 20),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'pivot ${region.pivot?.toJson() ?? '—'} · '
                      '${region.polygon.length} points',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  TextButton(
                    onPressed: onPickPivot,
                    child: Text(pickingPivot ? 'Click canvas…' : 'Set pivot'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegionsPainter extends CustomPainter {
  _RegionsPainter({
    required this.regions,
    required this.selected,
    required this.draft,
  });

  final List<AnimRegion> regions;
  final int? selected;
  final List<LessonPoint> draft;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    CanvasTransform(size).apply(canvas);
    for (var i = 0; i < regions.length; i++) {
      final color = i == selected
          ? const Color(0xFFE8590C)
          : const Color(0xFF1F6FEB);
      final path = polygonPath(regions[i].polygon);
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.16));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == selected ? 5 : 3
          ..color = color,
      );
      final pivot = regions[i].pivot;
      if (pivot != null) {
        final o = Offset(pivot.x, pivot.y);
        canvas.drawCircle(o, 12, Paint()..color = const Color(0xFFFFFFFF));
        canvas.drawCircle(o, 8, Paint()..color = color);
      }
    }
    if (draft.isNotEmpty) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFFE8590C);
      canvas.drawPath(polygonPath(draft, close: draft.length > 2), paint);
      for (final p in draft) {
        canvas.drawCircle(
          Offset(p.x, p.y),
          7,
          Paint()..color = const Color(0xFFE8590C),
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RegionsPainter oldDelegate) =>
      oldDelegate.regions != regions ||
      oldDelegate.selected != selected ||
      oldDelegate.draft != draft;
}

/// Texture + mesh rendered from the lesson, standing in for a child's photo.
class _Sample {
  _Sample(this.image, this.mesh, this.toTemplate, this.box);

  final ui.Image image;
  final DrawingMesh mesh;
  final Affine2 toTemplate;
  final BBox box;
}

/// Animates the lesson's own drawing with the current `anim.json` settings.
class AnimPreview extends StatefulWidget {
  const AnimPreview({required this.controller, super.key});

  final StudioController controller;

  @override
  State<AnimPreview> createState() => _AnimPreviewState();
}

class _AnimPreviewState extends State<AnimPreview>
    with SingleTickerProviderStateMixin {
  static const double _texturePx = 420;

  late final Ticker _ticker = createTicker((t) {
    _seconds = t.inMicroseconds / 1e6;
    _repaint.value++;
  });
  final ValueNotifier<int> _repaint = ValueNotifier(0);
  double _seconds = 0;

  Object? _builtFor;
  _Sample? _sample;
  Float32List _positions = Float32List(0);

  StudioController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _ticker.start();
    unawaited(_rebuild());
  }

  @override
  void didUpdateWidget(AnimPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The texture depends on the strokes only, not on animation settings.
    if (!identical(_builtFor, c.doc.steps)) unawaited(_rebuild());
  }

  @override
  void dispose() {
    _ticker.dispose();
    _repaint.dispose();
    _sample?.image.dispose();
    super.dispose();
  }

  Future<void> _rebuild() async {
    final steps = c.doc.steps;
    _builtFor = steps;
    final lesson = c.lesson;
    final geometry = c.geometry;
    final box = lesson.template.bbox;
    if (lesson.template.silhouette.isEmpty) {
      setState(() => _sample = null);
      return;
    }
    const pad = 6.0;
    final left = box.left - pad;
    final top = box.top - pad;
    final k = _texturePx / math.max(box.width, box.height);
    final w = ((box.width + 2 * pad) * k).ceil();
    final h = ((box.height + 2 * pad) * k).ceil();

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(k);
    canvas.translate(-left, -top);
    for (final poly in lesson.template.silhouette) {
      canvas.drawPath(
        polygonPath(poly),
        Paint()..color = const Color(0xFFFFFFFF),
      );
    }
    LessonPainter(
      geometry: geometry,
      frame: const LessonFrame.finished(),
      style: const LessonPaintStyle(activeColor: Color(0xFF2B2B2B)),
    ).paint(canvas, const Size(kCanvasSize, kCanvasSize));
    final image = await recorder.endRecording().toImage(w, h);
    final rgba = await image.toByteData();
    if (!mounted || !identical(_builtFor, steps) || rgba == null) {
      image.dispose();
      return;
    }
    final alpha = Uint8List(w * h);
    for (var i = 0; i < alpha.length; i++) {
      alpha[i] = rgba.getUint8(i * 4 + 3);
    }
    final mesh = DrawingMesh.fromAlpha(alpha: alpha, width: w, height: h);
    setState(() {
      _sample?.image.dispose();
      _sample = _Sample(
        image,
        mesh,
        Affine2(1 / k, 0, left, 0, 1 / k, top),
        box,
      );
      _positions = Float32List(mesh.rest.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sample = _sample;
    final doc = c.doc;
    final swims = doc.preset == AnimPreset.swim;
    Widget content;
    if (sample == null || sample.mesh.isEmpty) {
      content = const Center(
        child: Text(
          'Draw a closed shape to preview.',
          style: TextStyle(color: Color(0xFFFFFFFF)),
        ),
      );
    } else {
      final regions = [
        for (final r in doc.regions)
          ?RegionBinding.bind(r, sample.mesh, sample.toTemplate),
      ];
      final swim = SwimDeformer(
        sample.mesh,
        params: AnimParams(amplitude: doc.amplitude, speed: doc.speed),
        regions: regions,
        axis: BodyAxis.fromTemplate(sample.mesh, sample.toTemplate, sample.box),
      );
      content = CustomPaint(
        painter: _PreviewPainter(
          sample: sample,
          positions: _positions,
          repaint: _repaint,
          deform: () {
            if (swims) {
              swim.apply(_seconds, _positions);
            } else {
              _positions.setAll(0, sample.mesh.rest);
            }
          },
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF8FD3F4), Color(0xFF2E86C1)],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            content,
            if (!swims)
              const Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.all(6),
                  child: Text(
                    'Live motion: swim only for now (others in Phase 3).',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PreviewPainter extends CustomPainter {
  _PreviewPainter({
    required this.sample,
    required this.positions,
    required this.deform,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final _Sample sample;
  final Float32List positions;
  final VoidCallback deform;

  @override
  void paint(Canvas canvas, Size size) {
    deform();
    DrawingPainter(
      image: sample.image,
      mesh: sample.mesh,
      positions: positions,
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(_PreviewPainter oldDelegate) => true;
}
