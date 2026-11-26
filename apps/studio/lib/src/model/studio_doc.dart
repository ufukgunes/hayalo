import 'package:lesson_core/lesson_core.dart';

/// One editable step. Immutable: edits create a copy, which makes undo a
/// simple stack of documents.
class StudioStep {
  const StudioStep({
    required this.id,
    this.mode = StepMode.draw,
    this.instruction = const {},
    this.audio = const {},
    this.strokes = const [],
    this.durationMs = 2000,
  });

  factory StudioStep.fromLesson(LessonStep s) => StudioStep(
    id: s.id,
    mode: s.mode,
    instruction: s.instruction.values,
    audio: s.audio,
    strokes: s.strokes,
    durationMs: s.durationMs,
  );

  final String id;
  final StepMode mode;

  /// Locale → instruction text.
  final Map<String, String> instruction;

  /// Locale → audio path relative to the lesson folder.
  final Map<String, String> audio;
  final List<Stroke> strokes;
  final int durationMs;

  StudioStep copyWith({
    StepMode? mode,
    Map<String, String>? instruction,
    Map<String, String>? audio,
    List<Stroke>? strokes,
    int? durationMs,
  }) => StudioStep(
    id: id,
    mode: mode ?? this.mode,
    instruction: instruction ?? this.instruction,
    audio: audio ?? this.audio,
    strokes: strokes ?? this.strokes,
    durationMs: durationMs ?? this.durationMs,
  );

  LessonStep toLessonStep() => LessonStep(
    id: id,
    mode: mode,
    instruction: LocalizedText({
      for (final e in instruction.entries)
        if (e.value.trim().isNotEmpty) e.key: e.value.trim(),
    }),
    audio: audio,
    strokes: mode == StepMode.draw ? strokes : const [],
    durationMs: durationMs,
  );
}

/// The whole lesson being authored: `lesson.json` + `anim.json`.
class StudioDoc {
  const StudioDoc({
    this.path = 'sea',
    this.name = 'new_01',
    this.order = 1,
    this.difficulty = 1,
    this.ageMin = 6,
    this.free = false,
    this.season,
    this.title = const {},
    this.skills = const [],
    this.steps = const [StudioStep(id: 's1')],
    this.preset = AnimPreset.wiggle,
    this.scene = 'room',
    this.amplitude = 0.08,
    this.speed = 1.0,
    this.regions = const [],
  });

  factory StudioDoc.fromLesson(Lesson lesson, [AnimSpec? anim]) {
    final dot = lesson.id.indexOf('.');
    return StudioDoc(
      path: lesson.path,
      name: dot < 0 ? lesson.id : lesson.id.substring(dot + 1),
      order: lesson.order,
      difficulty: lesson.difficulty,
      ageMin: lesson.ageMin,
      free: lesson.free,
      season: lesson.season,
      title: lesson.title.values,
      skills: lesson.skills,
      steps: [for (final s in lesson.steps) StudioStep.fromLesson(s)],
      preset: anim?.preset ?? AnimPreset.wiggle,
      scene: anim?.scene ?? 'room',
      amplitude: anim?.params.amplitude ?? 0.08,
      speed: anim?.params.speed ?? 1.0,
      regions: anim?.regions ?? const [],
    );
  }

  final String path;

  /// Lesson name inside its path; the id is `<path>.<name>`.
  final String name;
  final int order;
  final int difficulty;
  final int ageMin;
  final bool free;
  final String? season;
  final Map<String, String> title;
  final List<String> skills;
  final List<StudioStep> steps;

  final AnimPreset preset;
  final String scene;
  final double amplitude;
  final double speed;
  final List<AnimRegion> regions;

  String get id => '$path.$name';

  StudioDoc copyWith({
    String? path,
    String? name,
    int? order,
    int? difficulty,
    int? ageMin,
    bool? free,
    String? Function()? season,
    Map<String, String>? title,
    List<String>? skills,
    List<StudioStep>? steps,
    AnimPreset? preset,
    String? scene,
    double? amplitude,
    double? speed,
    List<AnimRegion>? regions,
  }) => StudioDoc(
    path: path ?? this.path,
    name: name ?? this.name,
    order: order ?? this.order,
    difficulty: difficulty ?? this.difficulty,
    ageMin: ageMin ?? this.ageMin,
    free: free ?? this.free,
    season: season == null ? this.season : season(),
    title: title ?? this.title,
    skills: skills ?? this.skills,
    steps: steps ?? this.steps,
    preset: preset ?? this.preset,
    scene: scene ?? this.scene,
    amplitude: amplitude ?? this.amplitude,
    speed: speed ?? this.speed,
    regions: regions ?? this.regions,
  );

  /// The lesson as it will be exported, with silhouette and bbox generated
  /// from the final drawing.
  Lesson toLesson() {
    final lessonSteps = [for (final s in steps) s.toLessonStep()];
    return Lesson(
      id: id,
      path: path,
      order: order,
      difficulty: difficulty,
      ageMin: ageMin,
      free: free,
      season: (season ?? '').isEmpty ? null : season,
      title: LocalizedText({
        for (final e in title.entries)
          if (e.value.trim().isNotEmpty) e.key: e.value.trim(),
      }),
      skills: skills,
      steps: lessonSteps,
      template: buildTemplate(lessonSteps),
      animation: 'anim.json',
    );
  }

  AnimSpec toAnimSpec() => AnimSpec(
    preset: preset,
    scene: scene,
    regions: regions,
    params: AnimParams(amplitude: amplitude, speed: speed),
  );
}
