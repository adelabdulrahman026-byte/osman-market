import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/merchant_orders_page.dart';
import 'package:osman_market/merchant/state.dart';
import 'package:osman_market/models.dart';

/// Phone-width proof that the two order chips are on the split layout, that
/// the list opens on live orders only, and that switching to كل الطلبات keeps
/// الشغال counting live orders.

String _materialIconsPath() {
  const rel = 'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  final roots = <String?>[
    Platform.environment['FLUTTER_ROOT'],
    Platform.environment['HOME'] == null
        ? null
        : '${Platform.environment['HOME']}/work/flutter',
  ];
  for (final root in roots) {
    if (root == null || root.isEmpty) continue;
    final candidate = File('$root/$rel');
    if (candidate.existsSync()) return candidate.path;
  }
  final exe = Platform.resolvedExecutable;
  final fromExe = File('${File(exe).parent.parent.path}/$rel');
  if (fromExe.existsSync()) return fromExe.path;
  return '';
}

Future<void> fonts() async {
  Future<ByteData> f(String p) async =>
      ByteData.view(Uint8List.fromList(await File(p).readAsBytes()).buffer);
  final one = FontLoader('Tajawal');
  for (final w in ['Regular', 'Medium', 'Bold', 'ExtraBold', 'Black']) {
    one.addFont(f('assets/fonts/Tajawal-$w.ttf'));
  }
  await one.load();
  final iconPath = _materialIconsPath();
  if (iconPath.isNotEmpty) {
    final m = FontLoader('MaterialIcons')..addFont(f(iconPath));
    await m.load();
  }
}

final _shotKey = GlobalKey();

Future<void> snap(WidgetTester tester, String name) async {
  Directory('/tmp/preview').createSync(recursive: true);
  await tester.pump(const Duration(milliseconds: 60));
  await tester.runAsync(() async {
    final boundary =
        _shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await boundary.toImage(pixelRatio: 3.0);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/preview/$name.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Product _product(String id, String name, double price) => Product(
      id: id,
      name: name,
      subtitle: 'كيلو',
      price: price,
      unit: 'كيلو',
      categoryId: 'cat-1',
      emoji: '🍎',
      tint: const Color(0xFFEFE7D8),
    );

Order _order({
  required String id,
  required String code,
  required OrderStatus status,
  required int minutesAgo,
  required String receiver,
  required String phone,
  required double total,
  String driver = '',
}) =>
    Order(
      id: id,
      code: code,
      lines: [
        CartLine(product: _product('p-$id', 'تفاح أحمر', total / 2), quantity: 2),
      ],
      subtotal: total,
      deliveryFee: 15,
      discount: 0,
      total: total + 15,
      paymentMethod: PaymentMethod.cash,
      paymentState: PaymentState.cashOnDelivery,
      status: status,
      createdAt: DateTime.now().subtract(Duration(minutes: minutesAgo)),
      address: Address(
        label: 'البيت',
        details: 'شارع ٩، سبورتينج',
        zoneName: 'سبورتينج',
        receiver: receiver,
        phone: phone,
      ),
      zoneName: 'سبورتينج',
      etaMinutes: 30,
      driverName: driver,
    );

final _orders = <Order>[
  _order(
    id: 'o-1',
    code: 'OSM-3001',
    status: OrderStatus.awaitingMerchant,
    minutesAgo: 2,
    receiver: 'منى حسن',
    phone: '01011112222',
    total: 120,
  ),
  _order(
    id: 'o-2',
    code: 'OSM-3002',
    status: OrderStatus.preparing,
    minutesAgo: 25,
    receiver: 'سامح عبد الله',
    phone: '01099998888',
    total: 260,
  ),
  _order(
    id: 'o-3',
    code: 'OSM-3003',
    status: OrderStatus.delivered,
    minutesAgo: 240,
    receiver: 'هدى فتحي',
    phone: '01055556666',
    total: 90,
    driver: 'أحمد',
  ),
];

Widget _page() => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (context, child) => MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        ),
      ),
      home: Center(
        child: SizedBox(
          width: 390,
          height: 844,
          child: RepaintBoundary(
            key: _shotKey,
            child: const MerchantOrdersPage(),
          ),
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('orders chips on the phone split layout', (tester) async {
    await tester.runAsync(fonts);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    // The screen reads its orders from the state; the test seeds them there.
    MerchantState.instance.orders = List<Order>.from(_orders);
    MerchantState.instance.notifyForTest();
    addTearDown(MerchantState.instance.stopLiveOrders);
    addTearDown(() => MerchantState.instance.orders = []);

    await tester.pumpWidget(_page());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    // Default: live orders only, and both chips are on screen.
    expect(find.text('الشغال (2)'), findsOneWidget);
    expect(find.text('كل الطلبات (3)'), findsOneWidget);
    expect(find.text('OSM-3001'), findsWidgets);
    expect(find.text('OSM-3003'), findsNothing);
    await snap(tester, 'orders_chips_split_live');

    await tester.tap(find.text('كل الطلبات (3)'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    // كل الطلبات brings the finished one back, الشغال still counts the live.
    expect(find.text('كل الطلبات (3)'), findsOneWidget);
    expect(find.text('الشغال (2)'), findsOneWidget);
    expect(find.text('OSM-3003'), findsWidgets);
    await snap(tester, 'orders_chips_split_all');

    // The choice is remembered for the session, not just this widget.
    expect(OrdersListFilter.onlyActive, isFalse);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
