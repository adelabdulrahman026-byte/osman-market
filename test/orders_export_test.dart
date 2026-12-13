import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/merchant/orders_export.dart';

/// The workbook is built from data, so the test builds data that looks like
/// what `orders` + `order_lines` return and checks the sheet cell by cell.
OrdersExportData _data() => OrdersExportData(
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 13, 23, 59, 59),
      orders: [
        {
          'id': 'o1',
          'code': 'OSM-2001',
          'created_at': '2026-12-13T10:15:00+00:00',
          'status': 'delivered',
          'subtotal': 160.0,
          'delivery_fee': 15.0,
          'discount': 5.0,
          'total': 170.0,
          'payment_method': 'cash',
          'payment_state': 'cashOnDelivery',
          'driver_name': 'أحمد',
          'address': {'receiver': 'منى حسن', 'phone': '01011112222'},
        },
        {
          'id': 'o2',
          'code': 'OSM-2002',
          'created_at': '2026-12-13T12:40:00+00:00',
          'status': 'preparing',
          'subtotal': 55.0,
          'delivery_fee': 10.0,
          'discount': 0.0,
          'total': 65.0,
          'payment_method': 'wallet',
          'payment_state': 'captured',
          'driver_name': null,
          'address': {'receiver': 'سامح', 'phone': '01099998888'},
        },
      ],
      lines: {
        'o1': [
          {'order_id': 'o1', 'product_name': 'بيض بلدي', 'quantity': 2, 'price': 65.0},
          {'order_id': 'o1', 'product_name': 'لبن جهينة', 'quantity': 1, 'price': 30.0},
        ],
        'o2': [
          {'order_id': 'o2', 'product_name': 'عيش فينو', 'quantity': 5, 'price': 11.0},
        ],
      },
    );

String _text(Sheet sheet, int row, int col) {
  final value = sheet.rows[row][col]?.value;
  if (value is TextCellValue) return value.value.text ?? '';
  if (value is IntCellValue) return '${value.value}';
  if (value is DoubleCellValue) return '${value.value}';
  return '';
}

num _number(Sheet sheet, int row, int col) {
  final value = sheet.rows[row][col]?.value;
  if (value is IntCellValue) return value.value;
  if (value is DoubleCellValue) return value.value;
  throw TestFailure(
      'cell ($row,$col) is not a number: ${sheet.rows[row][col]?.value}');
}

void main() {
  late Sheet sheet;

  setUpAll(() {
    final bytes = buildOrdersWorkbook(_data());
    expect(bytes, isNotEmpty);
    final book = Excel.decodeBytes(bytes);
    expect(book.tables.keys, contains('الطلبات'));
    sheet = book.tables['الطلبات']!;
  });

  test('one sheet, Arabic headers, right to left', () {
    expect(sheet.isRTL, isTrue);
    for (var col = 0; col < ordersExportHeaders.length; col++) {
      expect(_text(sheet, 0, col), ordersExportHeaders[col]);
    }
  });

  test('one row per line item', () {
    // 1 header + 2 lines of OSM-2001 + 1 line of OSM-2002.
    expect(sheet.rows.length, 4);
    expect(_text(sheet, 1, 0), 'OSM-2001');
    expect(_text(sheet, 2, 0), 'OSM-2001');
    expect(_text(sheet, 3, 0), 'OSM-2002');
    expect(_text(sheet, 1, 5), 'بيض بلدي');
    expect(_text(sheet, 2, 5), 'لبن جهينة');
    expect(_text(sheet, 3, 5), 'عيش فينو');
  });

  test('quantities and money are numbers, not text', () {
    expect(_number(sheet, 1, 6), 2); // quantity
    expect(_number(sheet, 1, 7), 65); // unit price
    expect(_number(sheet, 1, 8), 130); // line total
    expect(_number(sheet, 3, 6), 5);
    expect(_number(sheet, 3, 8), 55);
  });

  test('order money sits on the first line only, so sums stay right', () {
    expect(_number(sheet, 1, 9), 160); // subtotal
    expect(_number(sheet, 1, 10), 15); // delivery
    expect(_number(sheet, 1, 11), 5); // discount
    expect(_number(sheet, 1, 12), 170); // total
    expect(_number(sheet, 2, 9), 0);
    expect(_number(sheet, 2, 12), 0);
    expect(_number(sheet, 3, 12), 65);
  });

  test('customer, payment, state and driver are filled in Arabic', () {
    expect(_text(sheet, 1, 3), 'منى حسن');
    expect(_text(sheet, 1, 4), '01011112222');
    expect(_text(sheet, 1, 13), 'الدفع عند الاستلام');
    expect(_text(sheet, 1, 14), 'كاش عند الاستلام');
    expect(_text(sheet, 1, 15), 'تم التوصيل');
    expect(_text(sheet, 1, 16), 'أحمد');

    expect(_text(sheet, 3, 3), 'سامح');
    expect(_text(sheet, 3, 13), 'محفظة إلكترونية');
    expect(_text(sheet, 3, 14), 'تم الخصم');
    expect(_text(sheet, 3, 15), 'جاري التجهيز');
    expect(_text(sheet, 3, 16), '');
  });

  test('the date column is the order day', () {
    expect(_text(sheet, 1, 1), '13/12/2026');
    expect(_text(sheet, 1, 2), isNotEmpty);
  });

  test('an order with no lines still appears once', () {
    final data = OrdersExportData(
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 13),
      orders: [
        {
          'id': 'o3',
          'code': 'OSM-2003',
          'created_at': '2026-12-13T09:00:00+00:00',
          'status': 'cancelled',
          'subtotal': 40.0,
          'delivery_fee': 10.0,
          'discount': 0.0,
          'total': 50.0,
          'payment_method': 'card',
          'payment_state': 'refunded',
          'address': {'receiver': 'هدى', 'phone': '01055556666'},
        },
      ],
      lines: const {},
    );
    final book = Excel.decodeBytes(buildOrdersWorkbook(data));
    final only = book.tables['الطلبات']!;
    expect(only.rows.length, 2);
    expect(_text(only, 1, 0), 'OSM-2003');
    expect(_text(only, 1, 5), '');
    expect(_text(only, 1, 15), 'ملغي');
    expect(_text(only, 1, 14), 'تم الاسترجاع');
  });
}
