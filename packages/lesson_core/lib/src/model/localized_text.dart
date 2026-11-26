/// Locales every lesson must provide at launch.
const List<String> kLaunchLocales = ['tr', 'en'];

/// Locale used when the requested one is missing.
const String kFallbackLocale = 'en';

/// A user-facing string keyed by language code, e.g. `{"tr": "Balık", "en": "Fish"}`.
class LocalizedText {
  const LocalizedText(this.values);

  final Map<String, String> values;

  /// Text for [locale], falling back to [fallback], then to any available
  /// value, then to an empty string. Never throws: a missing translation must
  /// not break the child-facing UI.
  String resolve(String locale, {String fallback = kFallbackLocale}) {
    final direct = values[locale];
    if (direct != null && direct.trim().isNotEmpty) return direct;
    final fb = values[fallback];
    if (fb != null && fb.trim().isNotEmpty) return fb;
    for (final v in values.values) {
      if (v.trim().isNotEmpty) return v;
    }
    return '';
  }

  /// Locales from [required] that are absent or blank.
  List<String> missing(Iterable<String> required) => [
    for (final l in required)
      if ((values[l] ?? '').trim().isEmpty) l,
  ];

  Map<String, String> toJson() => Map.of(values);

  @override
  bool operator ==(Object other) {
    if (other is! LocalizedText || other.values.length != values.length) {
      return false;
    }
    for (final e in values.entries) {
      if (other.values[e.key] != e.value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAllUnordered(
    values.entries.map((e) => Object.hash(e.key, e.value)),
  );

  @override
  String toString() => 'LocalizedText($values)';
}
