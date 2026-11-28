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

  /// The paywall after the first finished drawing has been offered once.
  BoolColumn get paywallShown => boolean().withDefault(const Constant(false))();

  /// A parent has been asked once to rate the app (SPEC §11).
  BoolColumn get reviewAsked => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A drawing placed in "My World" (SPEC §6.7). Position is a fraction of
/// the scene, so it survives any screen size.
class WorldItems extends Table {
  IntColumn get artworkId =>
      integer().references(Artworks, #id, onDelete: KeyAction.cascade)();
  TextColumn get sceneId => text()();
  RealColumn get x => real()();
  RealColumn get y => real()();
  RealColumn get scale => real().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {artworkId};
}

/// Daily summary for the parent panel (SPEC §7).
@DataClassName('ParentStat')
class ParentStats extends Table {
  IntColumn get profileId =>
      integer().references(ChildProfiles, #id, onDelete: KeyAction.cascade)();

  /// Local date, `yyyy-mm-dd`.
  TextColumn get date => text()();

  /// Time spent drawing along (player and trace mode).
  IntColumn get seconds => integer().withDefault(const Constant(0))();
  IntColumn get lessonsDone => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {profileId, date};
}

/// What the store last confirmed (SPEC §8). The store stays the authority;
/// this is the offline cache.
class Entitlements extends Table {
  TextColumn get productId => text()();

  /// `active` or `expired`.
  TextColumn get state => text()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  DateTimeColumn get lastVerifiedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {productId};
}

/// The lesson given away in an ISO week (`2026-W48`), fixed once chosen.
@DataClassName('FreeLessonGrant')
class FreeLessonGrants extends Table {
  TextColumn get weekKey => text()();
  TextColumn get lessonId => text()();

  @override
  Set<Column<Object>> get primaryKey => {weekKey};
}

/// The day's drawing task of a child (SPEC Faz 7), fixed once picked.
@DataClassName('DailyQuest')
class DailyQuests extends Table {
  IntColumn get profileId =>
      integer().references(ChildProfiles, #id, onDelete: KeyAction.cascade)();

  /// Local date, `yyyy-mm-dd`.
  TextColumn get day => text()();

  /// The lesson to draw; `null`: a drawing of the child's own.
  TextColumn get lessonId => text().nullable()();

  /// The drawing that came alive and so completed the task.
  IntColumn get artworkId => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, day};
}

/// A badge a child has earned, and the drawing that earned it.
@DataClassName('EarnedBadge')
class EarnedBadges extends Table {
  IntColumn get profileId =>
      integer().references(ChildProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get badgeId => text()();
  IntColumn get artworkId => integer().nullable()();
  DateTimeColumn get earnedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, badgeId};
}

@DriftDatabase(
  tables: [
    ChildProfiles,
    LessonProgressEntries,
    Artworks,
    AppSettingsEntries,
    WorldItems,
    ParentStats,
    Entitlements,
    FreeLessonGrants,
    DailyQuests,
    EarnedBadges,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(artworks, artworks.animTier);
        await m.addColumn(artworks, artworks.toTemplate);
      }
      if (from < 3) {
        await m.addColumn(appSettingsEntries, appSettingsEntries.paywallShown);
        await m.createTable(worldItems);
        await m.createTable(parentStats);
        await m.createTable(entitlements);
        await m.createTable(freeLessonGrants);
      }
      if (from < 4) {
        await m.addColumn(appSettingsEntries, appSettingsEntries.reviewAsked);
      }
      if (from < 5) {
        await m.createTable(dailyQuests);
        await m.createTable(earnedBadges);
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

  /// World placements of [profileId]'s drawings, by artwork id.
  Future<Map<int, WorldItem>> loadWorld(int profileId) async {
    final query = select(worldItems).join([
      innerJoin(artworks, artworks.id.equalsExp(worldItems.artworkId)),
    ])..where(artworks.profileId.equals(profileId));
    final rows = await query.get();
    return {
      for (final r in rows)
        r.readTable(worldItems).artworkId: r.readTable(worldItems),
    };
  }

  /// Daily stats of [profileId] from [fromDate] (`yyyy-mm-dd`) on.
  Future<List<ParentStat>> loadStats(int profileId, String fromDate) =>
      (select(parentStats)..where(
            (s) =>
                s.profileId.equals(profileId) &
                s.date.isBiggerOrEqualValue(fromDate),
          ))
          .get();

  Future<List<Entitlement>> loadEntitlements() => select(entitlements).get();

  /// Newest first.
  Future<List<Artwork>> loadArtworks(int profileId) =>
      (select(artworks)
            ..where((a) => a.profileId.equals(profileId))
            ..orderBy([
              (a) => OrderingTerm.desc(a.createdAt),
              (a) => OrderingTerm.desc(a.id),
            ]))
          .get();

  /// [profileId]'s daily tasks, by day.
  Future<Map<String, DailyQuest>> loadQuests(int profileId) async {
    final rows = await (select(
      dailyQuests,
    )..where((q) => q.profileId.equals(profileId))).get();
    return {for (final r in rows) r.day: r};
  }

  /// [profileId]'s badges, by badge id.
  Future<Map<String, EarnedBadge>> loadBadges(int profileId) async {
    final rows = await (select(
      earnedBadges,
    )..where((b) => b.profileId.equals(profileId))).get();
    return {for (final r in rows) r.badgeId: r};
  }
}
