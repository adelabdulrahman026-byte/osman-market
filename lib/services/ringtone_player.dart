import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The phone's own ringtone, played by the app while the ringing screen is up.
///
/// A notification channel keeps the sound it was created with, and a channel
/// pointed at the system ringtone plays nothing on some phones. Playing it from
/// the host, for as long as the screen is in front of the customer, is the same
/// sound on every phone and stops when the screen goes.
class RingtonePlayer {
  RingtonePlayer._();

  static const MethodChannel _channel = MethodChannel('osman/ringtone');

  static Future<bool> play() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('play') ?? false;
    } catch (error) {
      debugPrint('ringtone play failed: $error');
      return false;
    }
  }

  static Future<void> stop() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<bool>('stop');
    } catch (error) {
      debugPrint('ringtone stop failed: $error');
    }
  }
}
