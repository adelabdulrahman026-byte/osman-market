// The offer card said «منطقة غير معروفة» and «مدفوع بالفعل — مفيش كاش» on a
// real cash order, because it drew job?.zone and a cash line only when it had
// the order, and it never had it: the offered order was not in `mine` yet.
//
// These tests hold both halves: with the order it shows the order's own zone
// and the cash it will collect; without it, it says it is fetching and claims
// nothing about the money.
//
// Every value here is a fixture. The zone, the code and the amount are invented
// and are not his money.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/delivery/offer_card.dart';
import 'package:osman_market/delivery/state.dart';

/// Fixture order: cash, a real zone in the payload, invented numbers.
DeliveryJob _cashJob() => DeliveryJob(
      id: 'order-1',
      code: 'OSM-1001',
      status: 'onTheWay',
      total: 178,
      paymentMethod: 'cash',
      paymentState: 'none',
      zone: 'سموحة',
      address: const {'details': '14 شارع فوزي معاذ'},
      note: '',
      createdAt: DateTime(2026, 12, 15, 12),
      customerName: 'أحمد سامي',
      customerPhone: '01001234567',
      lines: const [],
    );

Future<void> _pumpCard(WidgetTester tester, DriverOffer offer) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Center(
        child: SingleChildScrollView(child: DriverOfferCard(offer: offer)),
      ),
    ),
  ));
}

void main() {
  testWidgets('the card shows the order\'s own zone and the cash to collect',
      (tester) async {
    await _pumpCard(
      tester,
      DriverOffer(
        id: 'offer-1',
        orderId: 'order-1',
        expiresAt: DateTime.now().add(const Duration(seconds: 55)),
        job: _cashJob(),
      ),
    );

    expect(find.text('سموحة'), findsOneWidget);
    expect(find.text('تحصيل كاش 178 ج.م عند التسليم'), findsOneWidget);
    expect(find.text('مدفوع بالفعل — مفيش كاش'), findsNothing);
    expect(find.text('منطقة غير معروفة'), findsNothing);

    // Take the countdown ticker down with the card.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('with no order it says it is fetching and claims no cash',
      (tester) async {
    await _pumpCard(
      tester,
      DriverOffer(
        id: 'offer-2',
        orderId: 'order-1',
        expiresAt: DateTime.now().add(const Duration(seconds: 55)),
      ),
    );

    expect(find.text('بنجيب تفاصيل الطلب…'), findsOneWidget);
    expect(find.text('مدفوع بالفعل — مفيش كاش'), findsNothing);
    expect(find.text('منطقة غير معروفة'), findsNothing);

    await tester.pumpWidget(const SizedBox());
  });
}
