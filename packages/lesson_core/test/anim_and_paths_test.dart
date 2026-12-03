import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_core.dart';

Map<String, Object?> validAnim() => {
  'schema': 1,
  'preset': 'swim',
  'regions': [
    {
      'id': 'tail',
      'polygon': [
        [700, 400],
        [900, 400],
        [900, 600],
      ],
      'motion': 'flap',
      'pivot': [740, 500],
    },
  ],
  'params': {'amplitude': 0.1, 'speed': 1.5},
  'scene': 'ocean',
};

Map<String, Object?> catalog() => {
  'schema': 1,
  'paths': [
    {
      'id': 'forest',
      'order': 2,
      'title': {'tr': 'Orman', 'en': 'Forest'},
      'lessons': ['forest.fox_01'],
    },
    {
      'id': 'sea',
      'order': 1,
      'title': {'tr': 'Deniz', 'en': 'Sea'},
      'scene': 'ocean',
      'lessons': ['sea.fish_01', 'sea.crab_01'],
    },
  ],
};

Map<String, Object?> pathAt(Map<String, Object?> json, int i) =>
    (json['paths']! as List<Object?>)[i]! as Map<String, Object?>;

void main() {
  group('anim.json', () {
    test('parses and round-trips', () {
      final r = parseAnimSpec(validAnim());
      expect(r.isOk, isTrue, reason: '$r');
      final spec = r.value!;
      expect(spec.preset, AnimPreset.swim);
      expect(spec.regions.single.pivot, const LessonPoint(740, 500));
      expect(spec.params.speed, 1.5);
      final again = decodeAnimSpec(jsonEncode(spec.toJson())).value!;
      expect(jsonEncode(again.toJson()), jsonEncode(spec.toJson()));
    });

    test('unknown preset degrades to sticker', () {
      final r = parseAnimSpec(validAnim()..['preset'] = 'dance');
      expect(r.isOk, isTrue);
      expect(r.value!.preset, AnimPreset.sticker);
      expect(r.warnings.single.path, 'preset');
    });

    test('unknown motion drops the region', () {
      final json = validAnim();
      ((json['regions']! as List<Object?>)[0]!
              as Map<String, Object?>)['motion'] =
          'twirl';
      final r = parseAnimSpec(json);
      expect(r.isOk, isTrue);
      expect(r.value!.regions, isEmpty);
      expect(r.warnings.single.path, 'regions[0].motion');
    });

    test('defaults when params and regions are absent', () {
      final r = parseAnimSpec({
        'schema': 1,
        'preset': 'hop',
        'scene': 'forest',
      });
      expect(r.isOk, isTrue);
      expect(r.value!.params.amplitude, 0.08);
      expect(r.value!.regions, isEmpty);
    });

    test('amplitude out of range', () {
      final json = validAnim()..['params'] = {'amplitude': 2};
      expect(parseAnimSpec(json).errors.single.path, 'params.amplitude');
    });

    test('unsupported schema', () {
      expect(
        parseAnimSpec(validAnim()..['schema'] = 9).unsupportedSchema,
        isTrue,
      );
    });
  });

  group('paths.json', () {
    test('parses and sorts by order', () {
      final r = parsePathCatalog(catalog());
      expect(r.isOk, isTrue, reason: '$r');
      expect(r.value!.paths.map((p) => p.id), ['sea', 'forest']);
      expect(r.value!.paths.first.lessons, ['sea.fish_01', 'sea.crab_01']);
    });

    test('lesson in the wrong path', () {
      final json = catalog();
      pathAt(json, 1)['lessons'] = ['forest.owl_01'];
      expect(parsePathCatalog(json).errors.single.path, 'paths[1].lessons[0]');
    });

    test('duplicate path id', () {
      final json = catalog();
      pathAt(json, 1)['id'] = 'forest';
      pathAt(json, 1)['lessons'] = ['forest.owl_01'];
      expect(parsePathCatalog(json).errors.single.path, 'paths[1].id');
    });

    test('a path for some languages only', () {
      final json = catalog();
      pathAt(json, 1)['locales'] = ['tr'];
      final paths = parsePathCatalog(json).value!.paths;
      final culture = paths.firstWhere((p) => p.locales.isNotEmpty);
      expect(culture.shownIn('tr'), isTrue);
      expect(culture.shownIn('en'), isFalse);
      expect(paths.firstWhere((p) => p.locales.isEmpty).shownIn('ja'), isTrue);
      expect(culture.toJson()['locales'], ['tr']);

      pathAt(json, 1)['locales'] = ['Turkish'];
      expect(parsePathCatalog(json).errors.single.path, 'paths[1].locales');
    });

    test('a monthly pack is out from its day on', () {
      final json = catalog();
      pathAt(json, 1)['from'] = '2027-01-15';
      final paths = parsePathCatalog(json).value!.paths;
      final pack = paths.firstWhere((p) => p.from != null);
      expect(pack.outOn(DateTime(2027, 1, 14, 23, 59)), isFalse);
      expect(pack.outOn(DateTime(2027, 1, 15)), isTrue);
      expect(pack.outOn(DateTime(2027, 3)), isTrue);
      expect(
        paths.firstWhere((p) => p.from == null).outOn(DateTime(2000)),
        isTrue,
      );
      expect(pack.toJson()['from'], '2027-01-15');

      for (final bad in ['15.01.2027', '2027-02-30', '2027-1-5']) {
        pathAt(json, 1)['from'] = bad;
        expect(
          parsePathCatalog(json).errors.single.path,
          'paths[1].from',
          reason: bad,
        );
      }
    });
  });
}
