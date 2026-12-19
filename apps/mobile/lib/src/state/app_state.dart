import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lesson_core/lesson_core.dart';
import 'package:paper_pipeline/paper_pipeline.dart';

import '../data/content_catalog.dart';
import '../data/database.dart';
import '../data/photo_store.dart';
import 'access.dart';
import 'quests.dart';

/// SPEC §6: at most five child profiles.
const int kMaxProfiles = 5;

/// Plays step narration clips.
abstract class Narrator {
  Future<void> play(String assetKey);
  Future<void> stop();
}

class SilentNarrator implements Narrator {
  const SilentNarrator();

  @override
  Future<void> play(String assetKey) async {}

  @override
  Future<void> stop() async {}
}

/// Takes a photo of a drawing; returns JPEG bytes or `null` when cancelled.
typedef PhotoCapture = Future<Uint8List?> Function(BuildContext context);

/// Turns a photo into an animatable drawing (SPEC §5 steps 2–6). Resolves to
/// `null` when the photo could not be processed at all.
typedef DrawingProcessor =
    Future<ProcessedDrawing?> Function(
      Uint8List photo, {
      Lesson? lesson,
      List<double>? paperCorners,
    });

// Provided by `bootstrap` (see bootstrap.dart).
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider is not overridden'),
);
final contentProvider = Provider<ContentCatalog>(
  (ref) => throw UnimplementedError('contentProvider is not overridden'),
);
final photoStoreProvider = Provider<PhotoStore>(
  (ref) => throw UnimplementedError('photoStoreProvider is not overridden'),
);
final initialAppStateProvider = Provider<AppState>(
  (ref) => throw UnimplementedError('initialAppStateProvider not overridden'),
);
final photoCaptureProvider = Provider<PhotoCapture>(
  (ref) => throw UnimplementedError('photoCaptureProvider is not overridden'),
);

final drawingProcessorProvider = Provider<DrawingProcessor>(
  (ref) => throw UnimplementedError('drawingProcessorProvider not overridden'),
);

final narratorProvider = Provider<Narrator>((ref) => const SilentNarrator());
final randomProvider = Provider<Random>((ref) => Random());
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

@immutable
class AppState {
  const AppState({
    required this.settings,
    this.profiles = const [],
    this.activeProfileId,
    this.progress = const {},
    this.artworks = const [],
    this.world = const {},
    this.entitlements = const [],
    this.fullAccess = false,
    this.weeklyFree,
    this.quests = const {},
    this.badges = const {},
  });

  final AppSettings settings;
  final List<ChildProfile> profiles;
  final int? activeProfileId;

  /// Stored progress of the active profile, by lesson id.
  final Map<String, LessonProgress> progress;

  /// Artworks of the active profile, newest first.
  final List<Artwork> artworks;

  /// Which of those live in "My World", by artwork id.
  final Map<int, WorldItem> world;

  /// Store purchases (shared by the family).
  final List<Entitlement> entitlements;

  /// A purchase is in force: every lesson is open.
  final bool fullAccess;

  /// This week's free lesson (SPEC §8).
  final String? weeklyFree;

  /// The active profile's daily tasks, by day (`yyyy-mm-dd`).
  final Map<String, DailyQuest> quests;

  /// The active profile's badges, by badge id.
  final Map<String, EarnedBadge> badges;

  ChildProfile? get activeProfile {
    for (final p in profiles) {
      if (p.id == activeProfileId) return p;
    }
    return null;
  }

  AppState copyWith({
    AppSettings? settings,
    List<ChildProfile>? profiles,
    int? activeProfileId,
    Map<String, LessonProgress>? progress,
    List<Artwork>? artworks,
    Map<int, WorldItem>? world,
    List<Entitlement>? entitlements,
    bool? fullAccess,
    String? weeklyFree,
    Map<String, DailyQuest>? quests,
    Map<String, EarnedBadge>? badges,
  }) => AppState(
    settings: settings ?? this.settings,
    profiles: profiles ?? this.profiles,
    activeProfileId: activeProfileId ?? this.activeProfileId,
    progress: progress ?? this.progress,
    artworks: artworks ?? this.artworks,
    world: world ?? this.world,
    entitlements: entitlements ?? this.entitlements,
    fullAccess: fullAccess ?? this.fullAccess,
    weeklyFree: weeklyFree ?? this.weeklyFree,
    quests: quests ?? this.quests,
    badges: badges ?? this.badges,
  );

  /// Same device-wide data, another (or no) active profile.
  AppState forProfile(
    int? id, {
    Map<String, LessonProgress> progress = const {},
    List<Artwork> artworks = const [],
    Map<int, WorldItem> world = const {},
    Map<String, DailyQuest> quests = const {},
    Map<String, EarnedBadge> badges = const {},
  }) => AppState(
    settings: settings,
    profiles: profiles,
    activeProfileId: id,
    progress: progress,
    artworks: artworks,
    world: world,
    entitlements: entitlements,
    fullAccess: fullAccess,
    weeklyFree: weeklyFree,
    quests: quests,
    badges: badges,
  );
}

/// The free lesson of [today]'s week. Fixed once chosen, so a content update
/// cannot take it away mid-week.
Future<String?> grantWeeklyFree(
  AppDatabase db,
  ContentCatalog content,
  DateTime today,
) async {
  final week = isoWeekKey(today);
  final grant = await (db.select(
    db.freeLessonGrants,
  )..where((g) => g.weekKey.equals(week))).getSingleOrNull();
  if (grant != null) return grant.lessonId;
  final lessonId = pickWeeklyFree(content, week);
  if (lessonId != null) {
    await db
        .into(db.freeLessonGrants)
        .insert(
          FreeLessonGrantsCompanion.insert(weekKey: week, lessonId: lessonId),
          mode: InsertMode.insertOrIgnore,
        );
  }
  return lessonId;
}

/// Loads what the first frame needs. With a single profile it is selected
/// right away; with several the child picks one first.
Future<AppState> loadAppState(
  AppDatabase db, {
  ContentCatalog? content,
  DateTime? now,
}) async {
  final today = now ?? DateTime.now();
  final settings = await db.loadSettings();
  final profiles = await db.loadProfiles();
  final entitlements = await db.loadEntitlements();
  final weeklyFree = content == null
      ? null
      : await grantWeeklyFree(db, content, today);
  final base = AppState(
    settings: settings,
    profiles: profiles,
    entitlements: entitlements,
    fullAccess: hasFullAccess(entitlements, today),
    weeklyFree: weeklyFree,
  );
  if (profiles.length != 1) return base;
  final id = profiles.single.id;
  return base.forProfile(
    id,
    progress: await db.loadProgress(id),
    artworks: await db.loadArtworks(id),
    world: await db.loadWorld(id),
    quests: await db.loadQuests(id),
    badges: await db.loadBadges(id),
  );
}

/// Effective status of every lesson: a path unlocks one lesson at a time;
/// this week's free lesson is open wherever it is.
Map<String, LessonStatus> lessonStatuses(
  ContentCatalog content,
  Map<String, LessonProgress> progress, {
  String? weeklyFree,
}) {
  final out = <String, LessonStatus>{};
  for (final path in content.paths) {
    var previousDone = true;
    for (final id in path.lessons) {
      final stored = progress[id]?.status;
      out[id] = switch (stored) {
        LessonStatus.done => LessonStatus.done,
        LessonStatus.inProgress => LessonStatus.inProgress,
        _ =>
          previousDone || id == weeklyFree
              ? LessonStatus.available
              : LessonStatus.locked,
      };
      previousDone = stored == LessonStatus.done;
    }
  }
  return out;
}

final appProvider = NotifierProvider<AppController, AppState>(
  AppController.new,
);

/// All user data lives in memory for the active profile (it is tiny) and is
/// written through to the database on every change.
class AppController extends Notifier<AppState> {
  @override
  AppState build() => ref.watch(initialAppStateProvider);

  AppDatabase get _db => ref.read(databaseProvider);
  DateTime _now() => ref.read(clockProvider)();

  Future<void> _settings(AppSettingsEntriesCompanion change) async {
    state = state.copyWith(settings: await _db.updateSettings(change));
  }

  Future<void> setLocale(String locale) =>
      _settings(AppSettingsEntriesCompanion(locale: Value(locale)));

  Future<void> setNotificationsOn(bool on) =>
      _settings(AppSettingsEntriesCompanion(notificationsOn: Value(on)));

  Future<void> markPaywallShown() =>
      _settings(const AppSettingsEntriesCompanion(paywallShown: Value(true)));

  Future<void> markReviewAsked() =>
      _settings(const AppSettingsEntriesCompanion(reviewAsked: Value(true)));

  /// Whether [lesson] needs a purchase before it can be opened.
  bool needsPurchase(Lesson lesson) =>
      !state.fullAccess &&
      lesson.id != state.weeklyFree &&
      !isFreeLesson(ref.read(contentProvider), lesson);

  Future<void> setSoundOn(bool on) =>
      _settings(AppSettingsEntriesCompanion(soundOn: Value(on)));

  Future<void> markCameraExplained() => _settings(
    const AppSettingsEntriesCompanion(cameraExplained: Value(true)),
  );

  Future<void> completeOnboarding() =>
      _settings(const AppSettingsEntriesCompanion(onboardingDone: Value(true)));

  /// Creates a profile ([id] null) or updates one, and returns its id.
  /// A new profile becomes the active one.
  Future<int?> saveProfile({
    required String name,
    required String avatarId,
    required String ageBand,
    required bool leftHanded,
    int? id,
    List<String>? interests,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    if (id == null) {
      if (state.profiles.length >= kMaxProfiles) return null;
      final newId = await _db
          .into(_db.childProfiles)
          .insert(
            ChildProfilesCompanion.insert(
              name: trimmed,
              avatarId: avatarId,
              ageBand: ageBand,
              interests: interests ?? const [],
              leftHanded: Value(leftHanded),
              createdAt: _now(),
            ),
          );
      state = state.forProfile(newId);
      state = state.copyWith(profiles: await _db.loadProfiles());
      return newId;
    }
    await (_db.update(_db.childProfiles)..where((p) => p.id.equals(id))).write(
      ChildProfilesCompanion(
        name: Value(trimmed),
        avatarId: Value(avatarId),
        ageBand: Value(ageBand),
        leftHanded: Value(leftHanded),
        interests: interests == null ? const Value.absent() : Value(interests),
      ),
    );
    state = state.copyWith(profiles: await _db.loadProfiles());
    return id;
  }

  /// Deletes a child's profile with everything it made on this device:
  /// progress, drawings (files too), My World and parent stats. With one
  /// profile left it becomes the active one; otherwise the child picks.
  Future<void> deleteProfile(int id) async {
    // Progress, artworks, world items and stats go with it (foreign keys
    // cascade).
    await (_db.delete(_db.childProfiles)..where((p) => p.id.equals(id))).go();
    ref.read(photoStoreProvider).deleteProfile(id);
    final profiles = await _db.loadProfiles();
    final keep = state.activeProfileId != id;
    state = state.forProfile(
      keep ? state.activeProfileId : null,
      progress: keep ? state.progress : const {},
      artworks: keep ? state.artworks : const [],
      world: keep ? state.world : const {},
      quests: keep ? state.quests : const {},
      badges: keep ? state.badges : const {},
    );
    state = state.copyWith(profiles: profiles);
    if (state.activeProfileId == null && profiles.length == 1) {
      await selectProfile(profiles.single.id);
    }
  }

  Future<void> selectProfile(int id) async {
    if (!state.profiles.any((p) => p.id == id)) return;
    state = state.forProfile(
      id,
      progress: await _db.loadProgress(id),
      artworks: await _db.loadArtworks(id),
      world: await _db.loadWorld(id),
      quests: await _db.loadQuests(id),
      badges: await _db.loadBadges(id),
    );
  }

  /// Remembers how far the child got, so the lesson resumes there.
  Future<void> recordStep(String lessonId, int stepsDone) async {
    final profileId = state.activeProfileId;
    if (profileId == null) return;
    final current = state.progress[lessonId];
    if (current?.status == LessonStatus.done) return;
    if (current != null && current.stepsDone == stepsDone) return;
    await _writeProgress(
      LessonProgress(
        profileId: profileId,
        lessonId: lessonId,
        status: LessonStatus.inProgress,
        stepsDone: stepsDone,
      ),
    );
  }

  Future<void> completeLesson(String lessonId, int steps) async {
    final profileId = state.activeProfileId;
    if (profileId == null) return;
    await _addStats(profileId, lessonsDone: 1);
    await _writeProgress(
      LessonProgress(
        profileId: profileId,
        lessonId: lessonId,
        status: LessonStatus.done,
        stepsDone: steps,
        // Keep the first completion date (needed for "then / now" later).
        completedAt: state.progress[lessonId]?.completedAt ?? _now(),
      ),
    );
  }

  Future<void> _writeProgress(LessonProgress row) async {
    await _db.into(_db.lessonProgressEntries).insertOnConflictUpdate(row);
    state = state.copyWith(progress: {...state.progress, row.lessonId: row});
  }

  /// Stores a photographed drawing in the active profile's gallery.
  /// [drawing] is the pipeline result; without it only the photo is kept
  /// and the artwork is shown as a plain picture.
  Future<Artwork?> addPhoto(
    Uint8List bytes, {
    String? lessonId,
    ProcessedDrawing? drawing,
  }) async {
    final profileId = state.activeProfileId;
    if (profileId == null) return null;
    final now = _now();
    final store = ref.read(photoStoreProvider);
    final path = store.save(profileId, bytes, now);
    final spec = ref.read(contentProvider).animFor(lessonId);
    final preset = drawing == null
        ? null
        : drawing.tier == AnimTier.sticker
        ? AnimPreset.sticker
        : spec.preset;
    final id = await _db
        .into(_db.artworks)
        .insert(
          ArtworksCompanion.insert(
            profileId: profileId,
            lessonId: Value(lessonId),
            photoPath: path,
            createdAt: now,
            texturePath: Value(
              drawing == null
                  ? null
                  : store.save(
                      profileId,
                      drawing.texturePng,
                      now,
                      suffix: '_tex.png',
                    ),
            ),
            alignScore: Value(drawing?.alignScore),
            animTier: Value(drawing?.tier.name),
            toTemplate: Value(drawing?.toTemplate),
            preset: Value(preset?.name),
          ),
        );
    final artworks = await _db.loadArtworks(profileId);
    state = state.copyWith(artworks: artworks);
    final artwork = artworks.firstWhere((a) => a.id == id);
    await _afterDrawing(profileId, artwork);
    return artwork;
  }

  /// Deletes one drawing: its row, its place in "My World" (cascades) and
  /// its files. Tasks and badges it earned stay earned.
  Future<void> deleteArtwork(int id) async {
    final artwork = state.artworks.where((a) => a.id == id).firstOrNull;
    if (artwork == null) return;
    await (_db.delete(_db.artworks)..where((a) => a.id.equals(id))).go();
    final store = ref.read(photoStoreProvider);
    for (final path in [artwork.photoPath, artwork.texturePath].nonNulls) {
      store.delete(path);
    }
    state = state.copyWith(
      artworks: [
        for (final a in state.artworks)
          if (a.id != id) a,
      ],
      world: {...state.world}..remove(id),
    );
  }

  /// Back in the app, maybe on another day: that day's task, and that
  /// week's free lesson.
  Future<void> refreshDay() async {
    final weeklyFree = await grantWeeklyFree(
      _db,
      ref.read(contentProvider),
      _now(),
    );
    if (weeklyFree != state.weeklyFree) {
      state = state.copyWith(weeklyFree: weeklyFree);
    }
    await ensureTodayQuest();
  }

  /// Picks today's task for the active profile, once a day (SPEC Faz 7).
  Future<void> ensureTodayQuest() async {
    final profile = state.activeProfile;
    if (profile == null) return;
    final day = dateKey(_now());
    if (state.quests.containsKey(day)) return;
    final content = ref.read(contentProvider);
    final statuses = lessonStatuses(
      content,
      state.progress,
      weeklyFree: state.weeklyFree,
    );
    final shown = content.pathsFor(state.settings.locale);
    final lessonId = pickQuestLesson(
      content: content,
      paths: [
        ...shown.where((p) => profile.interests.contains(p.id)),
        ...shown.where((p) => !profile.interests.contains(p.id)),
      ],
      profileId: profile.id,
      day: day,
      // Never a lesson finished today: "draw it again" means another day.
      open: (l) =>
          statuses[l.id] != LessonStatus.locked &&
          !needsPurchase(l) &&
          !_doneOn(l.id, day),
      done: {
        for (final e in statuses.entries)
          if (e.value == LessonStatus.done) e.key,
      },
    );
    await _db
        .into(_db.dailyQuests)
        .insert(
          DailyQuestsCompanion.insert(
            profileId: profile.id,
            day: day,
            lessonId: Value(lessonId),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    state = state.copyWith(quests: await _db.loadQuests(profile.id));
  }

  bool _doneOn(String lessonId, String day) {
    final at = state.progress[lessonId]?.completedAt;
    return at != null && dateKey(at) == day;
  }

  /// After a drawing is saved: the completion check of today's task, then
  /// any badge it earned (both remember the drawing, so its come-alive
  /// screen can celebrate them).
  Future<void> _afterDrawing(int profileId, Artwork artwork) async {
    final quest = state.quests[dateKey(artwork.createdAt)];
    if (quest != null &&
        quest.artworkId == null &&
        questDoneBy(quest, artwork)) {
      await (_db.update(_db.dailyQuests)..where(
            (q) => q.profileId.equals(profileId) & q.day.equals(quest.day),
          ))
          .write(DailyQuestsCompanion(artworkId: Value(artwork.id)));
      state = state.copyWith(quests: await _db.loadQuests(profileId));
    }
    await _awardBadges(profileId, artworkId: artwork.id);
  }

  Future<void> _awardBadges(int profileId, {int? artworkId}) async {
    final earned = earnedBadges(
      content: ref.read(contentProvider),
      artworks: state.artworks,
      quests: state.quests,
      progress: state.progress,
      worldItems: state.world.length,
    ).difference(state.badges.keys.toSet());
    if (earned.isEmpty) return;
    for (final id in earned) {
      await _db
          .into(_db.earnedBadges)
          .insert(
            EarnedBadgesCompanion.insert(
              profileId: profileId,
              badgeId: id,
              artworkId: Value(artworkId),
              earnedAt: _now(),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
    state = state.copyWith(badges: await _db.loadBadges(profileId));
  }

  /// Adds time spent drawing along to today's parent stats.
  Future<void> addActiveTime(Duration time) async {
    final profileId = state.activeProfileId;
    // Ignore taps in and out; cap a phone left lying on the table.
    if (profileId == null || time.inSeconds < 1) return;
    final seconds = time.inSeconds.clamp(1, const Duration(hours: 1).inSeconds);
    await _addStats(profileId, seconds: seconds);
  }

  Future<void> _addStats(
    int profileId, {
    int seconds = 0,
    int lessonsDone = 0,
  }) => _db
      .into(_db.parentStats)
      .insert(
        ParentStatsCompanion.insert(
          profileId: profileId,
          date: dateKey(_now()),
          seconds: Value(seconds),
          lessonsDone: Value(lessonsDone),
        ),
        onConflict: DoUpdate(
          (old) => ParentStatsCompanion.custom(
            seconds: old.seconds + Variable(seconds),
            lessonsDone: old.lessonsDone + Variable(lessonsDone),
          ),
        ),
      );

  /// Puts an artwork into its scene in "My World" at a free-looking spot;
  /// a drawing already there stays where it is.
  Future<WorldItem?> placeInWorld(int artworkId, String sceneId) async {
    final existing = state.world[artworkId];
    if (existing != null) return existing;
    final random = ref.read(randomProvider);
    final item = WorldItem(
      artworkId: artworkId,
      sceneId: sceneId,
      x: 0.15 + random.nextDouble() * 0.7,
      y: 0.3 + random.nextDouble() * 0.45,
      scale: 1,
    );
    await _db.into(_db.worldItems).insertOnConflictUpdate(item);
    state = state.copyWith(world: {...state.world, artworkId: item});
    final profileId = state.activeProfileId;
    if (profileId != null) await _awardBadges(profileId);
    return item;
  }

  /// Drag in "My World": [x], [y] are fractions of the scene.
  Future<void> moveInWorld(int artworkId, double x, double y) async {
    final item = state.world[artworkId];
    if (item == null) return;
    final moved = item.copyWith(x: x.clamp(0.05, 0.95), y: y.clamp(0.1, 0.9));
    await _db.into(_db.worldItems).insertOnConflictUpdate(moved);
    state = state.copyWith(world: {...state.world, artworkId: moved});
  }

  /// Opens every lesson for [kReviewAccess] when [typed] is the reviewers'
  /// access code. Returns whether it was.
  Future<bool> redeemAccessCode(String typed) async {
    if (!isReviewCode(typed)) return false;
    await setEntitlement(
      kReviewProduct,
      active: true,
      expiresAt: _now().add(kReviewAccess),
    );
    return true;
  }

  /// Stores what the store confirmed (SPEC §8: verified on the device).
  Future<void> setEntitlement(
    String productId, {
    required bool active,
    DateTime? expiresAt,
  }) async {
    final now = _now();
    await _db
        .into(_db.entitlements)
        .insertOnConflictUpdate(
          Entitlement(
            productId: productId,
            state: active ? 'active' : 'expired',
            expiresAt: expiresAt,
            lastVerifiedAt: now,
          ),
        );
    final entitlements = await _db.loadEntitlements();
    state = state.copyWith(
      entitlements: entitlements,
      fullAccess: hasFullAccess(entitlements, now),
    );
  }
}
