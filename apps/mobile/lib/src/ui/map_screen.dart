import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lesson_core/lesson_render.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../state/app_state.dart';
import 'theme.dart';
import 'widgets.dart';

/// Home: every path is a chain of lesson islands, unlocked one at a time.
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final app = ref.watch(appProvider);
    final content = ref.watch(contentProvider);
    final profile = app.activeProfile;
    final statuses = lessonStatuses(content, app.progress);

    // Paths the child is interested in come first.
    final interests = profile?.interests ?? const <String>[];
    final paths = [
      ...content.paths.where((p) => interests.contains(p.id)),
      ...content.paths.where((p) => !interests.contains(p.id)),
    ];
    final hasLessons = paths.any((p) => p.lessons.isNotEmpty);

    return Scaffold(
      backgroundColor: KalemoColors.sea,
      appBar: AppBar(
        backgroundColor: KalemoColors.sea,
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
            key: const Key('map-gallery'),
            tooltip: l10n.mapGallery,
            onPressed: () => context.go('/gallery'),
            icon: const Icon(Icons.photo_library_rounded),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: !hasLessons
            ? Center(child: _Bubble(text: l10n.mapEmpty))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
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
                            status: statuses[lesson.id] ?? LessonStatus.locked,
                            mirrored: profile?.leftHanded ?? false,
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
          color: KalemoColors.deepSea,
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
      const KalemoMascot(size: 72),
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
    required this.status,
    required this.mirrored,
  });

  final Lesson lesson;
  final LessonGeometry geometry;
  final LessonStatus status;
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    final locked = status == LessonStatus.locked;
    final title = lesson.title.resolve(context.lang);
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        key: Key('lesson-${lesson.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!locked) {
            context.go('/lesson/${lesson.id}');
            return;
          }
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(context.l10n.mapLessonLocked)),
            );
        },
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
                      color: KalemoColors.sand,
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
                          color: locked
                              ? const Color(0xFFC4CCD4)
                              : KalemoColors.ink,
                        ),
                      ),
                    ),
                  ),
                  if (locked)
                    const Positioned(
                      right: 0,
                      top: 0,
                      child: _Badge(
                        key: Key('badge-locked'),
                        icon: Icons.lock_rounded,
                        color: Color(0xFF8D99A6),
                      ),
                    ),
                  if (status == LessonStatus.done)
                    const Positioned(
                      right: 0,
                      top: 0,
                      child: _Badge(
                        key: Key('badge-done'),
                        icon: Icons.check_rounded,
                        color: KalemoColors.leaf,
                      ),
                    ),
                  if (status == LessonStatus.inProgress)
                    const Positioned(
                      right: 0,
                      top: 0,
                      child: _Badge(
                        key: Key('badge-in-progress'),
                        icon: Icons.edit_rounded,
                        color: KalemoColors.pencil,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: locked
                      ? KalemoColors.ink.withValues(alpha: 0.5)
                      : KalemoColors.ink,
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
