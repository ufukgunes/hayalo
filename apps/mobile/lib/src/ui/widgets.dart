import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Avatar ids stored in the profile, with their picture and backdrop.
/// The pictures are emoji placeholders until real avatar art exists.
const Map<String, (String, Color)> kAvatars = {
  'fox': ('🦊', Color(0xFFFFD6A5)),
  'cat': ('🐱', Color(0xFFFDFFB6)),
  'frog': ('🐸', Color(0xFFCAFFBF)),
  'owl': ('🦉', Color(0xFFE2D4F0)),
  'octopus': ('🐙', Color(0xFFFFC6D9)),
  'penguin': ('🐧', Color(0xFFBDE0FE)),
  'bear': ('🐻', Color(0xFFEAD7C3)),
  'rabbit': ('🐰', Color(0xFFFFE5EC)),
};

/// Age bands offered in the profile form (SPEC §1: 6–10, with some slack).
const List<String> kAgeBands = ['5-6', '7-8', '9-10'];

class AvatarBadge extends StatelessWidget {
  const AvatarBadge({
    required this.avatarId,
    this.size = 72,
    this.selected = false,
    super.key,
  });

  final String avatarId;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final (emoji, color) = kAvatars[avatarId] ?? kAvatars.values.first;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? HayaloColors.deepSea : Colors.white,
          width: size * 0.06,
        ),
      ),
      child: Text(
        emoji,
        style: TextStyle(fontSize: size * 0.5, height: 1.1),
        textScaler: TextScaler.noScaling,
      ),
    );
  }
}

/// The finished drawing of a lesson (guides hidden), fitted into its box.
class LessonThumbnail extends StatelessWidget {
  const LessonThumbnail({
    required this.geometry,
    this.color = HayaloColors.ink,
    this.mirrored = false,
    super.key,
  });

  final LessonGeometry geometry;
  final Color color;
  final bool mirrored;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: LessonPainter(
      geometry: geometry,
      frame: const LessonFrame.finished(),
      style: LessonPaintStyle(
        activeColor: color,
        widthScale: 1.6,
        mirrored: mirrored,
      ),
    ),
    child: const SizedBox.expand(),
  );
}

/// Hayalo, the smiling pencil. Placeholder art (SPEC §13) drawn in code.
class HayaloMascot extends StatelessWidget {
  const HayaloMascot({this.size = 140, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size * 0.6,
    height: size,
    child: const CustomPaint(painter: MascotPainter()),
  );
}

/// Hayalo the pencil, in a box 0.6 times as wide as it is tall.
class MascotPainter extends CustomPainter {
  const MascotPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fill = Paint()..isAntiAlias = true;
    final line = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.045
      ..color = HayaloColors.ink;

    // Eraser, metal band, body.
    final eraser = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.1, 0, w * 0.8, h * 0.14),
      topLeft: Radius.circular(w * 0.25),
      topRight: Radius.circular(w * 0.25),
    );
    canvas.drawRRect(eraser, fill..color = HayaloColors.eraser);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.1, h * 0.13, w * 0.8, h * 0.06),
      fill..color = const Color(0xFFB8C4CE),
    );
    final body = Rect.fromLTWH(w * 0.1, h * 0.19, w * 0.8, h * 0.53);
    canvas.drawRect(body, fill..color = HayaloColors.pencil);

    // Wooden cone and graphite tip.
    final cone = Path()
      ..moveTo(w * 0.1, h * 0.72)
      ..lineTo(w * 0.9, h * 0.72)
      ..lineTo(w * 0.5, h)
      ..close();
    canvas.drawPath(cone, fill..color = const Color(0xFFF2D0A4));
    final tip = Path()
      ..moveTo(w * 0.38, h * 0.915)
      ..lineTo(w * 0.62, h * 0.915)
      ..lineTo(w * 0.5, h)
      ..close();
    canvas.drawPath(tip, fill..color = HayaloColors.ink);

    // Face.
    final eyeY = h * 0.38;
    canvas.drawCircle(
      Offset(w * 0.34, eyeY),
      w * 0.07,
      fill..color = HayaloColors.ink,
    );
    canvas.drawCircle(Offset(w * 0.66, eyeY), w * 0.07, fill);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.47),
        width: w * 0.42,
        height: h * 0.16,
      ),
      0.35,
      2.44,
      false,
      line,
    );
    canvas.drawCircle(
      Offset(w * 0.22, h * 0.48),
      w * 0.06,
      fill..color = HayaloColors.eraser.withValues(alpha: 0.7),
    );
    canvas.drawCircle(Offset(w * 0.78, h * 0.48), w * 0.06, fill);
  }

  @override
  bool shouldRepaint(MascotPainter oldDelegate) => false;
}

/// Page body used by the full-screen flows: scrolls on small phones, keeps a
/// readable width on tablets.
class CenteredScroll extends StatelessWidget {
  const CenteredScroll({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ),
  );
}

class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: Theme.of(
      context,
    ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
  );
}
