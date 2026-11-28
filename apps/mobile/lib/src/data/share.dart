import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'clip_writer.dart';

/// Hands a file to the system share sheet. Only ever behind the parental
/// gate (SPEC §2, §9). [origin]: where the sheet points from on an iPad.
typedef ShareFile =
    Future<void> Function(ClipFile file, {required String text, Rect? origin});

final shareFileProvider = Provider<ShareFile>((ref) => shareWithSystem);

Future<void> shareWithSystem(
  ClipFile file, {
  required String text,
  Rect? origin,
}) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: file.mimeType)],
      text: text,
      sharePositionOrigin: origin,
    ),
  );
}
