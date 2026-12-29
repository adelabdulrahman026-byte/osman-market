import 'pump_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/main_merchant.dart' as merchant;
import 'package:osman_market/merchant/merchant_main.dart';
import 'package:osman_market/delivery/delivery_main.dart';
import 'package:osman_market/pages/auth_page.dart';
import 'package:osman_market/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });
  testWidgets('merchant entry opens merchant password login, not customer',
      (tester) async {
    merchant.main();
    await tester.pump();
    await tester.settleFor();
    expect(find.byType(MerchantApp), findsOneWidget);
    expect(find.byType(DeliveryApp), findsNothing);
    expect(find.byType(AuthPage), findsNothing);
    // The merchant sign-in is the customer app's screen now, with its own
    // words: it still has to be the merchant login and not the customer one.
    expect(find.textContaining('دخول المتجر'), findsOneWidget);
    expect(find.text('كلمة المرور'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor();
  });
}
