import 'package:lesson_core/lesson_core.dart';

import '../data/content_catalog.dart';
import '../data/database.dart';

/// Product ids in the stores (SPEC §8). One purchase covers the family.
abstract final class Products {
  static const String yearly = 'family_yearly';
  static const String monthly = 'family_monthly';
  static const String lifetime = 'family_lifetime';

  static const List<String> all = [yearly, monthly, lifetime];
}

/// ISO week of [date], e.g. `2026-W48` (weeks start on Monday; week 1 holds
/// the year's first Thursday).
String isoWeekKey(DateTime date) {
  final day = DateTime.utc(date.year, date.month, date.day);
  final thursday = day.add(Duration(days: DateTime.thursday - day.weekday));
  final week = thursday.difference(DateTime.utc(thursday.year)).inDays ~/ 7 + 1;
  return '${thursday.year}-W${week.toString().padLeft(2, '0')}';
}

/// Local calendar day, `yyyy-mm-dd`.
String dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Always free (SPEC §8): the first lesson of every path, and any lesson the
/// content marks `free`.
bool isFreeLesson(ContentCatalog content, Lesson lesson) =>
    lesson.free ||
    content.paths.any(
      (p) => p.lessons.isNotEmpty && p.lessons.first == lesson.id,
    );

/// The lesson given away in [weekKey]: rotates through the paid lessons in
/// path order, the same on every device. `null` when nothing is paid.
String? pickWeeklyFree(ContentCatalog content, String weekKey) {
  // Paths for every language only: the gift is the same on every device.
  final paid = [
    for (final path in content.paths.where((p) => p.locales.isEmpty))
      for (final lesson in content.lessonsOf(path))
        if (!isFreeLesson(content, lesson)) lesson.id,
  ];
  if (paid.isEmpty) return null;
  var hash = 0;
  for (final c in weekKey.codeUnits) {
    hash = (hash * 31 + c) & 0x7fffffff;
  }
  return paid[hash % paid.length];
}

/// Test builds only: `flutter build apk --dart-define=HAYALO_UNLOCK_ALL=true`
/// opens every lesson without a store (products are not set up yet). Store
/// builds never pass it, so it is always false there.
const bool kUnlockAllForTesting = bool.fromEnvironment('HAYALO_UNLOCK_ALL');

/// Whether a purchase the store confirmed is still in force.
bool hasFullAccess(List<Entitlement> entitlements, DateTime now) =>
    kUnlockAllForTesting ||
    entitlements.any(
      (e) =>
          e.state == 'active' &&
          (e.expiresAt == null || e.expiresAt!.isAfter(now)),
    );

/// Lessons are done at least this long ago before "try again" is offered,
/// so "then / now" shows real progress (SPEC §6.9).
const Duration kRetryAfter = Duration(days: 30);
