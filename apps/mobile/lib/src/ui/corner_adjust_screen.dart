import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'widgets.dart';

/// Shown when no sheet of paper was found in the photo (SPEC §5 step 2):
/// four dots are dragged onto the paper's corners. Pops with the corners
/// (TL, TR, BR, BL as eight numbers in photo pixels), or `null` to keep the
/// photo as it is.
class CornerAdjustScreen extends StatefulWidget {
  const CornerAdjustScreen({
    required this.photo,
    required this.photoWidth,
    required this.photoHeight,
    super.key,
  });

  final Uint8List photo;
  final int photoWidth;
  final int photoHeight;

  @override
  State<CornerAdjustScreen> createState() => _CornerAdjustScreenState();
}

class _CornerAdjustScreenState extends State<CornerAdjustScreen> {
  static const double _handle = 56;

  /// TL, TR, BR, BL as fractions of the photo; starts as an inset rectangle.
  final List<Offset> _corners = [
    const Offset(0.12, 0.12),
    const Offset(0.88, 0.12),
    const Offset(0.88, 0.88),
    const Offset(0.12, 0.88),
  ];

  List<double> get _result => [
    for (final c in _corners) ...[
      c.dx * widget.photoWidth,
      c.dy * widget.photoHeight,
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: KalemoColors.ink,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const KalemoMascot(size: 64),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.cornersHint,
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(_handle / 2),
                child: LayoutBuilder(
                  builder: (context, box) {
                    // The photo, fitted into the available space.
                    final scale = math.min(
                      box.maxWidth / widget.photoWidth,
                      box.maxHeight / widget.photoHeight,
                    );
                    final size = Size(
                      widget.photoWidth * scale,
                      widget.photoHeight * scale,
                    );
                    return Center(
                      child: SizedBox.fromSize(
                        size: size,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: Image.memory(
                                widget.photo,
                                fit: BoxFit.fill,
                                gaplessPlayback: true,
                              ),
                            ),
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _QuadPainter(List.of(_corners)),
                              ),
                            ),
                            for (var i = 0; i < 4; i++)
                              Positioned(
                                left: _corners[i].dx * size.width - _handle / 2,
                                top: _corners[i].dy * size.height - _handle / 2,
                                child: GestureDetector(
                                  key: Key('corner-$i'),
                                  onPanUpdate: (d) => setState(() {
                                    final c = _corners[i];
                                    _corners[i] = Offset(
                                      (c.dx + d.delta.dx / size.width).clamp(
                                        0.0,
                                        1.0,
                                      ),
                                      (c.dy + d.delta.dy / size.height).clamp(
                                        0.0,
                                        1.0,
                                      ),
                                    );
                                  }),
                                  child: Container(
                                    width: _handle,
                                    height: _handle,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: KalemoColors.pencil.withValues(
                                        alpha: 0.55,
                                      ),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  TextButton(
                    key: const Key('corners-skip'),
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    child: Text(l10n.cornersSkip),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      key: const Key('corners-ok'),
                      onPressed: () => Navigator.of(context).pop(_result),
                      child: Text(l10n.ok),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuadPainter extends CustomPainter {
  _QuadPainter(this.corners);

  final List<Offset> corners;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addPolygon([
        for (final c in corners) Offset(c.dx * size.width, c.dy * size.height),
      ], true);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = KalemoColors.pencil,
    );
  }

  @override
  bool shouldRepaint(_QuadPainter oldDelegate) => true;
}
