import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

/// Drawing photos on disk, under the app documents directory.
///
/// Paths handed out are relative to [root]: the absolute container path
/// changes between installs/restores on iOS.
class PhotoStore {
  PhotoStore(this.root);

  final Directory root;

  /// Writes [bytes] and returns the relative path.
  ///
  /// Synchronous on purpose: one photo is a few MB, and it keeps the save
  /// atomic with the database insert that follows.
  String save(
    int profileId,
    Uint8List bytes,
    DateTime now, {
    String suffix = '.jpg',
  }) {
    final stamp = now.toUtc().toIso8601String().replaceAll(
      RegExp('[^0-9]'),
      '',
    );
    final relative = 'photos/p$profileId/$stamp$suffix';
    final file = this.file(relative);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes, flush: true);
    return relative;
  }

  File file(String relative) => File(p.join(root.path, relative));

  /// Removes one file. A file that is gone or still in use is no error.
  void delete(String relative) {
    try {
      file(relative).deleteSync();
    } on FileSystemException {
      // Nothing more to do.
    }
  }

  /// Removes every file of [profileId] (photos and textures).
  void deleteProfile(int profileId) {
    final dir = Directory(p.join(root.path, 'photos', 'p$profileId'));
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
}
