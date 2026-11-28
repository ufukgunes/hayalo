import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/content_catalog.dart';
import '../state/access.dart';
import '../state/app_state.dart';
import '../state/quests.dart';
import 'lesson_access.dart';
import 'theme.dart';

/// What a badge looks like: its name, how it is earned, its icon.
({String name, String how, IconData icon}) badgeInfo(
  AppLocalizations l10n,
  ContentCatalog content,
  String lang,
  String id,
) {
  if (id.startsWith('path_')) {
    final path = content.paths
        .where((p) => p.id == id.substring(5))
        .firstOrNull;
    final title = path?.title.resolve(lang) ?? id.substring(5);
    return (
      name: l10n.badgePath(title),
      how: l10n.badgePathHow(title),
      icon: Icons.military_tech_rounded,
    );
  }
  return switch (id) {
    'first_drawing' => (
      name: l10n.badgeFirstDrawing,
      how: l10n.badgeFirstDrawingHow,
      icon: Icons.brush_rounded,
    ),
    'drawings_5' => (
      name: l10n.badgeDrawings5,
      how: l10n.badgeDrawings5How,
      icon: Icons.palette_rounded,
    ),
    'drawings_20' => (
      name: l10n.badgeDrawings20,
      how: l10n.badgeDrawings20How,
      icon: Icons.auto_awesome_rounded,
    ),
    'own_3' => (
      name: l10n.badgeOwn3,
      how: l10n.badgeOwn3How,
      icon: Icons.lightbulb_rounded,
    ),
    'quests_3' => (
      name: l10n.badgeQuests3,
      how: l10n.badgeQuests3How,
      icon: Icons.star_rounded,
    ),
    'quests_10' => (
      name: l10n.badgeQuests10,
      how: l10n.badgeQuests10How,
      icon: Icons.emoji_events_rounded,
    ),
    'world_10' => (
      name: l10n.badgeWorld10,
      how: l10n.badgeWorld10How,
      icon: Icons.public_rounded,
    ),
    _ => (name: id, how: '', icon: Icons.circle_outlined),
  };
}

/// The badge shelf: earned badges in colour with their date, the others as
/// grey shapes that say how to earn them.
class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final app = ref.watch(appProvider);
    final content = ref.watch(contentProvider);
    final date = DateFormat.yMMMd(context.lang);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('badges-close'),
          tooltip: l10n.close,
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(l10n.badgesTitle),
      ),
      body: GridView.extent(
        padding: const EdgeInsets.all(16),
        maxCrossAxisExtent: 180,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.05,
        children: [
          for (final id in allBadges(content, context.lang))
            _BadgeTile(
              key: Key('badge-$id'),
              info: badgeInfo(l10n, content, context.lang, id),
              earned: app.badges[id] == null
                  ? null
                  : date.format(app.badges[id]!.earnedAt),
              lockedText: l10n.badgeLocked,
            ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({
    required this.info,
    required this.earned,
    required this.lockedText,
    super.key,
  });

  final ({String name, String how, IconData icon}) info;

  /// When it was earned, formatted; `null` while not earned.
  final String? earned;
  final String lockedText;

  @override
  Widget build(BuildContext context) {
    final on = earned != null;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: on ? 1 : 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? HayaloColors.pencil : const Color(0xFFE3E6EA),
            ),
            child: Icon(
              info.icon,
              size: 36,
              color: on ? Colors.white : const Color(0xFFB4BAC2),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            info.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: on ? HayaloColors.ink : const Color(0xFF8A939C),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              on ? info.how : lockedText,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (on)
            Text(
              earned!,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: HayaloColors.deepSea),
            ),
        ],
      ),
    );
  }
}

/// Today's task on the map: what to draw, and a tick once a drawing for it
/// came alive.
class QuestCard extends ConsumerWidget {
  const QuestCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final app = ref.watch(appProvider);
    final content = ref.watch(contentProvider);
    final now = ref.watch(clockProvider)();
    final quest = app.quests[dateKey(now)];
    if (quest == null) return const SizedBox.shrink();
    final lesson = quest.lessonId == null
        ? null
        : content.lesson(quest.lessonId!);
    final done = quest.artworkId != null;
    final streak = questStreak(app.quests, now);
    return Container(
      key: const Key('quest-card'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.flag_rounded,
            size: 40,
            color: done ? HayaloColors.leaf : HayaloColors.pencil,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.questTitle,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: HayaloColors.deepSea,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  lesson == null
                      ? l10n.questOwn
                      : l10n.questLesson(lesson.title.resolve(context.lang)),
                  key: const Key('quest-text'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  streak >= 2 ? l10n.questStreak(streak) : l10n.questHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (done)
            Text(
              l10n.questDone,
              key: const Key('quest-done'),
              style: const TextStyle(
                color: HayaloColors.leaf,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            )
          else
            FilledButton(
              key: const Key('quest-start'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(64, 48),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onPressed: () => lesson == null
                  ? context.go('/gallery')
                  : openLesson(context, ref, lesson),
              child: Text(l10n.questStart),
            ),
        ],
      ),
    );
  }
}

/// What a drawing just earned, for its come-alive screen: today's task and
/// new badges.
List<String> celebrations(
  AppLocalizations l10n,
  ContentCatalog content,
  String lang,
  AppState app,
  int artworkId,
) => [
  if (app.quests.values.any((q) => q.artworkId == artworkId))
    l10n.aliveQuestDone,
  for (final b in app.badges.values)
    if (b.artworkId == artworkId)
      l10n.aliveNewBadge(badgeInfo(l10n, content, lang, b.badgeId).name),
];
