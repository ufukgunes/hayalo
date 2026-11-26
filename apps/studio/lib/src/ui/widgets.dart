import 'dart:math' as math;

import 'package:lesson_core/lesson_core.dart';
import 'package:material_ui/material_ui.dart';

/// Lesson canvas (0–1000) ↔ widget pixels, for a square canvas centered in
/// [size].
class CanvasTransform {
  CanvasTransform(Size size)
    : scale = math.min(size.width, size.height) / kCanvasSize,
      origin = Offset(
        (size.width - math.min(size.width, size.height)) / 2,
        (size.height - math.min(size.width, size.height)) / 2,
      );

  final double scale;
  final Offset origin;

  LessonPoint toCanvas(Offset local) => LessonPoint(
    ((local.dx - origin.dx) / scale).clamp(0.0, kCanvasSize),
    ((local.dy - origin.dy) / scale).clamp(0.0, kCanvasSize),
  );

  /// Applies the transform so painting can use lesson canvas units.
  void apply(Canvas canvas) {
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
  }
}

/// White drawing sheet with a light 100-unit grid and centre lines.
class GridPainter extends CustomPainter {
  const GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    CanvasTransform(size).apply(canvas);
    const sheet = Rect.fromLTWH(0, 0, kCanvasSize, kCanvasSize);
    canvas.drawRect(sheet, Paint()..color = const Color(0xFFFFFFFF));
    final minor = Paint()
      ..color = const Color(0xFFEDEFF2)
      ..strokeWidth = 1.5;
    final major = Paint()
      ..color = const Color(0xFFD5DAE1)
      ..strokeWidth = 2.5;
    for (var i = 100; i < 1000; i += 100) {
      final p = i == 500 ? major : minor;
      canvas.drawLine(Offset(i.toDouble(), 0), Offset(i.toDouble(), 1000), p);
      canvas.drawLine(Offset(0, i.toDouble()), Offset(1000, i.toDouble()), p);
    }
    canvas.drawRect(
      sheet,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFB8C0CC)
        ..strokeWidth = 3,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(GridPainter oldDelegate) => false;
}

/// Auto-generated silhouette (fill) and bbox (outline) of a lesson.
class TemplatePainter extends CustomPainter {
  const TemplatePainter(this.template);

  final LessonTemplate template;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    CanvasTransform(size).apply(canvas);
    final fill = Paint()..color = const Color(0x3334C759);
    for (final poly in template.silhouette) {
      canvas.drawPath(polygonPath(poly), fill);
    }
    final b = template.bbox;
    canvas.drawRect(
      Rect.fromLTRB(b.left, b.top, b.right, b.bottom),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFF34C759)
        ..strokeWidth = 3,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(TemplatePainter oldDelegate) =>
      oldDelegate.template != template;
}

Path polygonPath(List<LessonPoint> poly, {bool close = true}) {
  final path = Path();
  if (poly.isEmpty) return path;
  path.moveTo(poly.first.x, poly.first.y);
  for (final p in poly.skip(1)) {
    path.lineTo(p.x, p.y);
  }
  if (close) path.close();
  return path;
}

/// Text field whose text follows [value] when it changes from outside
/// (undo, load) without disturbing the cursor while typing.
class BoundTextField extends StatefulWidget {
  const BoundTextField({
    required this.value,
    required this.onChanged,
    this.label,
    this.hint,
    this.maxLines = 1,
    this.numeric = false,
    this.errorText,
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String? label;
  final String? hint;
  final int maxLines;
  final bool numeric;
  final String? errorText;

  @override
  State<BoundTextField> createState() => _BoundTextFieldState();
}

class _BoundTextFieldState extends State<BoundTextField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.value,
  );

  @override
  void didUpdateWidget(BoundTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _text.text) {
      _text.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _text,
    onChanged: widget.onChanged,
    maxLines: widget.maxLines,
    minLines: 1,
    keyboardType: widget.numeric ? TextInputType.number : null,
    style: Theme.of(context).textTheme.bodyMedium,
    decoration: InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      errorText: widget.errorText,
      isDense: true,
      border: const OutlineInputBorder(),
    ),
  );
}

/// Small caps section heading used in the side panels.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {this.trailing, super.key});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 14, 8, 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 1.1,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}
