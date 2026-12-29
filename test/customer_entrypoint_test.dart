import 'pump_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/main.dart' as customer;
import 'package:osman_market/merchant/merchant_main.dart';
import 'package:osman_market/delivery/delivery_main.dart';
import 'package:osman_market/pages/auth_page.dart';
import 'package:osman_market/services/storage_service.dart';

void main() {
  setUp(() {
    // The app opens in the phone's language. This test is about which app
    // opens, not which language, so it pins Arabic to keep its own words.
    SharedPreferences.setMockInitialValues({'app_language': 'ar'});
    StorageService.resetForTests();
  });
  testWidgets('default entry opens customer welcome, not staff login',
      (tester) async {
    customer.main();
    await tester.pump();
    await tester.settleFor();
    expect(find.byType(customer.OsmanMarketApp), findsOneWidget);
    expect(find.byType(MerchantApp), findsNothing);
    expect(find.byType(DeliveryApp), findsNothing);
    expect(find.byType(AuthPage), findsOneWidget);
    // Design 2: the heading and the primary button share the same label.
    expect(find.text('تسجيل الدخول'), findsNWidgets(2));
    expect(find.byType(TextField), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor();
  });
}
