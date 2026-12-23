import 'pump_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/app_shell.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/widgets/ui.dart';

void main() {
  testWidgets('last-delivery rating cannot be skipped but closes after save',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();
    final state = AppState();
    state.orders.add(Order(
        id: 'mandatory-test',
        code: 'OM-TEST',
        lines: [],
        subtotal: 0,
        deliveryFee: 0,
        discount: 0,
        total: 0,
        paymentMethod: PaymentMethod.cash,
        paymentState: PaymentState.none,
        status: OrderStatus.delivered,
        createdAt: DateTime.now(),
        address: demoAddress,
        zoneName: '',
        etaMinutes: 0,
        driverName: 'كابتن تجريبي'));
    await tester.pumpWidget(
        AppScope(state: state, child: const MaterialApp(home: AppShell())));
    await tester.settleFor();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('مش دلوقتي'), findsNothing);
    await tester.tapAt(const Offset(1, 1));
    await tester.settleFor();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.settleFor();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.byTooltip('٥ من ٥'));
    await tester.pump();
    await tester.ensureVisible(find.text('إرسال التقييم'));
    await tester.tap(find.widgetWithText(PrimaryButton, 'إرسال التقييم'));
    await tester.settleFor();
    expect(StorageService.read('rating.mandatory-test'), '5');
    expect(find.byType(Dialog), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
}
