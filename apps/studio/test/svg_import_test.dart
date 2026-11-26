import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_core.dart';
import 'package:studio/src/io/svg_import.dart';

const _layered = '''
<svg xmlns="http://www.w3.org/2000/svg"
     xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape"
     viewBox="0 0 200 100">
  <g inkscape:groupmode="layer" inkscape:label="guide lines">
    <line x1="0" y1="50" x2="200" y2="50" stroke-width="1"/>
  </g>
  <g inkscape:groupmode="layer" inkscape:label="Draw the body"
     transform="translate(100 50)">
    <circle cx="0" cy="0" r="40" style="fill:none;stroke-width:2"/>
  </g>
  <g inkscape:groupmode="layer" inkscape:label="Layer 3">
    <path d="M 150,50 L 190,20 V 80 Z"/>
    <rect x="10" y="40" width="20" height="20"/>
  </g>
  <g inkscape:label="hidden" style="display:none">
    <line x1="0" y1="0" x2="200" y2="100"/>
  </g>
</svg>
''';

void main() {
  test('layers become steps, fitted into the canvas', () {
    final r = importSvg(_layered);
    expect(r.warnings, isEmpty);
    expect(r.steps.map((s) => s.id), ['s1', 's2', 's3']);

    // viewBox 200×100 → scale 5, centred vertically (offset 250).
    final guide = r.steps[0].strokes.single;
    expect(guide.isGuide, isTrue);
    expect(guide.points, const [LessonPoint(0, 500), LessonPoint(1000, 500)]);
    expect(guide.width, 5);
    expect(r.steps[0].instruction, isEmpty);

    // Circle: translated by the layer transform, radius 40 → 200.
    final body = r.steps[1].strokes.single;
    final box = BBox.around(body.points)!;
    expect(box.left, closeTo(300, 1));
    expect(box.right, closeTo(700, 1));
    expect(box.top, closeTo(300, 1));
    expect(body.points.first, body.points.last);
    expect(body.width, 10);
    expect(r.steps[1].instruction, {'en': 'Draw the body'});

    // Default "Layer N" labels are not instructions; no width → default pen.
    expect(r.steps[2].instruction, isEmpty);
    expect(r.steps[2].strokes, hasLength(2));
    expect(r.steps[2].strokes.first.points, const [
      LessonPoint(750, 500),
      LessonPoint(950, 350),
      LessonPoint(950, 650),
      LessonPoint(750, 500),
    ]);
    expect(r.steps[2].strokes.first.width, 8);
    expect(r.steps[2].durationMs, greaterThanOrEqualTo(800));
  });

  test('imported steps form a valid lesson body', () {
    for (final step in importSvg(_layered).steps) {
      for (final stroke in step.strokes) {
        expect(stroke.points.every((p) => p.isInCanvas), isTrue);
      }
    }
  });

  test('without groups each shape is its own step', () {
    final r = importSvg('''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
  <polyline points="10,10 90,10 90,90"/>
  <polygon points="20,20 40,20 30,40"/>
  <ellipse cx="50" cy="50" rx="30" ry="10"/>
</svg>''');
    expect(r.steps, hasLength(3));
    expect(r.steps[0].strokes.single.points, const [
      LessonPoint(100, 100),
      LessonPoint(900, 100),
      LessonPoint(900, 900),
    ]);
    expect(r.steps[1].strokes.single.points, hasLength(4));
  });

  test('curves, relative commands and arcs are flattened', () {
    final r = importSvg('''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
  <path d="M10 50 c 0 -40 80 -40 80 0 s -40 40 -80 0"/>
  <path d="M10,80 q20,-30 40,0 t40,0"/>
  <path d="M20 50 a30 30 0 1 0 60 0a30,30 0 1,0 -60,0"/>
  <path d="M20 50a30 30 0 1160 0"/>
</svg>''');
    expect(r.warnings, isEmpty);
    expect(r.steps, hasLength(4));

    final cubic = BBox.around(r.steps[0].strokes.single.points)!;
    expect(cubic.left, closeTo(100, 2));
    expect(cubic.right, closeTo(900, 2));
    expect(cubic.top, closeTo(200, 3)); // cubic peaks at 3/4 of the handles
    expect(r.steps[0].strokes.single.points.length, greaterThan(6));

    final quad = r.steps[1].strokes.single.points;
    expect(quad.first, const LessonPoint(100, 800));
    expect(quad.last, const LessonPoint(900, 800));

    // Two half-circle arcs make a full circle of radius 30 around (50, 50).
    final circle = BBox.around(r.steps[2].strokes.single.points)!;
    expect(circle.left, closeTo(200, 2));
    expect(circle.right, closeTo(800, 2));
    expect(circle.top, closeTo(200, 2));
    expect(circle.bottom, closeTo(800, 2));

    // Compact arc flags ("1160" = large 1, sweep 1, x 60): upper half circle.
    final half = BBox.around(r.steps[3].strokes.single.points)!;
    expect(half.top, closeTo(200, 2));
    expect(half.bottom, closeTo(500, 2));
  });

  test('nested transforms compose', () {
    final r = importSvg('''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
  <g transform="translate(50,50) scale(2)">
    <g transform="rotate(90)">
      <line x1="0" y1="0" x2="10" y2="0"/>
    </g>
  </g>
</svg>''');
    // (10,0) → rotate 90° → (0,10) → scale 2 → (0,20) → translate → (50,70).
    expect(r.steps.single.strokes.single.points, const [
      LessonPoint(500, 500),
      LessonPoint(500, 700),
    ]);
  });

  test('missing viewBox falls back to drawing bounds', () {
    final r = importSvg(
      '<svg xmlns="http://www.w3.org/2000/svg">'
      '<line x1="100" y1="100" x2="300" y2="200"/></svg>',
    );
    expect(r.warnings.single, contains('viewBox'));
    expect(r.steps.single.strokes.single.points, const [
      LessonPoint(0, 250),
      LessonPoint(1000, 750),
    ]);
  });

  test('bad input reports instead of throwing', () {
    expect(importSvg('not xml <').steps, isEmpty);
    expect(importSvg('not xml <').warnings, isNotEmpty);
    expect(importSvg('<html/>').warnings.single, contains('<svg>'));
    expect(
      importSvg('<svg xmlns="http://www.w3.org/2000/svg"/>').warnings.single,
      contains('No drawable'),
    );
  });
}
