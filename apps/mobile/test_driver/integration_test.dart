import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

/// Host side of `flutter drive`: stores what the on-device test reports
/// (pipeline timings, a picture of the come-alive screen) in
/// `build/integration/`.
Future<void> main() => integrationDriver(
  responseDataCallback: (Map<String, dynamic>? data) async {
    if (data == null) return;
    final dir = Directory('build/integration')..createSync(recursive: true);
    final report = <String, Object?>{};
    for (final entry in data.entries) {
      final Object? value = entry.value;
      if (entry.key.endsWith('.png') && value is String) {
        File('${dir.path}/${entry.key}').writeAsBytesSync(base64Decode(value));
      } else {
        report[entry.key] = value;
      }
    }
    File(
      '${dir.path}/report.json',
    ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(report));
  },
);
