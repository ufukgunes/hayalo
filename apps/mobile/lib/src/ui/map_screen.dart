import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import 'badges_screen.dart';
import 'lesson_access.dart';
import 'parent_gate.dart';
import 'theme.dart';
import 'widgets.dart';

/// Home: today's task, then every path as a chain of lesson islands,
/// unlocked one at a time.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The map stays alive under the other screens, and phones keep apps
    // around for days.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(appProvider.notifier).refreshDay(),
    );
    // A new day (or a new child) gets its task when the map opens.
    Future.microtask(() => ref.read(appProvider.notifier).ensureTodayQuest());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final app = ref.watch(appProvider);
    final content = ref.watch(contentProvider);
    final profile = app.activeProfile;
    final now = ref.watch(clockProvider)();

    // Paths the child is interested in come first.
    final interests = profile?.interests ?? const <String>[];
    final paths = [
      ...content.pathsFor(context.lang).where((p) => interests.contains(p.id)),
      ...content.pathsFor(context.lang).where((p) => !interests.contains(p.id)),
    ];
    final hasLessons = paths.any((p) => p.lessons.isNotEmpty);

    return Scaffold(
      backgroundColor: HayaloColors.sea,
      appBar: AppBar(
        backgroundColor: HayaloColors.sea,
        leadingWidth: 72,
        leading: profile == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Center(
                  child: Tooltip(
                    message: l10n.mapSwitchProfile,
                    child: GestureDetector(
                      key: const Key('map-profile'),
                      onTap: () => context.go('/profiles'),
                      child: AvatarBadge(avatarId: profile.avatarId, size: 48),
                    ),
                  ),
                ),
              ),
        title: Text(
          profile?.name ?? l10n.appTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton.filled(
            key: const Key('map-badges'),
            tooltip: l10n.mapBadges,
            onPressed: () => context.go('/badges'),
            icon: const Icon(Icons.emoji_events_rounded),
          ),
          const SizedBox(width: 4),
          IconButton.filled(
            key: const Key('map-world'),
            tooltip: l10n.mapWorld,
            // The scene of the path the child likes most.
            onPressed: () => context.go(
              '/world?scene=${paths.firstOrNull?.scene ?? 'ocean'}',
            ),
            icon: const Icon(Icons.public_rounded),
          ),
          const SizedBox(width: 4),
          IconButton.filled(
            key: const Key('map-gallery'),
            tooltip: l10n.mapGallery,
            onPressed: () => context.go('/gallery'),
            icon: const Icon(Icons.photo_library_rounded),
          ),
          IconButton(
            key: const Key('map-parent'),
            tooltip: l10n.parentTitle,
            onPressed: () async {
              final passed = await showParentGate(
                context,
                ref.read(randomProvider),
              );
              if (passed && context.mounted) context.go('/parent');
            },
            icon: const Icon(Icons.lock_person_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: !hasLessons
            ? Center(child: _Bubble(text: l10n.mapEmpty))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  const QuestCard(),
                  for (final path in paths)
                    if (path.lessons.isNotEmpty) ...[
                      _PathBanner(title: path.title.resolve(context.lang)),
                      for (final (i, lesson) in content.lessonsOf(path).indexed)
                        Align(
                          // Zigzag: left, right, left…
                          alignment: Alignment(i.isEven ? -0.55 : 0.55, 0),
                          child: _Island(
                            lesson: lesson,
                            geometry: content.geometry(lesson.id)!,
                            badge: lessonBadge(ref, lesson, now),
                            mirrored: profile?.leftHanded ?? false,
                            onTap: () => openLesson(context, ref, lesson),
                          ),
                        ),
                    ],
                  const SizedBox(height: 16),
                  Center(child: _Bubble(text: l10n.mapComingSoon)),
                ],
              ),
      ),
    );
  }
}

class _PathBanner extends StatelessWidget {
  const _PathBanner({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
        decoration: BoxDecoration(
          color: HayaloColors.deepSea,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const HayaloMascot(size: 72),
      const SizedBox(width: 12),
      Flexible(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(text, style: Theme.of(context).textTheme.titleMedium),
        ),
      ),
    ],
  );
}

class _Island extends StatelessWidget {
  const _Island({
    required this.lesson,
    required this.geometry,
    required this.badge,
    required this.mirrored,
    required this.onTap,
  });

  final Lesson lesson;
  final LessonGeometry geometry;
  final LessonBadge badge;
  final bool mirrored;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dim = badge == LessonBadge.locked || badge == LessonBadge.premium;
    final title = lesson.title.resolve(context.lang);
    final (key, icon, color) = switch (badge) {
      LessonBadge.locked => (
        'badge-locked',
        Icons.lock_rounded,
        const Color(0xFF8D99A6),
      ),
      LessonBadge.premium => (
        'badge-premium',
        Icons.star_rounded,
        const Color(0xFFF4A261),
      ),
      LessonBadge.done => (
        'badge-done',
        Icons.check_rounded,
        HayaloColors.leaf,
      ),
      LessonBadge.retry => (
        'badge-retry',
        Icons.replay_rounded,
        HayaloColors.deepSea,
      ),
      LessonBadge.inProgress => (
        'badge-in-progress',
        Icons.edit_rounded,
        HayaloColors.pencil,
      ),
      LessonBadge.gift => (
        'badge-gift',
        Icons.card_giftcard_rounded,
        HayaloColors.eraser,
      ),
      LessonBadge.open => (null, null, null),
    };
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        key: Key('lesson-${lesson.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 156,
                    height: 156,
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      color: HayaloColors.sand,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x33219EBC),
                          blurRadius: 0,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: LessonThumbnail(
                          geometry: geometry,
                          mirrored: mirrored,
                          color: dim
                              ? const Color(0xFFC4CCD4)
                              : HayaloColors.ink,
                        ),
                      ),
                    ),
                  ),
                  if (key != null)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: _Badge(key: Key(key), icon: icon!, color: color!),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: dim
                      ? HayaloColors.ink.withValues(alpha: 0.5)
                      : HayaloColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.color, super.key});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
    ),
    child: Icon(icon, color: Colors.white, size: 24),
  );
}
