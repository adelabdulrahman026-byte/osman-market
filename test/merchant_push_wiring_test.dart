import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the two push lines that keep getting lost between archives.
///
/// Both failures are silent: without `syncFromSession` a merchant who signs out
/// and back in stops receiving notifications, and without the variant the
/// merchant alert uses the generic channel and sound. Neither throws, neither
/// shows on a screen, so a source-level check is the only cheap way to catch a
/// drop before it ships.
void main() {
  late String state;

  setUpAll(() {
    state = File('lib/merchant/state.dart').readAsStringSync();
  });

  test('login rebinds the push token to the account that signed in', () {
    expect(state.contains('unawaited(PushService.syncFromSession());'), isTrue,
        reason: 'completeLogin must call PushService.syncFromSession()');
    final login = state.indexOf('Future<void> completeLogin() async {');
    expect(login, greaterThan(-1));
    final body = state.substring(login, state.indexOf('\n  }', login));
    expect(body.contains('PushService.syncFromSession()'), isTrue,
        reason: 'the sync call belongs inside completeLogin, not elsewhere');
    expect(body.indexOf('syncFromSession'),
        lessThan(body.indexOf('refreshStaffPermissions()')),
        reason: 'bind the token before the rest of the login work runs');
  });

  test('the merchant app asks for its own notification channels', () {
    expect(
        state.contains(
            "NotificationService.instance.init(appVariant: 'merchant')"),
        isTrue);
    expect(state.contains("PushService.init(appVariant: 'merchant')"), isTrue);
  });
}
