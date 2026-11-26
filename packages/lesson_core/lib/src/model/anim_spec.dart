import 'geometry.dart';

/// Animation file schema version this build understands.
const int kAnimSchemaVersion = 1;

/// How a finished drawing comes to life. No rig is needed for any preset.
enum AnimPreset {
  swim,
  hop,
  walk,
  fly,
  wiggle,
  spin,

  /// Fallback: drawing stays still with a gentle sway + sparkle. Used when
  /// photo alignment fails or the preset is unknown.
  sticker;

  static AnimPreset? tryParse(String value) {
    for (final p in values) {
      if (p.name == value) return p;
    }
    return null;
  }
}

/// Motion applied to a single region around its pivot.
enum RegionMotion {
  /// Rotational back-and-forth (tails, wings).
  flap,

  /// Pendulum swing (legs).
  swing,

  /// Small up-down offset.
  bob;

  static RegionMotion? tryParse(String value) {
    for (final m in values) {
      if (m.name == value) return m;
    }
    return null;
  }
}

class AnimRegion {
  const AnimRegion({
    required this.id,
    required this.polygon,
    required this.motion,
    this.pivot,
  });

  final String id;
  final List<LessonPoint> polygon;
  final RegionMotion motion;
  final LessonPoint? pivot;

  Map<String, Object?> toJson() => {
    'id': id,
    'polygon': [for (final p in polygon) p.toJson()],
    'motion': motion.name,
    if (pivot != null) 'pivot': pivot!.toJson(),
  };
}

class AnimParams {
  const AnimParams({this.amplitude = 0.08, this.speed = 1.0});

  /// Deformation strength as a fraction of the drawing size.
  final double amplitude;

  /// Playback speed multiplier.
  final double speed;

  Map<String, Object?> toJson() => {'amplitude': amplitude, 'speed': speed};
}

class AnimSpec {
  const AnimSpec({
    required this.preset,
    required this.scene,
    this.regions = const [],
    this.params = const AnimParams(),
    this.schema = kAnimSchemaVersion,
  });

  /// The always-safe fallback animation.
  static const AnimSpec stickerFallback = AnimSpec(
    preset: AnimPreset.sticker,
    scene: 'room',
  );

  final int schema;
  final AnimPreset preset;
  final List<AnimRegion> regions;
  final AnimParams params;

  /// Scene in "My World" this character lives in (ocean, forest, sky, room).
  final String scene;

  Map<String, Object?> toJson() => {
    'schema': schema,
    'preset': preset.name,
    'regions': [for (final r in regions) r.toJson()],
    'params': params.toJson(),
    'scene': scene,
  };
}
