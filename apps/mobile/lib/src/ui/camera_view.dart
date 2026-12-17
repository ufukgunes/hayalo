import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Builds a live camera picture that fills its box.
typedef CameraViewBuilder = Widget Function(BuildContext context);

/// The device camera by default; tests put a still picture here.
final cameraViewProvider = Provider<CameraViewBuilder>(
  (ref) =>
      (_) => const LiveCameraView(),
);

/// Holds the back camera while its screen is in front: released in the
/// background (the system takes it away there) and opened again on return,
/// also after a parent allowed it in the device settings.
mixin BackCamera<T extends StatefulWidget> on State<T>, WidgetsBindingObserver {
  /// `null` until it is open.
  CameraController? camera;

  /// No camera, or the permission was denied.
  bool cameraFailed = false;

  bool _opening = false;
  bool _away = false;

  ResolutionPreset get resolution;

  /// Called on the opened camera before it is shown.
  Future<void> prepare(CameraController controller) async {}

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_open());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(camera?.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _away = true;
      final controller = camera;
      if (controller == null) return;
      setState(() => camera = null);
      unawaited(controller.dispose());
    } else if (state == AppLifecycleState.resumed) {
      _away = false;
      unawaited(_open());
    }
  }

  Future<void> _open() async {
    // The system's permission question makes the app inactive and then
    // resumed while the first call is still waiting for the answer.
    if (_opening || camera != null) return;
    _opening = true;
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      controller = CameraController(
        cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        ),
        resolution,
        enableAudio: false,
      );
      await controller.initialize();
      await prepare(controller);
      if (mounted && !_away) {
        final opened = controller;
        controller = null;
        setState(() {
          camera = opened;
          cameraFailed = false;
        });
      }
    } on Object {
      if (mounted) setState(() => cameraFailed = true);
    } finally {
      _opening = false;
      // Opened for nobody, or not opened at all.
      unawaited(controller?.dispose().catchError((_) {}));
    }
    // Back in front while that one was being dropped: try again, once the
    // return itself could not (a failure waits for the next return).
    if (mounted && !_away && camera == null && !cameraFailed) {
      unawaited(_open());
    }
  }
}

/// The back camera, cropped to fill its box (like the system camera app).
/// Releases the camera while the app is in the background.
class LiveCameraView extends StatefulWidget {
  const LiveCameraView({super.key});

  @override
  State<LiveCameraView> createState() => _LiveCameraViewState();
}

class _LiveCameraViewState extends State<LiveCameraView>
    with WidgetsBindingObserver, BackCamera {
  // 720p is plenty to trace over and keeps the preview smooth.
  @override
  ResolutionPreset get resolution => ResolutionPreset.high;

  @override
  Widget build(BuildContext context) {
    final controller = camera;
    if (controller == null || !controller.value.isInitialized) {
      return ColoredBox(
        color: Colors.black,
        child: Center(
          child: cameraFailed
              ? Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    context.l10n.cameraUnavailable,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    // The preview size is reported for landscape; the app is portrait.
    final size = controller.value.previewSize!;
    return ClipRect(
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: size.height,
            height: size.width,
            child: CameraPreview(controller),
          ),
        ),
      ),
    );
  }
}
