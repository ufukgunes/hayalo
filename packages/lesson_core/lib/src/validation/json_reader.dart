import '../model/geometry.dart';
import '../model/localized_text.dart';
import 'parse_result.dart';

/// Type-checked JSON access that records issues instead of throwing.
class JsonReader {
  final List<ValidationIssue> issues = [];

  bool get hasErrors => issues.any((i) => i.isError);

  void error(String path, String message) =>
      issues.add(ValidationIssue.error(path, message));
  void warning(String path, String message) =>
      issues.add(ValidationIssue.warning(path, message));

  static String key(String parent, String key) =>
      parent.isEmpty ? key : '$parent.$key';
  static String index(String parent, int i) => '$parent[$i]';

  Map<String, Object?>? object(
    Object? value,
    String path, {
    bool required = true,
  }) {
    if (value == null) {
      if (required) error(path, 'is required');
      return null;
    }
    if (value is Map) {
      if (value.keys.every((k) => k is String)) {
        return value.cast<String, Object?>();
      }
    }
    error(path, 'must be an object');
    return null;
  }

  List<Object?>? list(
    Map<String, Object?> m,
    String k,
    String parent, {
    bool required = true,
  }) => listValue(m[k], key(parent, k), required: required);

  List<Object?>? listValue(Object? value, String path, {bool required = true}) {
    if (value == null) {
      if (required) error(path, 'is required');
      return null;
    }
    if (value is List) return value.cast<Object?>();
    error(path, 'must be an array');
    return null;
  }

  String? string(
    Map<String, Object?> m,
    String k,
    String parent, {
    bool required = true,
    RegExp? pattern,
  }) {
    final path = key(parent, k);
    final v = m[k];
    if (v == null) {
      if (required) error(path, 'is required');
      return null;
    }
    if (v is! String || v.trim().isEmpty) {
      error(path, 'must be a non-empty string');
      return null;
    }
    if (pattern != null && !pattern.hasMatch(v)) {
      error(path, '"$v" must match ${pattern.pattern}');
      return null;
    }
    return v;
  }

  int? integer(
    Map<String, Object?> m,
    String k,
    String parent, {
    bool required = true,
    int? min,
    int? max,
  }) {
    final path = key(parent, k);
    final v = m[k];
    if (v == null) {
      if (required) error(path, 'is required');
      return null;
    }
    if (v is! num || v != v.roundToDouble()) {
      error(path, 'must be an integer');
      return null;
    }
    final i = v.toInt();
    if ((min != null && i < min) || (max != null && i > max)) {
      error(path, '$i must be in ${min ?? '-∞'}..${max ?? '∞'}');
      return null;
    }
    return i;
  }

  double? number(
    Map<String, Object?> m,
    String k,
    String parent, {
    bool required = true,
    double? min,
    double? max,
    bool exclusiveMin = false,
  }) {
    final path = key(parent, k);
    final v = m[k];
    if (v == null) {
      if (required) error(path, 'is required');
      return null;
    }
    if (v is! num || !v.isFinite) {
      error(path, 'must be a number');
      return null;
    }
    final d = v.toDouble();
    final belowMin = min != null && (exclusiveMin ? d <= min : d < min);
    if (belowMin || (max != null && d > max)) {
      error(
        path,
        '$d must be in ${exclusiveMin ? '(' : '['}${min ?? '-∞'}, ${max ?? '∞'}]',
      );
      return null;
    }
    return d;
  }

  bool? boolean(
    Map<String, Object?> m,
    String k,
    String parent, {
    bool required = true,
  }) {
    final path = key(parent, k);
    final v = m[k];
    if (v == null) {
      if (required) error(path, 'is required');
      return null;
    }
    if (v is! bool) {
      error(path, 'must be true or false');
      return null;
    }
    return v;
  }

  /// Reads `[x, y]` on the 0–1000 canvas.
  LessonPoint? point(Object? value, String path) {
    if (value is List && value.length == 2) {
      final x = value[0];
      final y = value[1];
      if (x is num && y is num && x.isFinite && y.isFinite) {
        final p = LessonPoint(x.toDouble(), y.toDouble());
        if (!p.isInCanvas) {
          error(
            path,
            '($x, $y) is outside the 0–${kCanvasSize.toInt()} canvas',
          );
          return null;
        }
        return p;
      }
    }
    error(path, 'must be [x, y]');
    return null;
  }

  List<LessonPoint>? points(
    Object? value,
    String path, {
    required int minLength,
  }) {
    final raw = listValue(value, path);
    if (raw == null) return null;
    if (raw.length < minLength) {
      error(path, 'needs at least $minLength points, has ${raw.length}');
      return null;
    }
    final out = <LessonPoint>[];
    var ok = true;
    for (var i = 0; i < raw.length; i++) {
      final p = point(raw[i], index(path, i));
      if (p == null) {
        ok = false;
      } else {
        out.add(p);
      }
    }
    return ok ? out : null;
  }

  /// Reads `{"tr": "...", "en": "..."}`. Missing [requiredLocales] are warnings
  /// (studio shows them as "missing translations"); no text at all is an error.
  LocalizedText? localized(
    Map<String, Object?> m,
    String k,
    String parent, {
    required List<String> requiredLocales,
  }) {
    final path = key(parent, k);
    final obj = object(m[k], path);
    if (obj == null) return null;
    final values = <String, String>{};
    for (final e in obj.entries) {
      final v = e.value;
      if (v is! String) {
        error(key(path, e.key), 'must be a string');
        continue;
      }
      if (v.trim().isNotEmpty) values[e.key] = v;
    }
    final text = LocalizedText(values);
    if (values.isEmpty) {
      error(path, 'needs text in at least one language');
      return null;
    }
    final missing = text.missing(requiredLocales);
    if (missing.isNotEmpty) {
      warning(path, 'missing translations: ${missing.join(', ')}');
    }
    return text;
  }
}
