import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Whether this phone lets the app take the whole screen for a ringing nudge.
///
/// Android 14 added a switch for it, and it starts off for apps that have not
/// asked. Without it the notification still arrives and the ringtone still
/// plays, but the screen does not come up — so the state is shown to the
/// customer rather than left invisible.
class FullScreenIntent {
  FullScreenIntent._();

  static const MethodChannel _channel = MethodChannel('osman/fsi');

  /// True when the screen may be taken, including on Android below 14 where
  /// there is nothing to ask for.
  static Future<bool> allowed() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('status') ?? false;
    } catch (error) {
      debugPrint('full-screen intent status failed: $error');
      return false;
    }
  }

  /// Opens this app's own screen in the system settings. Returns the state
  /// afterwards, which is still off until the customer flips the switch.
  static Future<bool> openSettings() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('open') ?? false;
    } catch (error) {
      debugPrint('full-screen intent settings failed: $error');
      return false;
    }
  }
}
