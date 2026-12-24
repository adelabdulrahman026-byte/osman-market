import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/services/notification_service.dart';

/// The merchant message sound is a raw resource on its own channel. Android
/// freezes a channel's sound when the channel is first created, so these three
/// facts have to hold together or the phone plays the wrong thing forever.

void main() {
  test('the merchant message sound is a file that ships', () {
    final file =
        File('android/app/src/main/res/raw/$kMerchantMessageSound.mp3');
    expect(file.existsSync(), isTrue,
        reason: 'raw resource $kMerchantMessageSound.mp3 is missing');
    expect(file.lengthSync(), greaterThan(1000),
        reason: 'the sound file is suspiciously small');
  });

  test('the message channel is not the order channel', () {
    expect(kMerchantMessageChannelId, isNot(kOrderChannelId));
    expect(kMerchantMessageChannelId, isNot(kNudgeChannelId));
    expect(kMerchantMessageChannelId, isNot('osman_alerts_v4'));
    expect(kMerchantMessageChannelId, isNot('osman_safety_v1'));
  });

  test('the message sound is not the order sound', () {
    expect(kMerchantMessageSound, isNot('marimba'));
    expect(kMerchantMessageSound, isNot('order_alert'));
    expect(kMerchantMessageSound, isNot(kOrderSound));
  });
}
