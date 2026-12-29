import 'pump_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/main_delivery.dart' as delivery;
import 'package:osman_market/merchant/merchant_main.dart';
import 'package:osman_market/delivery/delivery_main.dart';
import 'package:osman_market/pages/auth_page.dart';
import 'package:osman_market/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });
  testWidgets('delivery entry opens captain password login, not customer',
      (tester) async {
    delivery.main();
    await tester.pump();
    await tester.settleFor();
    expect(find.byType(DeliveryApp), findsOneWidget);
    expect(find.byType(MerchantApp), findsNothing);
    expect(find.byType(AuthPage), findsNothing);
    // The captain sign-in is the customer app's screen now, with its own words.
    expect(find.textContaining('دخول الكابتن'), findsOneWidget);
    expect(find.text('كلمة المرور'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor();
  });
}
