import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';

/// Asks the store for its own rating sheet (SPEC §11). The store decides
/// whether it actually appears; nothing is sent by the app.
typedef ReviewRequest = Future<void> Function();

/// No store by default (tests); `main` passes [requestStoreReview].
final reviewRequestProvider = Provider<ReviewRequest>((ref) => () async {});

/// How many drawings must come alive before a parent is asked once.
const int kReviewAfterDrawings = 3;

Future<void> requestStoreReview() async {
  try {
    final review = InAppReview.instance;
    if (await review.isAvailable()) await review.requestReview();
  } on Object catch (e) {
    debugPrint('store review: $e');
  }
}
