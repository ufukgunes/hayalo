import 'package:lesson_core/lesson_core.dart';

import '../data/content_catalog.dart';
import '../data/database.dart';
import 'access.dart';

/// Tiers where the pipeline found a real drawing (not just a photo of
/// something): only these count for tasks, badges and the rating request.
const Set<String> kAliveTiers = {'regions', 'wholeBody'};

bool cameAlive(Artwork artwork) => kAliveTiers.contains(artwork.animTier);

/// The completion check of a daily task: a drawing photographed that day,
/// of the task's lesson (or of the child's own when there is none), that
/// really came alive. Tapping "I'm done" alone never completes it.
bool questDoneBy(DailyQuest quest, Artwork artwork) =>
    dateKey(artwork.createdAt) == quest.day &&
    cameAlive(artwork) &&
    artwork.lessonId == quest.lessonId;

int _hash(String text) {
  var hash = 0;
  for (final c in text.codeUnits) {
    hash = (hash * 31 + c) & 0x7fffffff;
  }
  return hash;
}

/// The lesson for [profileId]'s task on [day], or `null` for a drawing of
/// the child's own. Every third day or so is a free drawing; otherwise the
/// next lesson to learn, or (on some days, or when every open lesson is
/// done) one already learned, to draw again. [open] says whether the child
/// may draw a lesson now (unlocked and not behind the paywall).
String? pickQuestLesson({
  required ContentCatalog content,
  required List<LearningPath> paths,
  required int profileId,
  required String day,
  required bool Function(Lesson lesson) open,
  required Set<String> done,
}) {
  final seed = _hash('$day/$profileId');
  if (seed % 3 == 0) return null;
  final next = <String>[];
  final again = <String>[];
  for (final path in paths) {
    for (final lesson in content.lessonsOf(path)) {
      if (!open(lesson)) continue;
      (done.contains(lesson.id) ? again : next).add(lesson.id);
    }
  }
  final wantAgain = seed % 3 == 2;
  if (wantAgain && again.isNotEmpty) return again[seed % again.length];
  if (next.isNotEmpty) return next.first;
  if (again.isNotEmpty) return again[seed % again.length];
  return null;
}

/// Days in a row, up to [today], with the task done. A task not yet done
/// today does not break the run.
int questStreak(Map<String, DailyQuest> quests, DateTime today) {
  var day = DateTime(today.year, today.month, today.day);
  if (quests[dateKey(day)]?.artworkId == null) {
    day = day.subtract(const Duration(days: 1));
  }
  var streak = 0;
  while (quests[dateKey(day)]?.artworkId != null) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}

/// Every badge a child using the app in [lang] can earn, in the order the
/// badge shelf shows them.
List<String> allBadges(ContentCatalog content, String? lang) => [
  'first_drawing',
  'drawings_5',
  'drawings_20',
  'own_3',
  'quests_3',
  'quests_10',
  'world_10',
  for (final path in content.pathsFor(lang)) 'path_${path.id}',
];

/// The badges the child's data has earned so far.
Set<String> earnedBadges({
  required ContentCatalog content,
  required List<Artwork> artworks,
  required Map<String, DailyQuest> quests,
  required Map<String, LessonProgress> progress,
  required int worldItems,
}) {
  final alive = artworks.where(cameAlive).toList();
  final own = alive.where((a) => a.lessonId == null).length;
  final tasks = quests.values.where((q) => q.artworkId != null).length;
  return {
    if (alive.isNotEmpty) 'first_drawing',
    if (alive.length >= 5) 'drawings_5',
    if (alive.length >= 20) 'drawings_20',
    if (own >= 3) 'own_3',
    if (tasks >= 3) 'quests_3',
    if (tasks >= 10) 'quests_10',
    if (worldItems >= 10) 'world_10',
    for (final path in content.paths)
      if (path.lessons.isNotEmpty &&
          path.lessons.every((id) => progress[id]?.status == LessonStatus.done))
        'path_${path.id}',
  };
}
