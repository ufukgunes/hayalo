import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_core.dart';

/// Validates every file under the repo's `content/` folder, so broken lesson
/// JSON can never be merged.
void main() {
  final contentDir = Directory('../../content');
  final lessonsDir = Directory('${contentDir.path}/lessons');

  final lessonFiles = lessonsDir.existsSync()
      ? (lessonsDir
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.uri.pathSegments.last == 'lesson.json')
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path)))
      : <File>[];

  // Parse once up front; individual tests below only assert.
  final parsed = {
    for (final f in lessonFiles) f: decodeLesson(f.readAsStringSync()),
  };
  final lessonsById = {
    for (final r in parsed.values)
      if (r.value != null) r.value!.id: r.value!,
  };

  test('content folder has lessons', () {
    expect(
      lessonFiles,
      isNotEmpty,
      reason: 'no lesson.json under ${lessonsDir.absolute.path}',
    );
  });

  for (final MapEntry(key: file, value: r) in parsed.entries) {
    final folder = file.parent;
    final rel = folder.path
        .substring(lessonsDir.path.length + 1)
        .replaceAll(r'\', '/');

    test('lesson $rel', () {
      expect(r.errors, isEmpty, reason: r.issues.join('\n'));
      expect(r.unsupportedSchema, isFalse);
      final lesson = r.value!;

      // Folder layout: lessons/<path>/<name>/ with id "<path>.<name>".
      expect(
        rel,
        '${lesson.path}/${lesson.id.substring(lesson.path.length + 1)}',
      );

      for (final s in lesson.steps) {
        for (final audio in s.audio.values) {
          expect(
            File('${folder.path}/$audio').existsSync(),
            isTrue,
            reason: 'missing $audio',
          );
        }
      }

      final anim = lesson.animation;
      if (anim != null) {
        final animFile = File('${folder.path}/$anim');
        expect(animFile.existsSync(), isTrue, reason: 'missing $anim');
        final ar = decodeAnimSpec(animFile.readAsStringSync());
        expect(ar.errors, isEmpty, reason: ar.issues.join('\n'));
      }
    });
  }

  test('paths.json references existing lessons in order', () {
    final r = decodePathCatalog(
      File('${contentDir.path}/paths.json').readAsStringSync(),
    );
    expect(r.errors, isEmpty, reason: r.issues.join('\n'));
    final listed = <String>{};
    for (final path in r.value!.paths) {
      expect(path.lessons, isNotEmpty, reason: 'path ${path.id} is empty');
      for (final (i, id) in path.lessons.indexed) {
        final lesson = lessonsById[id];
        expect(
          lesson,
          isNotNull,
          reason: '$id listed in paths.json but not found',
        );
        expect(lesson!.path, path.id);
        expect(
          lesson.order,
          i + 1,
          reason: '$id order must match its position',
        );
        listed.add(id);
      }
      expect(
        lessonsById[path.lessons.first]!.free,
        isTrue,
        reason: 'first lesson of ${path.id} must be free',
      );
    }
    expect(
      lessonsById.keys.toSet().difference(listed),
      isEmpty,
      reason: 'lessons missing from paths.json',
    );
  });
}
