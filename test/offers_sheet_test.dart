import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/pages/app_shell.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:osman_market/widgets/offers_sheet.dart';
import 'pump_helper.dart';

/// The offers sheet and the slim bar: only when the market has an active offer,
/// the sheet by itself once a calendar day, the bar any time.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  final offer = <String, dynamic>{
    'id': 'offer-1',
    'title': 'خصم ٢٥٪ على أول طلب',
    'body': 'لحد آخر الشهر',
    'emoji': '🎁',
  };

  test('the sheet is due once per calendar day, and only with an offer', () {
    final state = AppState()..phase = AppPhase.ready;
    expect(state.offersSheetDue, isFalse, reason: 'no offer, never due');
    state.setServerOffersForTest([offer]);
    expect(state.offersSheetDue, isTrue);
    state.markOffersSheetShown();
    expect(state.offersSheetDue, isFalse, reason: 'shown today');
  });

  testWidgets('the bar shows with an offer and opens the sheet',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final state = AppState()..phase = AppPhase.ready;
    state.setServerOffersForTest([offer]);
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const AppShell(),
      ),
    ));
    await tester.settleFor(900);
    expect(find.text('خصم ٢٥٪ على أول طلب'), findsWidgets);
    await tester.tap(find.text('خصم ٢٥٪ على أول طلب').last);
    await tester.settleFor(700);
    expect(find.byType(OffersSheet), findsOneWidget);
    expect(find.text('اطلب الان'), findsOneWidget);
  });

  testWidgets('no offer means no bar and no sheet', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final state = AppState()..phase = AppPhase.ready;
    state.setServerOffersForTest(const []);
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const AppShell(),
      ),
    ));
    await tester.settleFor(900);
    expect(find.byType(OffersSheet), findsNothing);
    expect(find.text('اطلب الان'), findsNothing);
  });
}
