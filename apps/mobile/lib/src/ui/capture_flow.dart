import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lesson_core/lesson_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paper_pipeline/paper_pipeline.dart';

import '../data/database.dart';
import '../state/app_state.dart';
import 'corner_adjust_screen.dart';
import 'parent_gate.dart';
import 'theme.dart';
import 'widgets.dart';

/// Makes sure the camera may be used. The first time, a parent has to read
/// why the camera is needed and pass the gate before the system permission
/// prompt can appear (SPEC §9). Resolves to `false` when they backed out.
Future<bool> ensureCameraAllowed(BuildContext context, WidgetRef ref) async {
  if (ref.read(appProvider).settings.cameraExplained) return true;
  final agreed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.photo_camera_rounded, size: 40),
      title: Text(context.l10n.cameraExplainTitle),
      content: Text(context.l10n.cameraExplainBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          key: const Key('camera-explain-continue'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.l10n.cameraExplainContinue),
        ),
      ],
    ),
  );
  if (agreed != true || !context.mounted) return false;
  final passed = await showParentGate(context, ref.read(randomProvider));
  if (!passed) return false;
  await ref.read(appProvider.notifier).markCameraExplained();
  return true;
}

/// Photographs a drawing, brings it to life and stores it in the gallery.
/// Resolves to the new artwork, or `null` when nothing was saved.
Future<Artwork?> addPhotoFlow(
  BuildContext context,
  WidgetRef ref, {
  String? lessonId,
}) async {
  final app = ref.read(appProvider.notifier);
  if (!await ensureCameraAllowed(context, ref)) return null;
  if (!context.mounted) return null;
  final bytes = await ref.read(photoCaptureProvider)(context);
  if (bytes == null || !context.mounted) return null;

  final lesson = lessonId == null
      ? null
      : ref.read(contentProvider).lesson(lessonId);
  var drawing = await _process(context, ref, bytes, lesson: lesson);

  // No sheet found: let the corners be set by hand, then try once more.
  if (drawing != null && !drawing.paperFound && context.mounted) {
    final found = drawing;
    final corners = await Navigator.of(context, rootNavigator: true)
        .push<List<double>>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => CornerAdjustScreen(
              photo: bytes,
              photoWidth: found.photoWidth,
              photoHeight: found.photoHeight,
            ),
          ),
        );
    if (corners != null && context.mounted) {
      drawing =
          await _process(
            context,
            ref,
            bytes,
            lesson: lesson,
            paperCorners: corners,
          ) ??
          drawing;
    }
  }
  // Even without a processed drawing the photo is kept (as a plain picture).
  try {
    return await app.addPhoto(bytes, lessonId: lessonId, drawing: drawing);
  } on Object catch (e) {
    // Most likely a full device: say so instead of doing nothing.
    debugPrint('save photo: $e');
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.photoSaveFailed)));
    }
    return null;
  }
}

/// Runs the pipeline behind a "coming alive" dialog. Never throws.
Future<ProcessedDrawing?> _process(
  BuildContext context,
  WidgetRef ref,
  Uint8List photo, {
  Lesson? lesson,
  List<double>? paperCorners,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  unawaited(
    showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: Dialog(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const HayaloMascot(size: 110),
                const SizedBox(height: 16),
                Text(
                  context.l10n.processingTitle,
                  key: const Key('processing'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  ProcessedDrawing? result;
  try {
    result = await ref.read(drawingProcessorProvider)(
      photo,
      lesson: lesson,
      paperCorners: paperCorners,
    );
    if (kDebugMode && result != null) {
      debugPrint(
        'pipeline: ${result.tier.name} iou=${result.alignScore} '
        '${result.timingsMs}',
      );
    }
  } on Object {
    result = null;
  }
  navigator.pop();
  return result;
}
