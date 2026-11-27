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

/// The back camera, cropped to fill its box (like the system camera app).
/// Releases the camera while the app is in the background.
class LiveCameraView extends StatefulWidget {
  const LiveCameraView({super.key});

  @override
  State<LiveCameraView> createState() => _LiveCameraViewState();
}

class _LiveCameraViewState extends State<LiveCameraView>
    with WidgetsBindingObserver {
  CameraController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_open());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller?.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      final controller = _controller;
      setState(() => _controller = null);
      unawaited(controller?.dispose());
    } else if (state == AppLifecycleState.resumed && _controller == null) {
      unawaited(_open());
    }
  }

  Future<void> _open() async {
    try {
      final cameras = await availableCameras();
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      // 720p is plenty to trace over and keeps the preview smooth.
      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _failed = false;
      });
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return ColoredBox(
        color: Colors.black,
        child: Center(
          child: _failed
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
