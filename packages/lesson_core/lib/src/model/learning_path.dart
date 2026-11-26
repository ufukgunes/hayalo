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
  });

  final String id;
  final int order;
  final LocalizedText title;

  /// Lesson ids in play order.
  final List<String> lessons;

  /// Default "My World" scene for this path.
  final String? scene;

  Map<String, Object?> toJson() => {
    'id': id,
    'order': order,
    'title': title.toJson(),
    if (scene != null) 'scene': scene,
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
