import 'dart:typed_data';

import 'platform_io_stub.dart'
    if (dart.library.js_interop) 'platform_io_web.dart'
    as impl;

/// A file the author picked from disk.
class PickedFile {
  const PickedFile(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

/// Everything written for one lesson, relative to
/// `content/lessons/<path>/<name>/`.
class ExportBundle {
  const ExportBundle({
    required this.path,
    required this.name,
    required this.files,
  });

  final String path;
  final String name;
  final Map<String, Uint8List> files;
}

/// Browser file access, isolated so the rest of the studio runs in tests.
abstract class StudioIo {
  /// Opens the file chooser. Returns an empty list when cancelled.
  Future<List<PickedFile>> pickFiles({
    required List<String> extensions,
    bool multiple = false,
  });

  /// Writes [bundle] to disk and returns a short description of where it
  /// went, for the status bar.
  Future<String> export(ExportBundle bundle);
}

StudioIo createStudioIo() => impl.createStudioIo();
