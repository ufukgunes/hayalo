import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// A shareable clip on disk.
@immutable
class ClipFile {
  const ClipFile(this.path, this.mimeType);

  final String path;

  /// `video/mp4`, or `image/gif` for the fallback.
  final String mimeType;
}

/// Turns RGBA frames into a video file.
abstract interface class ClipWriter {
  /// Starts a [width]×[height] clip at [fps] frames per second, written to
  /// [path] (replaced if it exists).
  Future<void> start({
    required String path,
    required int width,
    required int height,
    required int fps,
  });

  /// Appends one frame: `width × height × 4` bytes, RGBA, opaque.
  Future<void> add(Uint8List rgba);

  /// Closes the file.
  Future<void> finish();

  /// Drops the clip being written, if any. Never throws.
  Future<void> cancel();
}

/// H.264 MP4 written by the platform: MediaCodec + MediaMuxer on Android
/// (`ClipWriter.kt`), AVAssetWriter on iOS (`AppDelegate.swift`). A few
/// dozen lines of platform code instead of ffmpeg (SPEC §2).
class PlatformClipWriter implements ClipWriter {
  const PlatformClipWriter();

  static const MethodChannel _channel = MethodChannel('hayalo/clip');

  @override
  Future<void> start({
    required String path,
    required int width,
    required int height,
    required int fps,
  }) => _channel.invokeMethod<void>('start', {
    'path': path,
    'width': width,
    'height': height,
    'fps': fps,
  });

  @override
  Future<void> add(Uint8List rgba) =>
      _channel.invokeMethod<void>('frame', rgba);

  @override
  Future<void> finish() => _channel.invokeMethod<void>('finish');

  @override
  Future<void> cancel() async {
    try {
      await _channel.invokeMethod<void>('cancel');
    } on Object {
      // Nothing was being written.
    }
  }
}
