// Regenerates `template` (silhouette + bbox) in every lesson under
// `content/lessons`, e.g. after hand-editing strokes.
//
// Run from the repo root with Flutter's Dart:
//   dart run packages/lesson_core/tool/rebuild_templates.dart
import 'dart:io';

import 'package:lesson_core/lesson_core.dart';

void main(List<String> args) {
  final root = Directory(args.isEmpty ? 'content/lessons' : args.first);
  final files = root
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.uri.pathSegments.last == 'lesson.json');
  for (final file in files) {
    final result = decodeLesson(file.readAsStringSync());
    final lesson = result.value;
    if (lesson == null) {
      stderr.writeln('SKIP ${file.path}: ${result.issues.join('; ')}');
      exitCode = 1;
      continue;
    }
    final template = buildTemplate(lesson.steps);
    final json = lesson.toJson()..['template'] = template.toJson();
    file.writeAsStringSync(encodeContentJson(json));
    stdout.writeln(
      '${lesson.id}: bbox ${template.bbox.toJson()}, '
      '${template.silhouette.map((p) => p.length).toList()} points',
    );
  }
}
