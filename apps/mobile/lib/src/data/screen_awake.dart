import 'package:flutter/services.dart';

/// Handled in `MainActivity.kt` and `AppDelegate.swift`. A few lines of
/// platform code instead of a plugin: the plugins for this pull in network
/// packages (SPEC §0 rule 1).
const MethodChannel _channel = MethodChannel('hayalo/screen');

/// Keeps the screen from dimming while [on] (trace mode: the child's hands
/// are busy with the pencil, not the phone). Never throws.
Future<void> keepScreenOn(bool on) async {
  try {
    await _channel.invokeMethod<void>('keepOn', on);
  } on Object {
    // No platform side (tests): nothing to keep on.
  }
}
