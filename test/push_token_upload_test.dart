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

  test('a signed-out device is not a failure, and nothing is written', () {
    expect(
      PushService.nextStep(
          hasSession: false, phone: null, token: 'fcm-3', attempt: 0),
      RegisterStep.signedOut,
    );
  });

  test('a login that races Firebase is retried, not given up on', () {
    // The token can be null for a moment after Firebase starts, and the phone
    // can be unreadable for a moment after a login. Neither is a reason to
    // leave a merchant without push.
    expect(
      PushService.nextStep(
          hasSession: true, phone: '01278290595', token: null, attempt: 0),
      RegisterStep.retry,
    );
    expect(
      PushService.nextStep(
          hasSession: true, phone: null, token: 'fcm-4', attempt: 1),
      RegisterStep.retry,
    );
  });

  test('the last attempt reports instead of retrying for ever', () {
    expect(
      PushService.nextStep(
          hasSession: true,
          phone: '01278290595',
          token: null,
          attempt: 3,
          maxAttempts: 4),
      RegisterStep.giveUp,
    );
  });

  test('a phone and a token upload, whatever the attempt', () {
    for (var attempt = 0; attempt < 4; attempt++) {
      expect(
        PushService.nextStep(
            hasSession: true,
            phone: '01278290595',
            token: 'fcm-5',
            attempt: attempt),
        RegisterStep.upload,
      );
    }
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
