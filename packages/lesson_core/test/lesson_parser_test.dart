import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_core.dart';

import 'fixtures.dart';

List<String> errorPaths(ParseResult<Object?> r) => [
  for (final e in r.errors) e.path,
];

void main() {
  test('parses a valid lesson', () {
    final r = parseLesson(validLessonJson());
    expect(r.isOk, isTrue, reason: '$r');
    expect(r.warnings, isEmpty);
    final lesson = r.value!;
    expect(lesson.id, 'sea.test_01');
    expect(lesson.steps, hasLength(2));
    expect(lesson.steps[0].audio, {'tr': 'audio/tr/s1.m4a'});
    expect(
      lesson.steps[1].strokes.single.points.single,
      const LessonPoint(500, 200),
    );
    expect(lesson.steps[1].strokes.single.tool, StrokeTool.pencil);
    expect(lesson.template.bbox, const BBox(100, 100, 900, 900));
  });

  test('toJson round-trips', () {
    final first = parseLesson(validLessonJson()).value!;
    final again = decodeLesson(jsonEncode(first.toJson()));
    expect(again.isOk, isTrue, reason: '$again');
    expect(jsonEncode(again.value!.toJson()), jsonEncode(first.toJson()));
  });

  test('unknown schema version is flagged, not thrown', () {
    final json = validLessonJson()..['schema'] = 2;
    final r = parseLesson(json);
    expect(r.isOk, isFalse);
    expect(r.unsupportedSchema, isTrue);
  });

  test('invalid JSON text is an error, not an exception', () {
    final r = decodeLesson('{"schema": 1,');
    expect(r.isOk, isFalse);
    expect(r.unsupportedSchema, isFalse);
    expect(r.errors.single.message, startsWith('invalid JSON'));
  });

  test('non-object root', () {
    expect(parseLesson([1, 2]).isOk, isFalse);
    expect(parseLesson(null).isOk, isFalse);
  });

  test('id must belong to its path', () {
    final json = validLessonJson()..['id'] = 'forest.test_01';
    expect(errorPaths(parseLesson(json)), contains('id'));
  });

  test('difficulty out of range', () {
    final json = validLessonJson()..['difficulty'] = 6;
    expect(errorPaths(parseLesson(json)), ['difficulty']);
  });

  test('out-of-canvas point reports exact location', () {
    final json = validLessonJson();
    stroke(json, 0, 0)['points'] = [
      [100, 100],
      [1001, 50],
    ];
    expect(errorPaths(parseLesson(json)), ['steps[0].strokes[0].points[1]']);
  });

  test('malformed point', () {
    final json = validLessonJson();
    stroke(json, 0, 0)['points'] = [
      [100],
      'x',
    ];
    expect(errorPaths(parseLesson(json)), [
      'steps[0].strokes[0].points[0]',
      'steps[0].strokes[0].points[1]',
    ]);
  });

  test('duplicate step ids', () {
    final json = validLessonJson();
    step(json, 1)['id'] = 's1';
    expect(errorPaths(parseLesson(json)), ['steps[1].id']);
  });

  test('empty steps and strokes', () {
    expect(
      errorPaths(parseLesson(validLessonJson()..['steps'] = <Object?>[])),
      ['steps'],
    );
    final json = validLessonJson();
    step(json, 0)['strokes'] = <Object?>[];
    expect(errorPaths(parseLesson(json)), ['steps[0].strokes']);
  });

  test('stroke width must be positive', () {
    final json = validLessonJson();
    stroke(json, 0, 0)['width'] = 0;
    expect(errorPaths(parseLesson(json)), ['steps[0].strokes[0].width']);
  });

  test('audio path may not escape the lesson folder', () {
    final json = validLessonJson();
    step(json, 0)['audio'] = {'tr': '../secret.m4a'};
    expect(errorPaths(parseLesson(json)), ['steps[0].audio.tr']);
  });

  test('missing translation is a warning only', () {
    final json = validLessonJson();
    step(json, 0)['instruction'] = {'tr': 'Bir çizgi çiz.'};
    final r = parseLesson(json);
    expect(r.isOk, isTrue);
    expect(r.warnings.single.path, 'steps[0].instruction');
    expect(r.warnings.single.message, contains('en'));
  });

  test('no text in any language is an error', () {
    final json = validLessonJson()..['title'] = {'tr': ' '};
    expect(errorPaths(parseLesson(json)), ['title']);
  });

  test('unknown tool falls back to pencil with a warning', () {
    final json = validLessonJson();
    stroke(json, 0, 0)['tool'] = 'crayon';
    final r = parseLesson(json);
    expect(r.isOk, isTrue);
    expect(r.value!.steps[0].strokes[0].tool, StrokeTool.pencil);
    expect(r.warnings.single.path, 'steps[0].strokes[0].tool');
  });

  test('bbox must be well-formed', () {
    final json = validLessonJson();
    (json['template']! as Map<String, Object?>)['bbox'] = [900, 100, 100, 900];
    expect(errorPaths(parseLesson(json)), ['template.bbox']);
  });

  test('stale bbox that misses strokes is a warning', () {
    final json = validLessonJson();
    (json['template']! as Map<String, Object?>)['bbox'] = [100, 100, 500, 500];
    final r = parseLesson(json);
    expect(r.isOk, isTrue);
    expect(r.warnings.map((w) => w.path), contains('template.bbox'));
  });

  test('empty silhouette is a warning', () {
    final json = validLessonJson();
    (json['template']! as Map<String, Object?>)['silhouette'] = <Object?>[];
    final r = parseLesson(json);
    expect(r.isOk, isTrue);
    expect(r.warnings.single.path, 'template.silhouette');
  });

  test('collects multiple errors at once', () {
    final json = validLessonJson()
      ..remove('order')
      ..['free'] = 'yes'
      ..['ageMin'] = 1.5;
    expect(
      errorPaths(parseLesson(json)),
      containsAll(['order', 'free', 'ageMin']),
    );
  });

  group('guides and step modes', () {
    Map<String, Object?> withGuides() {
      final json = validLessonJson();
      stroke(json, 0, 0)['kind'] = 'guide';
      (json['steps']! as List<Object?>).add(<String, Object?>{
        'id': 's3',
        'mode': 'eraseGuides',
        'instruction': {'tr': 'Sil.', 'en': 'Erase.'},
        'durationMs': 800,
      });
      return json;
    }

    test('parses guide strokes and an erase step', () {
      final r = parseLesson(withGuides());
      expect(r.isOk, isTrue, reason: '$r');
      final lesson = r.value!;
      expect(lesson.steps[0].strokes.single.isGuide, isTrue);
      expect(lesson.steps[2].mode, StepMode.eraseGuides);
      expect(lesson.steps[2].strokes, isEmpty);
      // Guide-only stroke [100,100]-[900,900] is ignored by the bbox check.
      expect(r.warnings, isEmpty);
    });

    test('round-trips mode and kind', () {
      final first = parseLesson(withGuides()).value!;
      final json = first.toJson();
      final again = parseLesson(jsonDecode(jsonEncode(json)));
      expect(jsonEncode(again.value!.toJson()), jsonEncode(json));
      expect(jsonEncode(json), contains('"kind":"guide"'));
      expect(jsonEncode(json), isNot(contains('"mode":"draw"')));
    });

    test('guides never erased is a warning', () {
      final json = validLessonJson();
      stroke(json, 0, 0)['kind'] = 'guide';
      final r = parseLesson(json);
      expect(r.isOk, isTrue);
      expect(r.warnings.single.path, 'steps');
    });

    test('erase step without guides is a warning', () {
      final json = withGuides();
      stroke(json, 0, 0).remove('kind');
      final r = parseLesson(json);
      expect(r.isOk, isTrue);
      expect(r.warnings.single.path, 'steps[2]');
    });

    test('freeform step needs no strokes', () {
      final json = validLessonJson();
      step(json, 1)
        ..['mode'] = 'freeform'
        ..remove('strokes');
      final r = parseLesson(json);
      expect(r.isOk, isTrue, reason: '$r');
      expect(r.value!.steps[1].mode, StepMode.freeform);
    });

    test('non-draw step with strokes is an error', () {
      final json = validLessonJson();
      step(json, 1)['mode'] = 'freeform';
      expect(errorPaths(parseLesson(json)), ['steps[1].strokes']);
    });

    test('unknown mode and kind are errors', () {
      final json = validLessonJson();
      step(json, 1)['mode'] = 'dance';
      stroke(json, 0, 0)['kind'] = 'ghost';
      expect(
        errorPaths(parseLesson(json)),
        containsAll(['steps[1].mode', 'steps[0].strokes[0].kind']),
      );
    });
  });
}
