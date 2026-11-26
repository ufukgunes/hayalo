import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'platform_io.dart';

StudioIo createStudioIo() => _WebIo();

// File System Access API (Chromium). Not part of package:web's typed surface.
@JS('showDirectoryPicker')
external JSPromise<web.FileSystemDirectoryHandle> _showDirectoryPicker(
  JSObject options,
);

class _WebIo implements StudioIo {
  /// The `content/lessons` folder, remembered for the session so the author
  /// picks it once.
  web.FileSystemDirectoryHandle? _lessonsDir;

  bool get _hasDirectoryPicker => globalContext.has('showDirectoryPicker');

  @override
  Future<List<PickedFile>> pickFiles({
    required List<String> extensions,
    bool multiple = false,
  }) {
    final input = web.HTMLInputElement()
      ..type = 'file'
      ..accept = extensions.map((e) => '.$e').join(',')
      ..multiple = multiple;
    final done = Completer<List<PickedFile>>();

    Future<void> read() async {
      final files = input.files;
      final out = <PickedFile>[];
      for (var i = 0; files != null && i < files.length; i++) {
        final file = files.item(i)!;
        final buffer = await file.arrayBuffer().toDart;
        out.add(PickedFile(file.name, buffer.toDart.asUint8List()));
      }
      if (!done.isCompleted) done.complete(out);
    }

    input.addEventListener(
      'change',
      ((web.Event _) {
        unawaited(read());
      }).toJS,
    );
    input.addEventListener(
      'cancel',
      ((web.Event _) {
        if (!done.isCompleted) done.complete(const []);
      }).toJS,
    );
    input.click();
    return done.future;
  }

  @override
  Future<String> export(ExportBundle bundle) async {
    if (!_hasDirectoryPicker) return _download(bundle);
    try {
      _lessonsDir ??= await _showDirectoryPicker(
        {'id': 'kalemo-lessons', 'mode': 'readwrite'}.jsify()! as JSObject,
      ).toDart;
    } on Object {
      // Picker dismissed.
      return 'Export cancelled.';
    }
    final create = web.FileSystemGetDirectoryOptions(create: true);
    final pathDir = await _lessonsDir!
        .getDirectoryHandle(bundle.path, create)
        .toDart;
    final lessonDir = await pathDir
        .getDirectoryHandle(bundle.name, create)
        .toDart;
    for (final entry in bundle.files.entries) {
      final parts = entry.key.split('/');
      var dir = lessonDir;
      for (final folder in parts.sublist(0, parts.length - 1)) {
        dir = await dir.getDirectoryHandle(folder, create).toDart;
      }
      final handle = await dir
          .getFileHandle(parts.last, web.FileSystemGetFileOptions(create: true))
          .toDart;
      final stream = await handle.createWritable().toDart;
      await stream.write(entry.value.toJS).toDart;
      await stream.close().toDart;
    }
    return 'Wrote ${bundle.files.length} files to '
        '${_lessonsDir!.name}/${bundle.path}/${bundle.name}/';
  }

  /// Browsers without the directory picker: one download per file.
  String _download(ExportBundle bundle) {
    for (final entry in bundle.files.entries) {
      final blob = web.Blob([entry.value.toJS].toJS);
      final url = web.URL.createObjectURL(blob);
      web.HTMLAnchorElement()
        ..href = url
        ..download = '${bundle.name}__${entry.key.replaceAll('/', '__')}'
        ..click();
      web.URL.revokeObjectURL(url);
    }
    return 'Downloaded ${bundle.files.length} files '
        '(this browser cannot write folders; use Chrome or Edge).';
  }
}
