import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import 'parent_gate.dart';
import 'theme.dart';

/// Takes a photo of a drawing and stores it in the gallery. Resolves to
/// `true` when a photo was saved.
///
/// The first time, a parent has to read why the camera is needed and pass
/// the gate before the system permission prompt can appear (SPEC §9).
Future<bool> addPhotoFlow(
  BuildContext context,
  WidgetRef ref, {
  String? lessonId,
}) async {
  final app = ref.read(appProvider.notifier);
  if (!ref.read(appProvider).settings.cameraExplained) {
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
    await app.markCameraExplained();
  }
  if (!context.mounted) return false;
  final bytes = await ref.read(photoCaptureProvider)(context);
  if (bytes == null) return false;
  return await app.addPhoto(bytes, lessonId: lessonId) != null;
}
