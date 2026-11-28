// Lesson translations beyond the launch languages (SPEC Faz 7).
//
// Each language has one file, content/i18n/<lang>.json:
//
//   { "paths":  { "<path id>": "<path title>" },
//     "titles": { "<lesson id>": "<lesson title>" },
//     "texts":  { "<English step text>": "<translated step text>" } }
//
// Step texts are keyed by their English wording, so a sentence used in many
// lessons is translated once, and a step whose English changes in Studio
// shows up as missing instead of keeping a stale translation.
//
// Run from the repo root with Flutter's Dart:
//   dart run packages/lesson_core/tool/translations.dart apply
//       writes every translation into lesson.json and paths.json
//   dart run packages/lesson_core/tool/translations.dart export <lang>
//       adds every English text still missing to content/i18n/<lang>.json
//       (as "") for a translator; existing translations are kept
//   dart run packages/lesson_core/tool/translations.dart missing
//       counts what each language still lacks
import 'dart:convert';
import 'dart:io';

import 'package:lesson_core/lesson_core.dart';

const String _dir = 'content/i18n';

class _Lesson {
  _Lesson(this.file, this.json, this.locales);

  final File file;
  final Map<String, Object?> json;

  /// Languages its path is shown in; empty: all (a culture path has one).
  final List<String> locales;

  bool shownIn(String lang) => locales.isEmpty || locales.contains(lang);

  String get id => json['id']! as String;
  List<Map<String, Object?>> get steps =>
      (json['steps']! as List).cast<Map<String, Object?>>();
}

Map<String, Object?> _read(File f) =>
    jsonDecode(f.readAsStringSync()) as Map<String, Object?>;

/// Every lesson of paths.json, in path order.
List<_Lesson> _lessons(Map<String, Object?> paths) => [
  for (final p in (paths['paths']! as List).cast<Map<String, Object?>>())
    for (final id in (p['lessons']! as List).cast<String>())
      () {
        final dot = id.indexOf('.');
        final file = File(
          'content/lessons/${id.substring(0, dot)}/${id.substring(dot + 1)}'
          '/lesson.json',
        );
        return _Lesson(
          file,
          _read(file),
          ((p['locales'] as List?) ?? const []).cast<String>(),
        );
      }(),
];

Map<String, String> _map(Map<String, Object?> json, String key) =>
    ((json[key] as Map?) ?? const {}).cast<String, String>();

String _en(Map<String, Object?> localized) =>
    (localized['en'] as String?) ?? '';

void main(List<String> args) {
  if (!File('content/paths.json').existsSync()) {
    stderr.writeln('Run from the repo root.');
    exitCode = 2;
    return;
  }
  final pathsFile = File('content/paths.json');
  final paths = _read(pathsFile);
  final lessons = _lessons(paths);
  final files = Directory(_dir).existsSync()
      ? (Directory(_dir).listSync().whereType<File>().toList()
          ..sort((a, b) => a.path.compareTo(b.path)))
      : <File>[];
  String lang(File f) => f.uri.pathSegments.last.split('.').first;

  switch (args.firstOrNull) {
    case 'apply':
      for (final f in files.where((f) => f.path.endsWith('.json'))) {
        final l = lang(f);
        final t = _read(f);
        final pathTitles = _map(t, 'paths');
        final titles = _map(t, 'titles');
        final texts = _map(t, 'texts');
        var missing = 0;
        for (final p
            in (paths['paths']! as List).cast<Map<String, Object?>>()) {
          final title = pathTitles[p['id']];
          if (title != null && title.isNotEmpty) {
            (p['title']! as Map)[l] = title;
          }
        }
        for (final lesson in lessons.where((x) => x.shownIn(l))) {
          final title = titles[lesson.id];
          if (title != null && title.isNotEmpty) {
            (lesson.json['title']! as Map)[l] = title;
          } else {
            missing++;
          }
          for (final step in lesson.steps) {
            final instruction = step['instruction']! as Map<String, Object?>;
            final text = texts[_en(instruction)];
            if (text != null && text.isNotEmpty) {
              instruction[l] = text;
            } else {
              instruction.remove(l);
              missing++;
            }
          }
        }
        stdout.writeln('$l: ${missing == 0 ? 'complete' : '$missing missing'}');
      }
      for (final lesson in lessons) {
        final text = encodeContentJson(lesson.json);
        final check = decodeLesson(text);
        if (check.value == null) {
          stderr.writeln('FAIL ${lesson.id}: ${check.issues.join('; ')}');
          exitCode = 1;
          continue;
        }
        lesson.file.writeAsStringSync(text);
      }
      pathsFile.writeAsStringSync(encodeContentJson(paths));

    case 'export':
      final l = args.length > 1 ? args[1] : null;
      if (l == null || l.isEmpty) {
        stderr.writeln('usage: translations.dart export <lang>');
        exitCode = 2;
        return;
      }
      final file = File('$_dir/$l.json');
      final old = file.existsSync() ? _read(file) : <String, Object?>{};
      final oldPaths = _map(old, 'paths');
      final oldTitles = _map(old, 'titles');
      final oldTexts = _map(old, 'texts');
      final texts = <String, String>{};
      final shown = lessons.where((x) => x.shownIn(l)).toList();
      for (final lesson in shown) {
        for (final step in lesson.steps) {
          final en = _en(step['instruction']! as Map<String, Object?>);
          texts.putIfAbsent(en, () => oldTexts[en] ?? '');
        }
      }
      file
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          '${const JsonEncoder.withIndent('  ').convert({
            'paths': {for (final p in (paths['paths']! as List).cast<Map<String, Object?>>()) p['id']! as String: oldPaths[p['id']] ?? ''},
            'titles': {for (final lesson in shown) lesson.id: oldTitles[lesson.id] ?? ''},
            'texts': texts,
          })}\n',
        );
      stdout.writeln('wrote ${file.path}');

    case 'missing':
      for (final f in files) {
        final t = _read(f);
        final titles = _map(t, 'titles');
        final texts = _map(t, 'texts');
        final shown = lessons.where((x) => x.shownIn(lang(f))).toList();
        final needed = {
          for (final lesson in shown)
            for (final step in lesson.steps)
              _en(step['instruction']! as Map<String, Object?>),
        };
        final noTitle = shown.where((l) => (titles[l.id] ?? '').isEmpty).length;
        final noText = needed.where((e) => (texts[e] ?? '').isEmpty).length;
        stdout.writeln('${lang(f)}: $noTitle titles, $noText texts missing');
      }

    default:
      stderr.writeln(
        'usage: translations.dart apply | export <lang> | missing',
      );
      exitCode = 2;
  }
}
