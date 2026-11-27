import 'dart:convert';

import 'package:drift/drift.dart';

part 'database.g.dart';

/// Stored progress of one lesson for one profile. `locked` and `available`
/// are derived from the path order (see `lessonStatuses`) and never written.
enum LessonStatus { locked, available, inProgress, done }

/// Stores a list of short strings as a JSON array.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) => [
    for (final v in jsonDecode(fromDb) as List<Object?>) v! as String,
  ];

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

class DoubleListConverter extends TypeConverter<List<double>, String> {
  const DoubleListConverter();

  @override
  List<double> fromSql(String fromDb) => [
    for (final v in jsonDecode(fromDb) as List<Object?>) (v! as num).toDouble(),
  ];

  @override
  String toSql(List<double> value) => jsonEncode(value);
}

class ChildProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get avatarId => text()();
  TextColumn get ageBand => text()();
  TextColumn get interests => text().map(const StringListConverter())();
  BoolColumn get leftHanded => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('LessonProgress')
class LessonProgressEntries extends Table {
  IntColumn get profileId =>
      integer().references(ChildProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get lessonId => text()();
  TextColumn get status => textEnum<LessonStatus>()();
  IntColumn get stepsDone => integer().withDefault(const Constant(0))();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, lessonId};
}

/// A photographed drawing. The texture/mask/score columns are filled by the
/// come-alive pipeline (phase 3); a plain photo leaves them empty.
class Artworks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(ChildProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get lessonId => text().nullable()();

  /// Relative to the photo store root: absolute app paths change on iOS.
  TextColumn get photoPath => text()();
  TextColumn get texturePath => text().nullable()();
  TextColumn get maskPath => text().nullable()();
  RealColumn get alignScore => real().nullable()();
  TextColumn get preset => text().nullable()();

  /// `regions`, `wholeBody` or `sticker` (SPEC §5 step 9).
  TextColumn get animTier => text().nullable()();

  /// Texture pixels → lesson canvas affine (six numbers) for the `regions`
  /// tier.
  TextColumn get toTemplate =>
      text().map(const DoubleListConverter()).nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Single-row table (id is always 0).
@DataClassName('AppSettings')
class AppSettingsEntries extends Table {
  IntColumn get id => integer().withDefault(const Constant(0))();

  /// `null` until the language is chosen in onboarding.
  TextColumn get locale => text().nullable()();
  BoolColumn get soundOn => boolean().withDefault(const Constant(true))();
  BoolColumn get notificationsOn =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get onboardingDone =>
      boolean().withDefault(const Constant(false))();

  /// A parent has passed the gate and read why the camera is needed.
  BoolColumn get cameraExplained =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [ChildProfiles, LessonProgressEntries, Artworks, AppSettingsEntries],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(artworks, artworks.animTier);
        await m.addColumn(artworks, artworks.toTemplate);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<AppSettings> loadSettings() async {
    // The id is written explicitly: as an integer primary key it would
    // otherwise get a fresh rowid (not its default) on every insert.
    await into(appSettingsEntries).insert(
      const AppSettingsEntriesCompanion(id: Value(0)),
      mode: InsertMode.insertOrIgnore,
    );
    return select(appSettingsEntries).getSingle();
  }

  Future<AppSettings> updateSettings(AppSettingsEntriesCompanion change) async {
    await update(appSettingsEntries).write(change);
    return select(appSettingsEntries).getSingle();
  }

  Future<List<ChildProfile>> loadProfiles() => (select(
    childProfiles,
  )..orderBy([(p) => OrderingTerm(expression: p.id)])).get();

  Future<Map<String, LessonProgress>> loadProgress(int profileId) async {
    final rows = await (select(
      lessonProgressEntries,
    )..where((p) => p.profileId.equals(profileId))).get();
    return {for (final r in rows) r.lessonId: r};
  }

  /// Newest first.
  Future<List<Artwork>> loadArtworks(int profileId) =>
      (select(artworks)
            ..where((a) => a.profileId.equals(profileId))
            ..orderBy([
              (a) => OrderingTerm.desc(a.createdAt),
              (a) => OrderingTerm.desc(a.id),
            ]))
          .get();
}
