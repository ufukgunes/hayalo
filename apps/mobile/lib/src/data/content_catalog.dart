import 'package:flutter/services.dart';
import 'package:lesson_core/lesson_render.dart';

/// Asset key prefix of the bundled `content/` package.
const String kContentRoot = 'packages/kalemo_content/';

/// Every lesson the app can show, loaded once at startup.
///
/// Lessons that are missing, invalid or from a newer schema are left out
/// (hidden), never a crash: SPEC §4.
class ContentCatalog {
  ContentCatalog({
    required List<LearningPath> paths,
    required Map<String, Lesson> lessons,
    this.root = kContentRoot,
  }) : _lessons = lessons,
       paths = [
         for (final p in paths)
           LearningPath(
             id: p.id,
             order: p.order,
             title: p.title,
             scene: p.scene,
             lessons: [
               for (final id in p.lessons)
                 if (lessons.containsKey(id)) id,
             ],
           ),
       ];

  /// Builds a catalog from JSON sources (`lessonSources` keyed by lesson id).
  factory ContentCatalog.fromSources(
    String pathsSource,
    Map<String, String> lessonSources, {
    String root = kContentRoot,
  }) {
    final catalog = decodePathCatalog(pathsSource).value;
    final lessons = <String, Lesson>{};
    for (final path in catalog?.paths ?? const <LearningPath>[]) {
      for (final id in path.lessons) {
        final source = lessonSources[id];
        if (source == null) continue;
        final lesson = decodeLesson(source).value;
        if (lesson != null && lesson.id == id) lessons[id] = lesson;
      }
    }
    return ContentCatalog(
      paths: catalog?.paths ?? const [],
      lessons: lessons,
      root: root,
    );
  }

  static Future<ContentCatalog> load(
    AssetBundle bundle, {
    String root = kContentRoot,
  }) async {
    final pathsSource = await _tryLoad(bundle, '${root}paths.json');
    if (pathsSource == null) {
      return ContentCatalog(paths: const [], lessons: const {}, root: root);
    }
    final sources = <String, String>{};
    for (final path
        in decodePathCatalog(pathsSource).value?.paths ??
            const <LearningPath>[]) {
      for (final id in path.lessons) {
        final source = await _tryLoad(
          bundle,
          '$root${lessonDir(id)}/lesson.json',
        );
        if (source != null) sources[id] = source;
      }
    }
    return ContentCatalog.fromSources(pathsSource, sources, root: root);
  }

  static Future<String?> _tryLoad(AssetBundle bundle, String key) async {
    try {
      return await bundle.loadString(key);
    } on Object {
      return null;
    }
  }

  /// `sea.fish_01` → `lessons/sea/fish_01`.
  static String lessonDir(String lessonId) =>
      'lessons/${lessonId.replaceFirst('.', '/')}';

  final String root;

  /// Sorted by order; each lists only the lessons that loaded.
  final List<LearningPath> paths;
  final Map<String, Lesson> _lessons;
  final Map<String, LessonGeometry> _geometry = {};

  Lesson? lesson(String id) => _lessons[id];

  List<Lesson> lessonsOf(LearningPath path) => [
    for (final id in path.lessons) _lessons[id]!,
  ];

  /// Cached stroke geometry; `null` for an unknown lesson.
  LessonGeometry? geometry(String lessonId) {
    final lesson = _lessons[lessonId];
    if (lesson == null) return null;
    return _geometry[lessonId] ??= LessonGeometry(lesson);
  }

  /// Asset key of a file inside the lesson folder (e.g. a narration clip).
  String assetKey(String lessonId, String relative) =>
      '$root${lessonDir(lessonId)}/$relative';

  /// The lesson to start with: the first lesson of the first path the child is
  /// interested in, else of the first path that has any.
  String? firstLessonFor(List<String> interests) {
    final preferred = paths.where(
      (p) => interests.contains(p.id) && p.lessons.isNotEmpty,
    );
    final any = paths.where((p) => p.lessons.isNotEmpty);
    final path = preferred.isNotEmpty
        ? preferred.first
        : (any.isNotEmpty ? any.first : null);
    return path?.lessons.first;
  }
}
