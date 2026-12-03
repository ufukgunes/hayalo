// Building blocks for the lesson generators (gen_*_path.dart): simple
// geometric parts (ellipses, arcs, smooth curves through a few points),
// step builders, and the writer that turns drafts into lesson folders.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:lesson_core/lesson_core.dart';

typedef Pt = LessonPoint;

// --- geometry ---------------------------------------------------------------

double rad(double deg) => deg * math.pi / 180;

/// Arc of an ellipse from [a0] to [a1] degrees (screen coordinates: 0 =
/// right, 90 = down). About one point per 10 degrees.
List<Pt> arc(double cx, double cy, double rx, double ry, double a0, double a1) {
  final n = math.max(4, ((a1 - a0).abs() / 10).ceil());
  return [
    for (var i = 0; i <= n; i++)
      Pt(
        cx + rx * math.cos(rad(a0 + (a1 - a0) * i / n)),
        cy + ry * math.sin(rad(a0 + (a1 - a0) * i / n)),
      ),
  ];
}

/// A closed ellipse starting (and ending) at [start] degrees.
List<Pt> ellipse(
  double cx,
  double cy,
  double rx,
  double ry, {
  double start = 180,
}) => arc(cx, cy, rx, ry, start, start + 360);

List<Pt> circle(double cx, double cy, double r, {double start = 180}) =>
    ellipse(cx, cy, r, r, start: start);

List<Pt> pts(List<List<num>> raw) => [
  for (final p in raw) Pt(p[0].toDouble(), p[1].toDouble()),
];

/// Smooth curve through [raw] (Catmull-Rom). [closed] joins the last point
/// back to the first.
List<Pt> curve(List<List<num>> raw, {bool closed = false, int samples = 5}) {
  final p = pts(raw);
  final out = <Pt>[];
  final n = p.length;
  final segments = closed ? n : n - 1;
  Pt at(int i) => closed ? p[i % n] : p[i.clamp(0, n - 1)];
  for (var s = 0; s < segments; s++) {
    final p0 = at(s - 1 + (closed ? n : 0));
    final p1 = at(s);
    final p2 = at(s + 1);
    final p3 = at(s + 2);
    for (var k = 0; k < samples; k++) {
      final t = k / samples;
      final t2 = t * t;
      final t3 = t2 * t;
      double f(double a, double b, double c, double d) =>
          0.5 *
          (2 * b +
              (-a + c) * t +
              (2 * a - 5 * b + 4 * c - d) * t2 +
              (-a + 3 * b - 3 * c + d) * t3);
      out.add(Pt(f(p0.x, p1.x, p2.x, p3.x), f(p0.y, p1.y, p2.y, p3.y)));
    }
  }
  out.add(closed ? p.first : p.last);
  return out;
}

/// A wavy line from ([x0], [y]) to ([x1], [y]) with [waves] full waves.
List<Pt> wave(double x0, double x1, double y, double amp, int waves) {
  final n = waves * 8;
  return [
    for (var i = 0; i <= n; i++)
      Pt(
        x0 + (x1 - x0) * i / n,
        y - amp * math.sin(2 * math.pi * waves * i / n),
      ),
  ];
}

/// A wavy line from [from] to [to] with [waves] full waves sideways.
List<Pt> wavyLine(Pt from, Pt to, double amp, int waves) {
  final dx = to.x - from.x;
  final dy = to.y - from.y;
  final len = math.sqrt(dx * dx + dy * dy);
  final nx = -dy / len;
  final ny = dx / len;
  final n = waves * 8;
  return [
    for (var i = 0; i <= n; i++)
      Pt(
        from.x + dx * i / n + nx * amp * math.sin(2 * math.pi * waves * i / n),
        from.y + dy * i / n + ny * amp * math.sin(2 * math.pi * waves * i / n),
      ),
  ];
}

List<Pt> mirrorX(List<Pt> p) => [for (final q in p) Pt(1000 - q.x, q.y)];

List<Pt> mirrorY(List<Pt> p, [double axis = 500]) => [
  for (final q in p) Pt(q.x, 2 * axis - q.y),
];

// --- lesson building --------------------------------------------------------

Pt _round(Pt p) => Pt(
  p.x.roundToDouble().clamp(0, kCanvasSize),
  p.y.roundToDouble().clamp(0, kCanvasSize),
);

Stroke line(List<Pt> p, {double width = 8}) =>
    Stroke(points: [for (final q in p) _round(q)], width: width);

Stroke guide(List<Pt> p) => Stroke(
  points: [for (final q in p) _round(q)],
  width: 4,
  kind: StrokeKind.guide,
);

double _length(List<Stroke> strokes) {
  var total = 0.0;
  for (final s in strokes) {
    for (var i = 1; i < s.points.length; i++) {
      final a = s.points[i - 1];
      final b = s.points[i];
      total += math.sqrt(math.pow(b.x - a.x, 2) + math.pow(b.y - a.y, 2));
    }
  }
  return total;
}

class LessonSteps {
  final List<LessonStep> steps = [];

  String get _id => 's${steps.length + 1}';

  void draw(String tr, String en, List<Stroke> strokes) {
    final ms = (900 + _length(strokes) * 2.2).clamp(1200, 6000).round();
    steps.add(
      LessonStep(
        id: _id,
        instruction: LocalizedText({'tr': tr, 'en': en}),
        strokes: strokes,
        durationMs: ms,
      ),
    );
  }

  void erase() => steps.add(
    LessonStep(
      id: _id,
      mode: StepMode.eraseGuides,
      instruction: const LocalizedText({
        'tr': 'Yardımcı çizgiyi silgiyle hafifçe sil.',
        'en': 'Gently erase the helper line.',
      }),
      strokes: const [],
      durationMs: 1500,
    ),
  );

  void free(String tr, String en) => steps.add(
    LessonStep(
      id: _id,
      mode: StepMode.freeform,
      instruction: LocalizedText({'tr': tr, 'en': en}),
      strokes: const [],
      durationMs: 3000,
    ),
  );
}

class LessonDraft {
  LessonDraft({
    required this.name,
    required this.difficulty,
    required this.titleTr,
    required this.titleEn,
    required this.skills,
    required this.steps,
    required this.preset,
    this.regions = const [],
    this.amplitude = 0.08,
    this.scene,
    this.season,
  });

  final String name;
  final int difficulty;
  final String titleTr;
  final String titleEn;
  final List<String> skills;
  final void Function(LessonSteps) steps;
  final AnimPreset preset;
  final List<AnimRegion> regions;
  final double amplitude;

  /// "My World" scene, when not the path's own.
  final String? scene;

  /// Seasonal pack (SPEC §11), e.g. `april23`.
  final String? season;
}

AnimRegion region(
  String id,
  List<List<num>> polygon,
  RegionMotion motion,
  List<num> pivot,
) => AnimRegion(
  id: id,
  polygon: pts(polygon),
  motion: motion,
  pivot: Pt(pivot[0].toDouble(), pivot[1].toDouble()),
);

// --- output -----------------------------------------------------------------

/// Writes [drafts] as the lessons of path [pathId] after the hand-made
/// lessons in [keep], adds their folders to `content/pubspec.yaml`, and
/// lists them in `content/paths.json` (creating the path with [title] and
/// [order] if it is new). [from] is the day a monthly pack comes out
/// (`2027-01-15`). Existing lesson folders are left alone unless
/// `--force` is in [args]: once edited in Studio, a lesson must not be
/// regenerated. Run from the repo root.
void writeDrafts(
  List<String> args, {
  required String pathId,
  required String scene,
  required List<LessonDraft> drafts,
  required Map<String, String> title,
  required int order,
  List<String> keep = const [],
  List<String> locales = const [],
  String? from,
}) {
  final force = args.contains('--force');
  if (!File('content/paths.json').existsSync()) {
    stderr.writeln('Run from the repo root.');
    exitCode = 2;
    return;
  }
  final root = Directory('content/lessons/$pathId');
  final pubspecFile = File('content/pubspec.yaml');
  var pubspec = pubspecFile.readAsStringSync();

  for (final (i, d) in drafts.indexed) {
    final id = '$pathId.${d.name}';
    final dir = Directory('${root.path}/${d.name}');
    final entry = '    - lessons/$pathId/${d.name}/\n';
    if (!pubspec.contains(entry)) {
      pubspec = '${pubspec.trimRight()}\n$entry';
    }
    if (dir.existsSync() && !force) {
      stdout.writeln('keep  $id');
      continue;
    }
    final steps = LessonSteps();
    d.steps(steps);
    final position = keep.length + i + 1;
    final draft = Lesson(
      id: id,
      path: pathId,
      order: position,
      difficulty: d.difficulty,
      ageMin: d.difficulty <= 2 ? 5 : (d.difficulty <= 4 ? 6 : 7),
      free: position == 1,
      title: LocalizedText({'tr': d.titleTr, 'en': d.titleEn}),
      skills: d.skills,
      steps: steps.steps,
      template: const LessonTemplate(bbox: BBox(0, 0, 1000, 1000)),
      animation: 'anim.json',
      season: d.season,
    );
    final json = draft.toJson()
      ..['template'] = buildTemplate(draft.steps).toJson();
    final anim = AnimSpec(
      preset: d.preset,
      scene: d.scene ?? scene,
      regions: d.regions,
      params: AnimParams(amplitude: d.amplitude),
    );

    final lessonText = encodeContentJson(json);
    final animText = encodeContentJson(anim.toJson());
    final check = decodeLesson(lessonText);
    final animCheck = decodeAnimSpec(animText);
    final issues = [...check.issues, ...animCheck.issues];
    if (check.value == null || animCheck.value == null) {
      stderr.writeln('FAIL  $id: ${issues.join('; ')}');
      exitCode = 1;
      continue;
    }
    dir.createSync(recursive: true);
    File('${dir.path}/lesson.json').writeAsStringSync(lessonText);
    File('${dir.path}/anim.json').writeAsStringSync(animText);
    stdout.writeln(
      'write $id: ${draft.steps.length} steps'
      '${issues.isEmpty ? '' : ' (${issues.join('; ')})'}',
    );
  }
  pubspecFile.writeAsStringSync(pubspec);

  // paths.json lists the path's lessons in order.
  final pathsFile = File('content/paths.json');
  final paths =
      jsonDecode(pathsFile.readAsStringSync()) as Map<String, Object?>;
  final list = (paths['paths']! as List).cast<Map<String, Object?>>();
  final lessons = [...keep, for (final d in drafts) '$pathId.${d.name}'];
  final existing = list.where((p) => p['id'] == pathId).firstOrNull;
  if (existing != null) {
    existing['lessons'] = lessons;
    if (locales.isNotEmpty) existing['locales'] = locales;
    if (from != null) existing['from'] = from;
  } else {
    list
      ..add({
        'id': pathId,
        'order': order,
        'title': title,
        'scene': scene,
        if (locales.isNotEmpty) 'locales': locales,
        'from': ?from,
        'lessons': lessons,
      })
      ..sort((a, b) => (a['order']! as int).compareTo(b['order']! as int));
  }
  pathsFile.writeAsStringSync(encodeContentJson(paths));
}
