// The owner's messages tab: one tap to the customer inbox, with the unread
// count on the icon and no badge once everything is read.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/inbox_door.dart';
import 'package:osman_market/merchant/merchant_dashboard_page.dart';
import 'package:osman_market/merchant/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the messages tab shows the unread count and drops it when read',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    MerchantState.instance.products = [];
    MerchantState.instance.orders = [];
    MerchantInboxFeed.instance.setUnreadForTests(4);

    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(isMerchant: true),
      home: const MerchantDashboard(),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    // The count rides the tab, visible without opening anything.
    expect(find.widgetWithText(Badge, '4'), findsOneWidget);

    // One tap reaches the inbox: the last «الرسائل» on screen is the tab; the
    // one above it is the door in the orders header, which stays as it was.
    await tester.tap(find.text('الرسائل').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('رسائل العملاء'), findsOneWidget);

    // Read them all: the count goes, the tab stays.
    MerchantInboxFeed.instance.setUnreadForTests(0);
    await tester.pump();
    expect(find.widgetWithText(Badge, '4'), findsNothing);

    // Beyond nine a number would squeeze the icon, so it becomes a dot, the
    // same rule the bell uses.
    MerchantInboxFeed.instance.setUnreadForTests(12);
    await tester.pump();
    expect(find.text('12'), findsNothing);
  });
}
