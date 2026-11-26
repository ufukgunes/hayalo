import 'dart:convert';

final RegExp _pointPair = RegExp(
  r'\[\s+(-?\d+(?:\.\d+)?),\s+(-?\d+(?:\.\d+)?)\s+\]',
);

/// Encodes content (lesson.json, anim.json, paths.json) the way the repo
/// stores it: two-space indent, `[x, y]` point pairs kept on one line so
/// diffs of hand-edited strokes stay readable. Ends with a newline.
String encodeContentJson(Object? json) {
  final pretty = const JsonEncoder.withIndent('  ').convert(json);
  return '${pretty.replaceAllMapped(_pointPair, (m) => '[${m[1]}, ${m[2]}]')}\n';
}
