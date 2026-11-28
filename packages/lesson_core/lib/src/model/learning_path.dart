import 'localized_text.dart';

/// Schema version of `content/paths.json`.
const int kPathsSchemaVersion = 1;

/// A themed sequence of lessons (e.g. "Sea"), shown as an island on the map.
class LearningPath {
  const LearningPath({
    required this.id,
    required this.order,
    required this.title,
    required this.lessons,
    this.scene,
    this.locales = const [],
  });

  final String id;
  final int order;
  final LocalizedText title;

  /// Lesson ids in play order.
  final List<String> lessons;

  /// Default "My World" scene for this path.
  final String? scene;

  /// Languages this path is shown in; empty: every language. A culture path
  /// (simit, tulips, April 23rd) belongs to its own language (SPEC Faz 7).
  final List<String> locales;

  /// Whether a child using the app in [lang] sees this path.
  bool shownIn(String? lang) => locales.isEmpty || locales.contains(lang);

  Map<String, Object?> toJson() => {
    'id': id,
    'order': order,
    'title': title.toJson(),
    if (scene != null) 'scene': scene,
    if (locales.isNotEmpty) 'locales': List.of(locales),
    'lessons': List.of(lessons),
  };
}

class PathCatalog {
  const PathCatalog({required this.paths, this.schema = kPathsSchemaVersion});

  final int schema;

  /// Sorted by [LearningPath.order].
  final List<LearningPath> paths;

  Map<String, Object?> toJson() => {
    'schema': schema,
    'paths': [for (final p in paths) p.toJson()],
  };
}
