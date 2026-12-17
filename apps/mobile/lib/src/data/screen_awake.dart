import 'dart:async';

import 'package:flutter/services.dart';

/// Handled in `MainActivity.kt` and `AppDelegate.swift`. A few lines of
/// platform code instead of a plugin: the plugins for this pull in network
/// packages (SPEC §0 rule 1).
const MethodChannel _channel = MethodChannel('hayalo/screen');

int _holds = 0;

/// Keeps the screen from dimming while held: the child's hands are busy with
/// the pencil, not the phone. Holds are counted, because trace mode lies over
/// the lesson player and each has its own.
class ScreenAwake {
  bool _held = false;

  void hold() {
    if (_held) return;
    _held = true;
    if (_holds++ == 0) unawaited(_keepOn(true));
  }

  void release() {
    if (!_held) return;
    _held = false;
    if (--_holds == 0) unawaited(_keepOn(false));
  }
}

/// Never throws.
Future<void> _keepOn(bool on) async {
  try {
    await _channel.invokeMethod<void>('keepOn', on);
  } on Object {
    // No platform side (tests): nothing to keep on.
  }
}
