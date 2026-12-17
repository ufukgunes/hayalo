import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import 'camera_view.dart';
import 'theme.dart';

/// [PhotoCapture] backed by the device camera.
Future<Uint8List?> captureWithCamera(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push<Uint8List>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const CameraScreen(),
      ),
    );

/// Full-screen camera with a paper frame guide. Pops with the JPEG bytes.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver, BackCamera {
  bool _busy = false;

  @override
  ResolutionPreset get resolution => ResolutionPreset.veryHigh;

  @override
  Future<void> prepare(CameraController controller) async {
    // Flash flattens pencil lines and glares on paper (SPEC §5.1).
    try {
      await controller.setFlashMode(FlashMode.off);
    } on CameraException {
      // No flash on this camera.
    }
  }

  Future<void> _shoot() async {
    final controller = camera;
    if (controller == null || _busy) return;
    setState(() => _busy = true);
    try {
      final shot = await controller.takePicture();
      final bytes = await shot.readAsBytes();
      if (mounted) Navigator.of(context).pop(bytes);
    } on Object {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = camera;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (controller != null)
              Center(child: CameraPreview(controller))
            else if (cameraFailed)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    l10n.cameraUnavailable,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              )
            else
              const Center(child: CircularProgressIndicator()),
            if (controller != null) ...[
              // Paper frame guide.
              IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 72, 28, 150),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white70, width: 3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 112,
                child: Center(
                  // Dark pill: the preview behind is usually white paper.
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      l10n.cameraHint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 20,
                child: Center(
                  child: Tooltip(
                    message: l10n.cameraShutter,
                    child: GestureDetector(
                      onTap: _shoot,
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: _busy ? Colors.white54 : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: HayaloColors.pencil,
                            width: 5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            Positioned(
              left: 8,
              top: 8,
              child: IconButton(
                tooltip: l10n.close,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
