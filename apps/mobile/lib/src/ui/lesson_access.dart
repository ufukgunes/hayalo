import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lesson_core/lesson_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../state/app_state.dart';
import 'parent_gate.dart';
import 'theme.dart';

/// How a lesson looks on the map and in the shadow collection.
enum LessonBadge { open, inProgress, done, retry, locked, premium, gift }

/// The badge of [lesson] for the active profile.
LessonBadge lessonBadge(WidgetRef ref, Lesson lesson, DateTime now) {
  final app = ref.watch(appProvider);
  final content = ref.watch(contentProvider);
  final status = lessonStatuses(
    content,
    app.progress,
    weeklyFree: app.weeklyFree,
  )[lesson.id];
  if (status == LessonStatus.done) {
    final done = app.progress[lesson.id]?.completedAt;
    // Drawn long enough ago to show progress when drawn again (§6.9).
    return done != null && now.difference(done) >= const Duration(days: 30)
        ? LessonBadge.retry
        : LessonBadge.done;
  }
  if (ref.read(appProvider.notifier).needsPurchase(lesson)) {
    return LessonBadge.premium;
  }
  if (status == LessonStatus.inProgress) return LessonBadge.inProgress;
  if (status == LessonStatus.locked) return LessonBadge.locked;
  return lesson.id == app.weeklyFree && !app.fullAccess
      ? LessonBadge.gift
      : LessonBadge.open;
}

/// Opens [lesson] if the child may draw it now. A paid lesson leads a parent
/// (through the gate) to the paywall; a lesson further along the path says
/// so in a friendly line.
Future<void> openLesson(
  BuildContext context,
  WidgetRef ref,
  Lesson lesson,
) async {
  final badge = lessonBadge(ref, lesson, ref.read(clockProvider)());
  switch (badge) {
    case LessonBadge.premium:
      final passed = await showParentGate(context, ref.read(randomProvider));
      if (passed && context.mounted) {
        context.go('/paywall?then=${Uri.encodeComponent('/')}');
      }
    case LessonBadge.locked:
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.mapLessonLocked)));
    case _:
      context.go('/lesson/${lesson.id}');
  }
}
