// Huawei push sits beside Firebase, never in front of it: a phone with Google
// services keeps the channel that works today, and only a phone that cannot
// reach Firebase is moved to Huawei's. Both failures are silent, so the wiring
// is checked here rather than discovered on a customer's phone.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/services/huawei_push_service.dart';

void main() {
  late String push;

  setUpAll(() {
    push = File('lib/services/push_service.dart').readAsStringSync();
  });

  test('the server is told which service a token belongs to', () {
    expect(push.contains("'p_provider': provider"), isTrue,
        reason: 'a token the server cannot identify is a phone that never rings');
    expect(push.contains("static String provider = 'fcm';"), isTrue,
        reason: 'every phone with Google services is Firebase by default');
  });

  test('Firebase still starts first, and Huawei only answers its failure', () {
    final firebase = push.indexOf('await Firebase.initializeApp();');
    final huawei = push.indexOf('unawaited(startHuawei());');
    expect(firebase, greaterThan(-1));
    expect(huawei, greaterThan(firebase),
        reason: 'Huawei must never take a phone that Firebase can reach');
    // Both ways Firebase can fail a Huawei phone are covered: it throws, or it
    // starts and hands out no token at all.
    expect('unawaited(startHuawei());'.allMatches(push).length,
        greaterThanOrEqualTo(2));
  });

  test('the Huawei token is what marks the provider', () {
    final marker = push.indexOf("provider = 'hms';");
    expect(marker, greaterThan(-1));
    final start = push.indexOf('static Future<bool> startHuawei() async {');
    expect(start, greaterThan(-1));
    expect(marker, greaterThan(start),
        reason: 'the provider changes only inside the Huawei token callback');
  });

  test('a data message gives back the market data block', () {
    final data = HuaweiPushService.dataOf(<String, dynamic>{
      'data': '{"type":"substitution","order_id":"o1"}',
      'dataOfMap': '{"type":"substitution","order_id":"o1"}',
    });
    expect(data['type'], 'substitution');
    expect(data['order_id'], 'o1');
  });

  test('a tap that wraps the message is unwrapped', () {
    final event = jsonEncode(<String, dynamic>{
      'remoteMessage': <String, dynamic>{
        'dataOfMap': '{"type":"order_confirmed","order_id":"o2"}',
      },
    });
    final data = HuaweiPushService.dataOf(event);
    expect(data['type'], 'order_confirmed');
    expect(data['order_id'], 'o2');
  });

  test('a payload that is not JSON is dropped, never thrown', () {
    expect(HuaweiPushService.dataOf(<String, dynamic>{'data': 'hello'}), isEmpty);
    expect(HuaweiPushService.dataOf(null), isEmpty);
    expect(HuaweiPushService.dataOf('not json at all'), isEmpty);
    expect(HuaweiPushService.asMap(<String, dynamic>{}), isEmpty);
  });

  test('the build carries Huawei only when it was configured for it', () {
    final gradle = File('android/app/build.gradle').readAsStringSync();
    expect(
        gradle.contains('if (file("agconnect-services.json").exists())'), isTrue,
        reason: 'applying the AppGallery plugin without its file fails a build');
  });
}
