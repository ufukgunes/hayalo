import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/clip_writer.dart';
import '../data/database.dart';
import '../data/share.dart';
import '../state/access.dart';
import '../state/app_state.dart';
import 'art_book.dart';
import 'theme.dart';
import 'widgets.dart';

/// What the parent panel shows for one child.
class ParentReport {
  const ParentReport({
    required this.progress,
    required this.artworks,
    required this.week,
  });

  final Map<String, LessonProgress> progress;

  /// Newest first.
  final List<Artwork> artworks;

  /// The last seven days.
  final List<ParentStat> week;

  int get weekSeconds => week.fold(0, (sum, s) => sum + s.seconds);
  int get weekLessons => week.fold(0, (sum, s) => sum + s.lessonsDone);

  /// Lessons drawn again at least [kRetryAfter] after the first time:
  /// (first, latest) drawings, latest pair first (SPEC §6.9).
  List<(Artwork, Artwork)> get thenAndNow {
    final byLesson = <String, List<Artwork>>{};
    for (final a in artworks) {
      if (a.lessonId != null) (byLesson[a.lessonId!] ??= []).add(a);
    }
    final pairs = <(Artwork, Artwork)>[];
    for (final list in byLesson.values) {
      // `artworks` is newest first.
      final latest = list.first;
      final first = list.last;
      if (latest.createdAt.difference(first.createdAt) >= kRetryAfter) {
        pairs.add((first, latest));
      }
    }
    pairs.sort((a, b) => b.$2.createdAt.compareTo(a.$2.createdAt));
    return pairs;
  }
}

final parentReportProvider = FutureProvider.autoDispose
    .family<ParentReport, int>((ref, profileId) async {
      ref.watch(appProvider); // Refresh after changes.
      final db = ref.read(databaseProvider);
      final today = ref.read(clockProvider)();
      return ParentReport(
        progress: await db.loadProgress(profileId),
        artworks: await db.loadArtworks(profileId),
        week: await db.loadStats(
          profileId,
          dateKey(today.subtract(const Duration(days: 6))),
        ),
      );
    });

/// Parent panel (SPEC §6.9), reached through the gate: what each child
/// learned, how long they drew this week, and "then / now".
class ParentScreen extends ConsumerStatefulWidget {
  const ParentScreen({super.key});

  @override
  ConsumerState<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends ConsumerState<ParentScreen> {
  int? _profileId;

  /// The year-end art book (SPEC Faz 7): [name]'s drawings of [year], oldest
  /// first, as a PDF for the share sheet (the parent area is behind the
  /// gate already).
  Future<void> _artBook(String name, int year, List<Artwork> all) async {
    final l10n = context.l10n;
    final lang = context.lang;
    final content = ref.read(contentProvider);
    final date = DateFormat.yMMMMd(lang);
    final pages = [
      for (final a in all.reversed)
        if (a.createdAt.year == year)
          ArtBookPage(
            a,
            caption: a.lessonId == null
                ? l10n.artBookOwn
                : content.lesson(a.lessonId!)?.title.resolve(lang) ??
                      l10n.artBookOwn,
            date: date.format(a.createdAt),
          ),
    ];
    final made = ref
        .read(artBookMakerProvider)
        .make(
          pages,
          ArtBookText(
            title: name,
            subtitle: l10n.artBookYear('$year'),
            summary: l10n.artBookSummary(pages.length),
            closing: l10n.artBookClosing,
            tagline: l10n.clipTagline,
          ),
        );
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          key: const Key('art-book-progress'),
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              Expanded(child: Text(l10n.artBookMaking)),
            ],
          ),
        ),
      ),
    );
    ClipFile? file;
    try {
      file = await made;
    } on Object catch (e) {
      debugPrint('art book: $e');
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    if (file == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.artBookFailed)));
      return;
    }
    await ref.read(shareFileProvider)(file, text: l10n.artBookShareText);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final app = ref.watch(appProvider);
    final content = ref.watch(contentProvider);
    final profiles = app.profiles;
    final selected =
        _profileId ??
        app.activeProfileId ??
        (profiles.isEmpty ? null : profiles.first.id);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('parent-close'),
          tooltip: l10n.close,
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(l10n.parentTitle),
        actions: [
          IconButton(
            key: const Key('parent-settings'),
            tooltip: l10n.settingsTitle,
            onPressed: () => context.go('/parent/settings'),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: selected == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in profiles)
                      ChoiceChip(
                        key: Key('parent-profile-${p.id}'),
                        avatar: AvatarBadge(avatarId: p.avatarId, size: 24),
                        label: Text(p.name),
                        selected: p.id == selected,
                        onSelected: (_) => setState(() => _profileId = p.id),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ref
                    .watch(parentReportProvider(selected))
                    .when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (_, _) => const SizedBox.shrink(),
                      data: (report) {
                        final done = [
                          for (final e in report.progress.entries)
                            if (e.value.status == LessonStatus.done)
                              content.lesson(e.key),
                        ].nonNulls.toList();
                        final total = content.paths.fold(
                          0,
                          (sum, p) => sum + p.lessons.length,
                        );
                        final skills = {
                          for (final lesson in done) ...lesson.skills,
                        };
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _Stat(
                                    key: const Key('stat-minutes'),
                                    value:
                                        '${(report.weekSeconds / 60).round()}',
                                    label: l10n.parentMinutesThisWeek,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _Stat(
                                    key: const Key('stat-lessons'),
                                    value: '${done.length} / $total',
                                    label: l10n.parentLessonsDone,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _Heading(l10n.parentSkills),
                            if (skills.isEmpty)
                              Text(l10n.parentNothingYet)
                            else
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final s in skills)
                                    Chip(label: Text(skillName(l10n, s))),
                                ],
                              ),
                            const SizedBox(height: 16),
                            _Heading(l10n.parentThenNow),
                            if (report.thenAndNow.isEmpty)
                              Text(
                                l10n.parentThenNowHint,
                                key: const Key('then-now-empty'),
                              )
                            else
                              for (final (first, latest) in report.thenAndNow)
                                _ThenNow(
                                  key: Key('then-now-${first.lessonId}'),
                                  first: first,
                                  latest: latest,
                                ),
                            const SizedBox(height: 16),
                            _Heading(l10n.parentRecent),
                            if (report.artworks.isEmpty)
                              Text(l10n.parentNothingYet)
                            else
                              SizedBox(
                                height: 110,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    for (final a in report.artworks.take(8))
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 8,
                                        ),
                                        child: _ArtworkImage(
                                          artwork: a,
                                          size: 110,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 16),
                            for (final year in {
                              for (final a in report.artworks) a.createdAt.year,
                            })
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: OutlinedButton.icon(
                                  key: Key('parent-art-book-$year'),
                                  onPressed: () => _artBook(
                                    profiles
                                        .firstWhere((p) => p.id == selected)
                                        .name,
                                    year,
                                    report.artworks,
                                  ),
                                  icon: const Icon(Icons.menu_book_rounded),
                                  label: Text(l10n.artBookButton('$year')),
                                ),
                              ),
                            if (report.artworks.isNotEmpty)
                              Text(
                                l10n.artBookHint,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            const SizedBox(height: 24),
                            if (!app.fullAccess)
                              FilledButton(
                                key: const Key('parent-paywall'),
                                onPressed: () => context.go(
                                  '/paywall?then=${Uri.encodeComponent('/parent')}',
                                ),
                                child: Text(l10n.parentUnlockAll),
                              )
                            else
                              Text(
                                l10n.parentSubscribed,
                                key: const Key('parent-subscribed'),
                                textAlign: TextAlign.center,
                              ),
                          ],
                        );
                      },
                    ),
              ],
            ),
    );
  }
}

/// Display name of a lesson skill id (`kSkills`). An unknown id (content
/// newer than the app) is shown as it is rather than hidden.
String skillName(AppLocalizations l10n, String id) => switch (id) {
  'circle' => l10n.skillCircle,
  'oval' => l10n.skillOval,
  'triangle' => l10n.skillTriangle,
  'square' => l10n.skillSquare,
  'line' => l10n.skillLine,
  'curve' => l10n.skillCurve,
  'arc' => l10n.skillArc,
  'wavy_line' => l10n.skillWavyLine,
  'zigzag' => l10n.skillZigzag,
  'spiral' => l10n.skillSpiral,
  'star' => l10n.skillStar,
  'pattern' => l10n.skillPattern,
  'symmetry' => l10n.skillSymmetry,
  _ => id,
};

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, super.key});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(label, textAlign: TextAlign.center),
      ],
    ),
  );
}

class _ThenNow extends StatelessWidget {
  const _ThenNow({required this.first, required this.latest, super.key});

  final Artwork first;
  final Artwork latest;

  @override
  Widget build(BuildContext context) {
    final format = DateFormat.yMMMd(context.lang);
    Widget side(Artwork a, String label) => Expanded(
      child: Column(
        children: [
          _ArtworkImage(artwork: a, size: 150),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          Text(format.format(a.createdAt)),
        ],
      ),
    );
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            side(first, context.l10n.parentThen),
            const Icon(Icons.arrow_forward_rounded),
            side(latest, context.l10n.parentNow),
          ],
        ),
      ),
    );
  }
}

/// The cut-out drawing if there is one, else the photo.
class _ArtworkImage extends ConsumerWidget {
  const _ArtworkImage({required this.artwork, required this.size});

  final Artwork artwork;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(photoStoreProvider);
    final File file = store.file(artwork.texturePath ?? artwork.photoPath);
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: size,
        height: size,
        color: KalemoColors.cream,
        child: Image.file(
          file,
          fit: artwork.texturePath == null ? BoxFit.cover : BoxFit.contain,
          cacheWidth: (size * 2).round(),
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}
