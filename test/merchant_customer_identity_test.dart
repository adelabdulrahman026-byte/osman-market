import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:excel/excel.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/merchant_orders_page.dart';
import 'package:osman_market/merchant/orders_export.dart';
import 'package:osman_market/merchant/state.dart';
import 'package:osman_market/models.dart';

/// The customer shown on a merchant order comes from the account that placed
/// it, not from the address snapshot. The snapshot on the live orders carries
/// the customer app's placeholder («عثمان محمد» / 01000000000) on every order,
/// so these payloads are the real rows for OSM-1008 and OSM-1009 with the two
/// fields the merchant function will add.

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

/// The address snapshot exactly as it sits on the live orders today.
const _placeholderAddress = {
  'id': '1797123009198730_8348',
  'lat': 31.233816961795227,
  'lng': 29.948788820060173,
  'zone': 'سبورتينج',
  'floor': '7',
  'label': 'tes',
  'notes': '',
  'phone': '01000000000',
  'details': 'yyy',
  'has_pin': true,
  'building': '6',
  'receiver': 'عثمان محمد',
  'apartment': '5',
};

Map<String, dynamic> _orderJson({
  required String id,
  required String code,
  required double subtotal,
  required double total,
  required String status,
  required int minutesAgo,
  bool withCustomer = true,
}) =>
    {
      'id': id,
      'code': code,
      'status': status,
      'subtotal': subtotal,
      'vat_amount': 0,
      'vat_added': 0,
      'delivery_fee': total - subtotal,
      'discount': 0,
      'total': total,
      'payment_method': 'cash',
      'payment_state': 'cashOnDelivery',
      'driver_name': '',
      'note': '',
      'address': _placeholderAddress,
      'zone': 'سبورتينج',
      'created_at':
          DateTime.now().subtract(Duration(minutes: minutesAgo)).toIso8601String(),
      'eta_minutes': 25,
      'lines': [
        {
          'id': 'line-$id',
          'product_id': 'p-test',
          'product_name': 'test',
          'quantity': 1,
          'price': subtotal,
          'status': 'ok',
          'emoji': '🛒',
          'unit': 'قطعة',
        },
      ],
      if (withCustomer) 'customer_name': 'abo',
      if (withCustomer) 'customer_phone': '01278290595',
    };

Order _order(Map<String, dynamic> json) => Order.fromJson(json, const []);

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

  test('the account wins over the address placeholder', () {
    final order = _order(_orderJson(
      id: 'o-1009',
      code: 'OSM-1009',
      subtotal: 50,
      total: 65,
      status: 'awaitingMerchant',
      minutesAgo: 2,
    ));
    expect(order.address.receiver, 'عثمان محمد');
    expect(order.address.phone, '01000000000');
    expect(order.customerDisplayName, 'abo');
    expect(order.customerDisplayPhone, '01278290595');
  });

  test('an order with no customer fields still shows the snapshot', () {
    final order = _order(_orderJson(
      id: 'o-old',
      code: 'OSM-9000',
      subtotal: 50,
      total: 65,
      status: 'delivered',
      minutesAgo: 5000,
      withCustomer: false,
    ));
    expect(order.customerDisplayName, 'عثمان محمد');
    expect(order.customerDisplayPhone, '01000000000');
  });

  test('the export writes the account, not the placeholder', () {
    final withAccount = _order(_orderJson(
      id: 'o-1008',
      code: 'OSM-1008',
      subtotal: 4,
      total: 19,
      status: 'awaitingMerchant',
      minutesAgo: 3,
    ));
    final withoutAccount = _order(_orderJson(
      id: 'o-old',
      code: 'OSM-9000',
      subtotal: 4,
      total: 19,
      status: 'delivered',
      minutesAgo: 5000,
      withCustomer: false,
    ));
    final data = OrdersExportData(
      from: DateTime.now().subtract(const Duration(days: 30)),
      to: DateTime.now(),
      orders: [
        {
          'id': withAccount.id,
          'code': withAccount.code,
          'created_at': withAccount.createdAt.toIso8601String(),
          'status': 'awaitingMerchant',
          'subtotal': 4.0,
          'delivery_fee': 15.0,
          'discount': 0.0,
          'total': 19.0,
          'payment_method': 'cash',
          'payment_state': 'cashOnDelivery',
          'customer_name': withAccount.customerDisplayName,
          'customer_phone': withAccount.customerDisplayPhone,
          'address': _placeholderAddress,
        },
        {
          'id': withoutAccount.id,
          'code': withoutAccount.code,
          'created_at': withoutAccount.createdAt.toIso8601String(),
          'status': 'delivered',
          'subtotal': 4.0,
          'delivery_fee': 15.0,
          'discount': 0.0,
          'total': 19.0,
          'payment_method': 'cash',
          'payment_state': 'cashOnDelivery',
          'address': _placeholderAddress,
        },
      ],
      lines: const {},
    );
    final book = buildOrdersWorkbook(data);
    final sheet = Excel.decodeBytes(book).tables['الطلبات']!;
    String text(int row, int col) {
      final v = sheet.rows[row][col]?.value;
      if (v is TextCellValue) return v.value.text ?? '';
      return '$v';
    }

    // Columns: 3 = name, 4 = phone.
    expect(text(1, 3), 'abo');
    expect(text(1, 4), '01278290595');
    // The old order keeps its snapshot as the fallback.
    expect(text(2, 3), 'عثمان محمد');
    expect(text(2, 4), '01000000000');
  });

  testWidgets('merchant order screen shows the real customer', (tester) async {
    await tester.runAsync(fonts);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    MerchantState.instance.orders = [
      _order(_orderJson(
        id: 'o-1009',
        code: 'OSM-1009',
        subtotal: 50,
        total: 65,
        status: 'awaitingMerchant',
        minutesAgo: 2,
      )),
      _order(_orderJson(
        id: 'o-1008',
        code: 'OSM-1008',
        subtotal: 4,
        total: 19,
        status: 'awaitingMerchant',
        minutesAgo: 4,
      )),
    ];
    MerchantState.instance.notifyForTest();
    addTearDown(MerchantState.instance.stopLiveOrders);
    addTearDown(() => MerchantState.instance.orders = []);

    await tester.pumpWidget(_page());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('abo'), findsWidgets);
    expect(find.text('01278290595'), findsWidgets);
    expect(find.text('عثمان محمد'), findsNothing);
    expect(find.text('01000000000'), findsNothing);
    await snap(tester, 'merchant_customer_real');

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  test('a masked number is not dialable, a full one is', () {
    final full = _order(_orderJson(
        id: 'o-1009', code: 'OSM-1009', subtotal: 50, total: 65,
        status: 'awaitingMerchant', minutesAgo: 2));
    expect(full.customerPhoneDialable, isTrue);

    final masked = _order({
      ..._orderJson(
          id: 'o-1009', code: 'OSM-1009', subtotal: 50, total: 65,
          status: 'awaitingMerchant', minutesAgo: 2),
      'customer_phone': '012****0595',
    });
    expect(masked.customerDisplayPhone, '012****0595');
    expect(masked.customerPhoneDialable, isFalse);
  });

  testWidgets('masked staff see the number but no dial button', (tester) async {
    await tester.runAsync(fonts);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    MerchantState.instance.orders = [
      _order({
        ..._orderJson(
            id: 'o-1009', code: 'OSM-1009', subtotal: 50, total: 65,
            status: 'awaitingMerchant', minutesAgo: 2),
        'customer_phone': '012****0595',
        'address': {..._placeholderAddress, 'phone': '010****0000'},
      }),
    ];
    MerchantState.instance.notifyForTest();
    addTearDown(MerchantState.instance.stopLiveOrders);
    addTearDown(() => MerchantState.instance.orders = []);

    await tester.pumpWidget(_page());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('012****0595'), findsWidgets);
    expect(find.byIcon(Icons.call_rounded), findsNothing);
    await snap(tester, 'merchant_customer_masked');

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
