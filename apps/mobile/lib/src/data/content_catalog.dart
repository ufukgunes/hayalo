import 'package:flutter/services.dart';
import 'package:lesson_core/lesson_render.dart';

/// Asset key prefix of the bundled `content/` package.
const String kContentRoot = 'packages/hayalo_content/';

/// SPEC §5 step 10: any drawing comes alive, with or without a lesson.
const AnimSpec kFreeDrawingAnim = AnimSpec(
  preset: AnimPreset.wiggle,
  scene: 'room',
);

/// Every lesson the app can show, loaded once at startup.
///
/// Lessons that are missing, invalid or from a newer schema are left out
/// (hidden), never a crash: SPEC §4. So is a monthly pack before its day
/// ([LearningPath.from], checked against [today], by default the device's
/// date at startup): to the rest of the app it is not there yet.
class ContentCatalog {
  factory ContentCatalog({
    required List<LearningPath> paths,
    required Map<String, Lesson> lessons,
    Map<String, AnimSpec> anims = const {},
    String root = kContentRoot,
    DateTime? today,
  }) {
    final day = today ?? DateTime.now();
    final out = [
      for (final p in paths)
        if (p.outOn(day))
          LearningPath(
            id: p.id,
            order: p.order,
            title: p.title,
            scene: p.scene,
            locales: p.locales,
            from: p.from,
            lessons: [
              for (final id in p.lessons)
                if (lessons.containsKey(id)) id,
            ],
          ),
    ];
    final shown = {for (final p in out) ...p.lessons};
    return ContentCatalog._(
      out,
      {
        for (final e in lessons.entries)
          if (shown.contains(e.key)) e.key: e.value,
      },
      anims,
      root,
    );
  }

  ContentCatalog._(this.paths, this._lessons, this._anims, this.root);

  /// Builds a catalog from JSON sources (`lessonSources` keyed by lesson id).
  factory ContentCatalog.fromSources(
    String pathsSource,
    Map<String, String> lessonSources, {
    Map<String, String> animSources = const {},
    String root = kContentRoot,
    DateTime? today,
  }) {
    final catalog = decodePathCatalog(pathsSource).value;
    final lessons = <String, Lesson>{};
    final anims = <String, AnimSpec>{};
    for (final path in catalog?.paths ?? const <LearningPath>[]) {
      for (final id in path.lessons) {
        final source = lessonSources[id];
        if (source == null) continue;
        final lesson = decodeLesson(source).value;
        if (lesson == null || lesson.id != id) continue;
        lessons[id] = lesson;
        final animSource = animSources[id];
        final anim = animSource == null
            ? null
            : decodeAnimSpec(animSource).value;
        if (anim != null) anims[id] = anim;
      }
    }
    return ContentCatalog(
      paths: catalog?.paths ?? const [],
      lessons: lessons,
      anims: anims,
      root: root,
      today: today,
    );
  }

  static Future<ContentCatalog> load(
    AssetBundle bundle, {
    String root = kContentRoot,
    DateTime? today,
  }) async {
    final pathsSource = await _tryLoad(bundle, '${root}paths.json');
    if (pathsSource == null) {
      return ContentCatalog(paths: const [], lessons: const {}, root: root);
    }
    final sources = <String, String>{};
    final animSources = <String, String>{};
    for (final path
        in decodePathCatalog(pathsSource).value?.paths ??
            const <LearningPath>[]) {
      for (final id in path.lessons) {
        final source = await _tryLoad(
          bundle,
          '$root${lessonDir(id)}/lesson.json',
        );
        if (source == null) continue;
        sources[id] = source;
        final anim = await _tryLoad(bundle, '$root${lessonDir(id)}/anim.json');
        if (anim != null) animSources[id] = anim;
      }
    }
    return ContentCatalog.fromSources(
      pathsSource,
      sources,
      animSources: animSources,
      root: root,
      today: today,
    );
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

  /// The paths a child using the app in [lang] sees: every path but the
  /// culture paths of other languages.
  List<LearningPath> pathsFor(String? lang) => [
    for (final p in paths)
      if (p.shownIn(lang)) p,
  ];
  final Map<String, Lesson> _lessons;
  final Map<String, AnimSpec> _anims;
  final Map<String, LessonGeometry> _geometry = {};

  Lesson? lesson(String id) => _lessons[id];

  List<Lesson> lessonsOf(LearningPath path) => [
    for (final id in path.lessons) _lessons[id]!,
  ];

  /// How drawings come alive: the lesson's `anim.json`, or a jelly wiggle
  /// for free drawings and lessons without (valid) animation data.
  AnimSpec animFor(String? lessonId) => _anims[lessonId] ?? kFreeDrawingAnim;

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
