// One attempt, one write; and a token that arrives before we know who is
// signed in is kept, not dropped.
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/services/push_service.dart';

void main() {
  test('a token with a known phone is uploaded', () {
    expect(
      PushService.decideUpload(phone: '01278290595', token: 'fcm-1'),
      TokenUpload.upload,
    );
  });

  test('a token that arrives before the phone is kept for the next sync', () {
    // This is the refresh-before-boot-sync case: dropping it would leave the
    // customer with a token that never lands.
    expect(PushService.decideUpload(phone: null, token: 'fcm-2'),
        TokenUpload.buffer);
    expect(PushService.decideUpload(phone: '', token: 'fcm-2'),
        TokenUpload.buffer);
  });

  test('no token means nothing to do', () {
    expect(PushService.decideUpload(phone: '01278290595', token: null),
        TokenUpload.nothing);
    expect(PushService.decideUpload(phone: '01278290595', token: ''),
        TokenUpload.nothing);
    expect(PushService.decideUpload(phone: null, token: null),
        TokenUpload.nothing);
  });
}
