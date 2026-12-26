// The ghost vote: builds before 118 wrote the vote into local storage and sent
// a made-up `custom-<micros>` id to vote_zone, which takes a uuid. The error was
// swallowed and the app still said success, so a phone could carry a vote the
// server had never heard of — and then refuse to send a real one. These tests
// hold the fix: local storage is never the authority, and the old keys are
// cleared instead of read.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('a vote the old build wrote locally is not believed, and is cleared',
      () async {
    SharedPreferences.setMockInitialValues({
      'osman.votes': jsonEncode(['zone-ghost']),
      'osman.zone_votes': jsonEncode({'zone-ghost': 3}),
      'osman.custom_zones': jsonEncode([
        {'id': 'custom-1735689600000000', 'name': 'New Borg el-Arab'},
      ]),
    });
    StorageService.resetForTests();
    await StorageService.init();

    final state = AppState();
    state.restoreForTest();

    // The ghost cannot block a real vote, because it is not in the set.
    expect(state.votedZoneIds, isEmpty);
    // The made-up zone is not in the list either.
    expect(state.zones.any((z) => z.id.startsWith('custom-')), isFalse);
    // And the keys are gone from the phone, so the next build cannot pick them
    // up again.
    expect(StorageService.read('osman.votes'), isNull);
    expect(StorageService.read('osman.zone_votes'), isNull);
    expect(StorageService.read('osman.custom_zones'), isNull);
    state.dispose();
  });

  test('nothing writes the dead vote keys any more', () async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();

    final state = AppState();
    // No server here, so the vote takes the offline path and is still recorded
    // for this session — but nowhere on the phone.
    final zone = state.zones.first;
    final result = await state.voteZone(zone);
    expect(result.ok, isTrue);
    expect(state.votedZoneIds, contains(zone.id));
    expect(StorageService.read('osman.votes'), isNull);
    expect(StorageService.read('osman.zone_votes'), isNull);
    state.dispose();
  });

  test('asking twice for the same area says it is recorded, not that he voted',
      () async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();

    final state = AppState();
    final first = await state.requestZone(
      name: 'New Borg el-Arab',
      landmark: 'مطروح',
    );
    expect(first.ok, isTrue);

    // The second press must not answer «أنت صوتّت للمنطقة دي قبل كده»: this is
    // a request, not a vote, and that sentence is what made the ghost look
    // alive on the home strip.
    final again = await state.requestZone(
      name: 'New Borg el-Arab',
      landmark: 'مطروح',
    );
    expect(again.ok, isFalse);
    expect(again.message, contains('مسجل عندنا'));
    expect(again.message, isNot(contains('صوّتت')));
    state.dispose();
  });
}
