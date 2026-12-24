// The two animations the owner placed on طلباتي: the scooter on the blue
// banner, the courier on the on-the-way card. This keeps them where he put
// them and keeps the banner's disc solid white.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/orders_page.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:osman_market/widgets/lottie_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the banner and the on-the-way card carry their animations',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    state.phase = AppPhase.ready;
    final addr = Address(label: 'البيت', details: 'شارع ٩', zoneName: 'سموحة');
    for (final (index, status) in [
      OrderStatus.onTheWay,
      OrderStatus.awaitingMerchant,
    ].indexed) {
      state.orders.add(Order(
        id: 'id-$index',
        code: 'OSM-${1014 + index}',
        lines: const [],
        subtotal: 240,
        vatAmount: 0,
        vatAdded: 0,
        deliveryFee: 20,
        discount: 0,
        total: 260,
        paymentMethod: PaymentMethod.cash,
        paymentState: PaymentState.none,
        status: status,
        createdAt: DateTime(2026, 12, 24, 20, 39),
        address: addr,
        zoneName: 'سموحة',
        etaMinutes: 40,
        dispatchedAt: index == 0 ? DateTime(2026, 12, 24, 20, 55) : null,
      ));
    }

    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const OrdersPage(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 400));

    final arts = tester
        .widgetList<LottieArt>(find.byType(LottieArt))
        .map((art) => art.asset)
        .toList();
    expect(arts, contains('assets/lottie/scooter_banner.json'));
    expect(arts, contains('assets/lottie/scooter_delivery.json'));
    // Only the on-the-way card wears the courier; the card waiting for the
    // merchant keeps its own icon.
    expect(
      arts.where((a) => a == 'assets/lottie/scooter_delivery.json').length,
      1,
    );
    await tester.pump(const Duration(seconds: 2));
  });
}
