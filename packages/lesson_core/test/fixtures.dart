import 'dart:convert';

/// Minimal valid lesson JSON; tests mutate copies of it. Round-tripped
/// through JSON so collections are mutable and loosely typed like real input.
Map<String, Object?> validLessonJson() =>
    jsonDecode(jsonEncode(_lesson)) as Map<String, Object?>;

const Map<String, Object?> _lesson = {
  'schema': 1,
  'id': 'sea.test_01',
  'path': 'sea',
  'order': 1,
  'difficulty': 2,
  'ageMin': 6,
  'free': false,
  'title': {'tr': 'Test', 'en': 'Test'},
  'skills': ['line'],
  'steps': [
    {
      'id': 's1',
      'instruction': {'tr': 'Bir çizgi çiz.', 'en': 'Draw a line.'},
      'audio': {'tr': 'audio/tr/s1.m4a'},
      'strokes': [
        {
          'points': [
            [100, 100],
            [900, 900],
          ],
          'width': 8,
          'tool': 'pencil',
        },
      ],
      'durationMs': 1000,
    },
    {
      'id': 's2',
      'instruction': {'tr': 'Bir nokta koy.', 'en': 'Add a dot.'},
      'strokes': [
        {
          'points': [
            [500, 200],
          ],
          'width': 12.5,
        },
      ],
      'durationMs': 500,
    },
  ],
  'template': {
    'silhouette': [
      [
        [100, 100],
        [900, 100],
        [900, 900],
      ],
    ],
    'bbox': [100, 100, 900, 900],
  },
  'animation': 'anim.json',
};

Map<String, Object?> step(Map<String, Object?> lesson, int i) =>
    (lesson['steps']! as List<Object?>)[i]! as Map<String, Object?>;

Map<String, Object?> stroke(
  Map<String, Object?> lesson,
  int stepIndex,
  int strokeIndex,
) =>
    (step(lesson, stepIndex)['strokes']! as List<Object?>)[strokeIndex]!
        as Map<String, Object?>;
