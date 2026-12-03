import 'dart:convert';

import '../model/anim_spec.dart';
import '../model/geometry.dart';
import '../model/learning_path.dart';
import '../model/lesson.dart';
import '../model/localized_text.dart';
import 'json_reader.dart';
import 'parse_result.dart';

final RegExp _locale = RegExp(r'^[a-z]{2,3}$');
final RegExp _slug = RegExp(r'^[a-z0-9_]+$');
final RegExp _lessonId = RegExp(r'^[a-z0-9_]+\.[a-z0-9_]+$');
final RegExp _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

const double _maxStrokeWidth = 100;
const int _maxStepDurationMs = 60000;

/// Decodes and validates a `lesson.json` source string.
ParseResult<Lesson> decodeLesson(
  String source, {
  List<String> requiredLocales = kLaunchLocales,
}) => _decode(
  source,
  (json) => parseLesson(json, requiredLocales: requiredLocales),
);

/// Decodes and validates an `anim.json` source string.
ParseResult<AnimSpec> decodeAnimSpec(String source) =>
    _decode(source, parseAnimSpec);

/// Decodes and validates `content/paths.json`.
ParseResult<PathCatalog> decodePathCatalog(
  String source, {
  List<String> requiredLocales = kLaunchLocales,
}) => _decode(
  source,
  (json) => parsePathCatalog(json, requiredLocales: requiredLocales),
);

ParseResult<T> _decode<T>(
  String source,
  ParseResult<T> Function(Object? json) parse,
) {
  final Object? json;
  try {
    json = jsonDecode(source);
  } on FormatException catch (e) {
    return ParseResult(
      issues: [ValidationIssue.error('', 'invalid JSON: ${e.message}')],
    );
  }
  return parse(json);
}

/// Returns the declared schema version, or records an error.
int? _schema(JsonReader r, Map<String, Object?> root) =>
    r.integer(root, 'schema', '', min: 1);

ParseResult<Lesson> parseLesson(
  Object? json, {
  List<String> requiredLocales = kLaunchLocales,
}) {
  final r = JsonReader();
  final root = r.object(json, '');
  if (root == null) return ParseResult(issues: r.issues);

  final schema = _schema(r, root);
  if (schema == null) return ParseResult(issues: r.issues);
  if (schema != kLessonSchemaVersion) {
    return _unsupported(schema, kLessonSchemaVersion);
  }

  final id = r.string(root, 'id', '', pattern: _lessonId);
  final path = r.string(root, 'path', '', pattern: _slug);
  if (id != null && path != null && !id.startsWith('$path.')) {
    r.error('id', '"$id" must start with its path "$path."');
  }
  final order = r.integer(root, 'order', '', min: 1);
  final difficulty = r.integer(root, 'difficulty', '', min: 1, max: 5);
  final ageMin = r.integer(root, 'ageMin', '', min: 3, max: 12);
  final free = r.boolean(root, 'free', '');
  final title = r.localized(
    root,
    'title',
    '',
    requiredLocales: requiredLocales,
  );
  final skills = _skills(r, root);
  final season = r.string(root, 'season', '', required: false, pattern: _slug);
  final animation = r.string(root, 'animation', '', required: false);
  final steps = _steps(r, root, requiredLocales);
  final template = _template(r, root);

  if (template != null && steps != null) {
    _checkStrokesInsideBBox(r, steps, template.bbox);
  }

  if (r.hasErrors) return ParseResult(issues: r.issues);
  return ParseResult(
    issues: r.issues,
    value: Lesson(
      schema: schema,
      id: id!,
      path: path!,
      order: order!,
      difficulty: difficulty!,
      ageMin: ageMin!,
      free: free!,
      title: title!,
      skills: skills!,
      season: season,
      animation: animation,
      steps: steps!,
      template: template!,
    ),
  );
}

ParseResult<T> _unsupported<T>(int found, int supported) => ParseResult(
  unsupportedSchema: true,
  issues: [
    ValidationIssue.error(
      'schema',
      'version $found is not supported (expected $supported)',
    ),
  ],
);

List<String>? _skills(JsonReader r, Map<String, Object?> root) {
  final raw = r.list(root, 'skills', '');
  if (raw == null) return null;
  final out = <String>[];
  for (var i = 0; i < raw.length; i++) {
    final v = raw[i];
    if (v is String && _slug.hasMatch(v)) {
      out.add(v);
      if (!kSkills.contains(v)) {
        r.warning(
          JsonReader.index('skills', i),
          '"$v" is not one of the skills the parent panel knows '
          '(${kSkills.join(', ')})',
        );
      }
    } else {
      r.error(JsonReader.index('skills', i), 'must be a lowercase slug');
    }
  }
  if (out.isEmpty && raw.isEmpty) {
    r.warning('skills', 'is empty; the parent panel will show nothing');
  }
  return out;
}

List<LessonStep>? _steps(
  JsonReader r,
  Map<String, Object?> root,
  List<String> locales,
) {
  final raw = r.list(root, 'steps', '');
  if (raw == null) return null;
  if (raw.isEmpty) {
    r.error('steps', 'needs at least one step');
    return null;
  }
  final out = <LessonStep>[];
  final seen = <String>{};
  for (var i = 0; i < raw.length; i++) {
    final p = JsonReader.index('steps', i);
    final m = r.object(raw[i], p);
    if (m == null) continue;
    final id = r.string(m, 'id', p);
    if (id != null && !seen.add(id)) {
      r.error(JsonReader.key(p, 'id'), 'duplicate step id "$id"');
    }
    final instruction = r.localized(
      m,
      'instruction',
      p,
      requiredLocales: locales,
    );
    final audio = _audio(r, m, p);
    var mode = StepMode.draw;
    final modeName = m['mode'];
    if (modeName != null) {
      final parsed = modeName is String ? StepMode.tryParse(modeName) : null;
      if (parsed == null) {
        r.error(JsonReader.key(p, 'mode'), 'unknown step mode "$modeName"');
      } else {
        mode = parsed;
      }
    }
    final strokes = _strokes(r, m, p, mode);
    final duration = r.integer(
      m,
      'durationMs',
      p,
      min: 1,
      max: _maxStepDurationMs,
    );
    if (id != null &&
        instruction != null &&
        audio != null &&
        strokes != null &&
        duration != null) {
      out.add(
        LessonStep(
          id: id,
          instruction: instruction,
          audio: audio,
          mode: mode,
          strokes: strokes,
          durationMs: duration,
        ),
      );
    }
  }
  _checkGuides(r, out);
  return out;
}

/// Guides must be introduced before they are erased, and should be erased
/// before the lesson ends so the child's final drawing is clean.
void _checkGuides(JsonReader r, List<LessonStep> steps) {
  var pendingGuides = false;
  for (var i = 0; i < steps.length; i++) {
    final step = steps[i];
    if (step.mode == StepMode.eraseGuides) {
      if (!pendingGuides) {
        r.warning(
          JsonReader.index('steps', i),
          'erases guides but no guide strokes come before it',
        );
      }
      pendingGuides = false;
    }
    if (step.strokes.any((s) => s.isGuide)) pendingGuides = true;
  }
  if (pendingGuides) {
    r.warning('steps', 'guide strokes are never erased by an eraseGuides step');
  }
}

Map<String, String>? _audio(
  JsonReader r,
  Map<String, Object?> step,
  String parent,
) {
  final path = JsonReader.key(parent, 'audio');
  if (step['audio'] == null) return const {};
  final m = r.object(step['audio'], path);
  if (m == null) return null;
  final out = <String, String>{};
  for (final e in m.entries) {
    final v = e.value;
    if (v is String &&
        v.isNotEmpty &&
        !v.startsWith('/') &&
        !v.contains('..')) {
      out[e.key] = v;
    } else {
      r.error(
        JsonReader.key(path, e.key),
        'must be a relative path inside the lesson folder',
      );
    }
  }
  return out;
}

List<Stroke>? _strokes(
  JsonReader r,
  Map<String, Object?> step,
  String parent,
  StepMode mode,
) {
  final path = JsonReader.key(parent, 'strokes');
  if (mode != StepMode.draw) {
    final v = step['strokes'];
    if (v == null || (v is List && v.isEmpty)) return const [];
    r.error(path, 'must be empty for a "${mode.name}" step');
    return null;
  }
  final raw = r.listValue(step['strokes'], path);
  if (raw == null) return null;
  if (raw.isEmpty) {
    r.error(path, 'needs at least one stroke');
    return null;
  }
  final out = <Stroke>[];
  var ok = true;
  for (var i = 0; i < raw.length; i++) {
    final p = JsonReader.index(path, i);
    final m = r.object(raw[i], p);
    if (m == null) {
      ok = false;
      continue;
    }
    final points = r.points(
      m['points'],
      JsonReader.key(p, 'points'),
      minLength: 1,
    );
    final width = r.number(
      m,
      'width',
      p,
      min: 0,
      exclusiveMin: true,
      max: _maxStrokeWidth,
    );
    var tool = StrokeTool.pencil;
    final toolName = m['tool'];
    if (toolName != null) {
      final parsed = toolName is String ? StrokeTool.tryParse(toolName) : null;
      if (parsed == null) {
        r.warning(
          JsonReader.key(p, 'tool'),
          'unknown tool "$toolName", using pencil',
        );
      } else {
        tool = parsed;
      }
    }
    var kind = StrokeKind.line;
    final kindName = m['kind'];
    if (kindName != null) {
      final parsed = kindName is String ? StrokeKind.tryParse(kindName) : null;
      if (parsed == null) {
        r.error(JsonReader.key(p, 'kind'), 'unknown stroke kind "$kindName"');
        ok = false;
        continue;
      }
      kind = parsed;
    }
    if (points == null || width == null) {
      ok = false;
      continue;
    }
    out.add(Stroke(points: points, width: width, tool: tool, kind: kind));
  }
  return ok ? out : null;
}

LessonTemplate? _template(JsonReader r, Map<String, Object?> root) {
  final m = r.object(root['template'], 'template');
  if (m == null) return null;
  final bbox = _bbox(r, m['bbox'], 'template.bbox');

  final silhouette = <List<LessonPoint>>[];
  final rawSil = r.list(m, 'silhouette', 'template', required: false);
  var silOk = true;
  if (rawSil != null) {
    for (var i = 0; i < rawSil.length; i++) {
      final poly = r.points(
        rawSil[i],
        JsonReader.index('template.silhouette', i),
        minLength: 3,
      );
      if (poly == null) {
        silOk = false;
      } else {
        silhouette.add(poly);
      }
    }
  }
  if (silhouette.isEmpty && silOk) {
    r.warning(
      'template.silhouette',
      'is empty; photo alignment will fall back to the sticker preset',
    );
  }
  if (bbox == null || !silOk) return null;
  return LessonTemplate(bbox: bbox, silhouette: silhouette);
}

BBox? _bbox(JsonReader r, Object? value, String path) {
  final raw = r.listValue(value, path);
  if (raw == null) return null;
  if (raw.length != 4 || raw.any((v) => v is! num || !v.isFinite)) {
    r.error(path, 'must be [left, top, right, bottom]');
    return null;
  }
  final v = [for (final n in raw) (n! as num).toDouble()];
  final box = BBox(v[0], v[1], v[2], v[3]);
  if (box.width <= 0 || box.height <= 0) {
    r.error(path, 'right/bottom must be greater than left/top');
    return null;
  }
  if (v.any((n) => n < 0 || n > kCanvasSize)) {
    r.error(path, 'must lie inside the 0–${kCanvasSize.toInt()} canvas');
    return null;
  }
  return box;
}

/// Line points outside the template box mean the box is stale; the photo
/// alignment step would crop part of the drawing. Guides are ignored: they
/// are erased and never part of the final drawing.
void _checkStrokesInsideBBox(JsonReader r, List<LessonStep> steps, BBox box) {
  const tolerance = 1.0;
  for (var s = 0; s < steps.length; s++) {
    for (final stroke in steps[s].strokes) {
      if (stroke.isGuide) continue;
      for (final p in stroke.points) {
        if (p.x < box.left - tolerance ||
            p.x > box.right + tolerance ||
            p.y < box.top - tolerance ||
            p.y > box.bottom + tolerance) {
          r.warning(
            'template.bbox',
            'does not contain stroke point $p of step "${steps[s].id}"',
          );
          return;
        }
      }
    }
  }
}

/// Parses `anim.json`. An unknown preset or motion is a warning and degrades to
/// the sticker preset / drops the region — the child must never see an error.
ParseResult<AnimSpec> parseAnimSpec(Object? json) {
  final r = JsonReader();
  final root = r.object(json, '');
  if (root == null) return ParseResult(issues: r.issues);
  final schema = _schema(r, root);
  if (schema == null) return ParseResult(issues: r.issues);
  if (schema != kAnimSchemaVersion) {
    return _unsupported(schema, kAnimSchemaVersion);
  }

  final presetName = r.string(root, 'preset', '');
  var preset = AnimPreset.sticker;
  if (presetName != null) {
    final parsed = AnimPreset.tryParse(presetName);
    if (parsed == null) {
      r.warning('preset', 'unknown preset "$presetName", using sticker');
    } else {
      preset = parsed;
    }
  }
  final scene = r.string(root, 'scene', '', pattern: _slug);
  final regions = _regions(r, root);

  var params = const AnimParams();
  final pm = r.object(root['params'], 'params', required: false);
  if (pm != null) {
    final amplitude = r.number(
      pm,
      'amplitude',
      'params',
      required: false,
      min: 0,
      max: 0.5,
    );
    final speed = r.number(
      pm,
      'speed',
      'params',
      required: false,
      min: 0.1,
      max: 4,
    );
    params = AnimParams(
      amplitude: amplitude ?? params.amplitude,
      speed: speed ?? params.speed,
    );
  }

  if (r.hasErrors) return ParseResult(issues: r.issues);
  return ParseResult(
    issues: r.issues,
    value: AnimSpec(
      schema: schema,
      preset: preset,
      scene: scene!,
      regions: regions,
      params: params,
    ),
  );
}

List<AnimRegion> _regions(JsonReader r, Map<String, Object?> root) {
  final raw = r.list(root, 'regions', '', required: false);
  if (raw == null) return const [];
  final out = <AnimRegion>[];
  final seen = <String>{};
  for (var i = 0; i < raw.length; i++) {
    final p = JsonReader.index('regions', i);
    final m = r.object(raw[i], p);
    if (m == null) continue;
    final id = r.string(m, 'id', p);
    if (id != null && !seen.add(id)) {
      r.error(JsonReader.key(p, 'id'), 'duplicate region id "$id"');
    }
    final polygon = r.points(
      m['polygon'],
      JsonReader.key(p, 'polygon'),
      minLength: 3,
    );
    final pivot = m['pivot'] == null
        ? null
        : r.point(m['pivot'], JsonReader.key(p, 'pivot'));
    final motionName = r.string(m, 'motion', p);
    final motion = motionName == null
        ? null
        : RegionMotion.tryParse(motionName);
    if (motionName != null && motion == null) {
      r.warning(
        JsonReader.key(p, 'motion'),
        'unknown motion "$motionName", region ignored',
      );
      continue;
    }
    if (id != null && polygon != null && motion != null) {
      out.add(
        AnimRegion(id: id, polygon: polygon, motion: motion, pivot: pivot),
      );
    }
  }
  return out;
}

ParseResult<PathCatalog> parsePathCatalog(
  Object? json, {
  List<String> requiredLocales = kLaunchLocales,
}) {
  final r = JsonReader();
  final root = r.object(json, '');
  if (root == null) return ParseResult(issues: r.issues);
  final schema = _schema(r, root);
  if (schema == null) return ParseResult(issues: r.issues);
  if (schema != kPathsSchemaVersion) {
    return _unsupported(schema, kPathsSchemaVersion);
  }

  final raw = r.list(root, 'paths', '');
  final paths = <LearningPath>[];
  final ids = <String>{};
  final lessonIds = <String>{};
  if (raw != null) {
    for (var i = 0; i < raw.length; i++) {
      final p = JsonReader.index('paths', i);
      final m = r.object(raw[i], p);
      if (m == null) continue;
      final id = r.string(m, 'id', p, pattern: _slug);
      if (id != null && !ids.add(id)) {
        r.error(JsonReader.key(p, 'id'), 'duplicate path id "$id"');
      }
      final order = r.integer(m, 'order', p, min: 1);
      final title = r.localized(
        m,
        'title',
        p,
        requiredLocales: requiredLocales,
      );
      final scene = r.string(m, 'scene', p, required: false, pattern: _slug);
      final locales = <String>[];
      final localesRaw = m['locales'];
      if (localesRaw != null) {
        if (localesRaw is! List ||
            localesRaw.any((l) => l is! String || !_locale.hasMatch(l))) {
          r.error(
            JsonReader.key(p, 'locales'),
            'must be a list of language codes like "tr"',
          );
        } else {
          locales.addAll(localesRaw.cast<String>());
        }
      }
      final fromRaw = r.string(m, 'from', p, required: false, pattern: _day);
      final from = fromRaw == null ? null : DateTime.tryParse(fromRaw);
      if (fromRaw != null && (from == null || formatDay(from) != fromRaw)) {
        r.error(JsonReader.key(p, 'from'), 'is not a date like "2027-01-15"');
      }
      final lessonsRaw = r.list(m, 'lessons', p);
      final lessons = <String>[];
      if (lessonsRaw != null) {
        for (var j = 0; j < lessonsRaw.length; j++) {
          final lp = JsonReader.index(JsonReader.key(p, 'lessons'), j);
          final v = lessonsRaw[j];
          if (v is! String || !_lessonId.hasMatch(v)) {
            r.error(lp, 'must be a lesson id like "sea.fish_01"');
          } else if (id != null && !v.startsWith('$id.')) {
            r.error(lp, '"$v" does not belong to path "$id"');
          } else if (!lessonIds.add(v)) {
            r.error(lp, 'lesson "$v" is listed twice');
          } else {
            lessons.add(v);
          }
        }
      }
      if (id != null && order != null && title != null) {
        paths.add(
          LearningPath(
            id: id,
            order: order,
            title: title,
            lessons: lessons,
            scene: scene,
            locales: locales,
            from: from,
          ),
        );
      }
    }
  }
  if (r.hasErrors) return ParseResult(issues: r.issues);
  paths.sort((a, b) => a.order.compareTo(b.order));
  return ParseResult(
    issues: r.issues,
    value: PathCatalog(schema: schema, paths: paths),
  );
}
