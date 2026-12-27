// A notification the shop wrote says where it opens. Tapping it in the
// notifications list must land there, not on the home screen, and a destination
// that no longer exists must fall back to the home screen rather than a blank
// one.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/notifications_page.dart';
import 'package:osman_market/pages/product_page.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    LanguageController.instance.setForTests(AppLang.ar);
  });

  Future<AppState> pumpNotifications(WidgetTester tester,
      {required String kind, String? id, String? link}) async {
    await StorageService.init();
    final state = AppState();
    state.notifications.insert(
      0,
      AppNotification(
        id: 'n1',
        title: 'عرض الفاكهة',
        body: 'خصم ٤٠٪ النهارده',
        createdAt: DateTime.now(),
        kind: NotificationKind.offer,
        destinationKind: kind,
        destinationId: id,
        linkUrl: link,
      ),
    );
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: const NotificationsPage(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    return state;
  }

  testWidgets('a product notification opens that product', (tester) async {
    final state = await pumpNotifications(tester,
        kind: 'product', id: demoProducts.first.id);
    final product = state.productForId(demoProducts.first.id);
    expect(product, isNotNull);

    await tester.tap(find.text('عرض الفاكهة'));
    await tester.pumpAndSettle();

    expect(find.byType(ProductPage), findsOneWidget);
    expect(find.text(product!.displayName), findsWidgets);
    state.dispose();
  });

  testWidgets('a product that is gone falls back to the home screen',
      (tester) async {
    final state =
        await pumpNotifications(tester, kind: 'product', id: 'gone-forever');

    await tester.tap(find.text('عرض الفاكهة'));
    await tester.pumpAndSettle();

    // No product page, and the list is still what the customer sees.
    expect(find.byType(ProductPage), findsNothing);
    expect(find.byType(NotificationsPage), findsOneWidget);
    state.dispose();
  });

  testWidgets('a link notification with no usable address falls back home',
      (tester) async {
    final state = await pumpNotifications(tester, kind: 'link', link: 'nope');

    await tester.tap(find.text('عرض الفاكهة'));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsPage), findsOneWidget);
    state.dispose();
  });
}
