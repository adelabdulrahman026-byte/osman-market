import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../services/supabase_service.dart';

/// Export the merchant's orders to an Excel sheet.
///
/// Everything here is read fresh from `orders` and `order_lines` at the moment
/// the merchant taps export — never from the list the screen is holding, so a
/// number in the file can always be traced back to a row in the database.

/// The rows the export works on: the orders in the period plus their lines,
/// keyed by order id.
class OrdersExportData {
  OrdersExportData({
    required this.orders,
    required this.lines,
    required this.from,
    required this.to,
  });

  final List<Map<String, dynamic>> orders;
  final Map<String, List<Map<String, dynamic>>> lines;
  final DateTime from;
  final DateTime to;
}

/// Reads the orders created between [from] and [to] (both inclusive, local
/// time) and their lines. Returns null when the app has no Supabase client.
Future<OrdersExportData?> fetchOrdersForExport({
  required DateTime from,
  required DateTime to,
}) async {
  final client = SupabaseService.instance.client;
  if (client == null) return null;

  final rows = await client
      .from('orders')
      .select('id, code, created_at, status, subtotal, delivery_fee, '
          'discount, total, payment_method, payment_state, driver_name, '
          'address, zone_name')
      // A card order whose money has not landed is not the market's business,
      // and the sheet is the market's: it must not show an unpaid order as a
      // row, and its totals must not count one.
      .neq('status', 'awaitingPayment')
      .gte('created_at', from.toUtc().toIso8601String())
      .lte('created_at', to.toUtc().toIso8601String())
      .order('created_at', ascending: true);

  final orders = (rows as List).cast<Map<String, dynamic>>();
  final lines = <String, List<Map<String, dynamic>>>{};
  if (orders.isNotEmpty) {
    final ids = orders.map((o) => o['id'] as String).toList();
    final lineRows = await client
        .from('order_lines')
        .select('order_id, product_name, quantity, price, status')
        .inFilter('order_id', ids);
    for (final row in (lineRows as List).cast<Map<String, dynamic>>()) {
      (lines[row['order_id'] as String] ??= <Map<String, dynamic>>[]).add(row);
    }
  }

  return OrdersExportData(
    orders: orders,
    lines: lines,
    from: from,
    to: to,
  );
}

/// The sheet's columns, in order. Arabic headers, the sheet itself is RTL.
const List<String> ordersExportHeaders = [
  'كود الطلب',
  'التاريخ',
  'الوقت',
  'اسم العميل',
  'الموبايل',
  'الصنف',
  'الكمية',
  'سعر الوحدة',
  'إجمالي الصنف',
  'الإجمالي الفرعي',
  'التوصيل',
  'الخصم',
  'الإجمالي',
  'طريقة الدفع',
  'حالة الدفع',
  'حالة الطلب',
  'الكابتن',
];

/// Builds the workbook from data already read. Pure: no network, no files.
///
/// One row per line item. The order-level money columns (subtotal, delivery,
/// discount, total) are written on the first row of each order and left empty
/// on the rest, so summing those columns in Excel gives the real total
/// instead of multiplying it by the number of items.
List<int> buildOrdersWorkbook(OrdersExportData data) {
  final book = Excel.createExcel();
  final sheet = book['الطلبات'];
  book.setDefaultSheet('الطلبات');
  sheet.isRTL = true;

  sheet.appendRow([
    for (final header in ordersExportHeaders) TextCellValue(header),
  ]);

  for (final order in data.orders) {
    final address = order['address'];
    final addressMap = address is Map ? address : const <String, dynamic>{};
    // The account that placed the order wins; the address snapshot is only
    // the fallback, because that snapshot can carry the app's placeholder.
    final accountName = '${order['customer_name'] ?? ''}'.trim();
    final accountPhone = '${order['customer_phone'] ?? ''}'.trim();
    final customerName = accountName.isNotEmpty
        ? accountName
        : '${addressMap['receiver'] ?? ''}'.trim();
    final customerPhone = accountPhone.isNotEmpty
        ? accountPhone
        : '${addressMap['phone'] ?? ''}'.trim();
    final createdAt =
        DateTime.tryParse('${order['created_at'] ?? ''}')?.toLocal();
    final orderLines = data.lines[order['id']] ?? const [];

    final money = [
      _num(order['subtotal']),
      _num(order['delivery_fee']),
      _num(order['discount']),
      _num(order['total']),
    ];

    if (orderLines.isEmpty) {
      sheet.appendRow([
        TextCellValue('${order['code'] ?? ''}'),
        TextCellValue(createdAt == null ? '' : _date(createdAt)),
        TextCellValue(createdAt == null ? '' : _time(createdAt)),
        TextCellValue(customerName),
        TextCellValue(customerPhone),
        TextCellValue(''),
        DoubleCellValue(0),
        DoubleCellValue(0),
        DoubleCellValue(0),
        DoubleCellValue(money[0]),
        DoubleCellValue(money[1]),
        DoubleCellValue(money[2]),
        DoubleCellValue(money[3]),
        TextCellValue(_paymentMethodLabel(order['payment_method'])),
        TextCellValue(_paymentStateLabel(order['payment_state'])),
        TextCellValue(_orderStatusLabel(order['status'])),
        TextCellValue('${order['driver_name'] ?? ''}'.trim()),
      ]);
      continue;
    }

    for (var i = 0; i < orderLines.length; i++) {
      final line = orderLines[i];
      final first = i == 0;
      final quantity = _num(line['quantity']);
      final price = _num(line['price']);
      sheet.appendRow([
        TextCellValue('${order['code'] ?? ''}'),
        TextCellValue(createdAt == null ? '' : _date(createdAt)),
        TextCellValue(createdAt == null ? '' : _time(createdAt)),
        TextCellValue(customerName),
        TextCellValue(customerPhone),
        TextCellValue('${line['product_name'] ?? ''}'.trim()),
        DoubleCellValue(quantity),
        DoubleCellValue(price),
        DoubleCellValue(quantity * price),
        DoubleCellValue(first ? money[0] : 0),
        DoubleCellValue(first ? money[1] : 0),
        DoubleCellValue(first ? money[2] : 0),
        DoubleCellValue(first ? money[3] : 0),
        TextCellValue(first ? _paymentMethodLabel(order['payment_method']) : ''),
        TextCellValue(first ? _paymentStateLabel(order['payment_state']) : ''),
        TextCellValue(first ? _orderStatusLabel(order['status']) : ''),
        TextCellValue(
            first ? '${order['driver_name'] ?? ''}'.trim() : ''),
      ]);
    }
  }

  book.delete('Sheet1');
  final encoded = book.encode();
  if (encoded == null) return <int>[];
  return _rightToLeft(encoded);
}

/// `excel` 4.0.6 drops the RTL flag on a freshly created workbook (its save
/// path only rewrites sheets that came out of an existing file), so the sheet
/// view is set on the saved XML. Without it Excel opens the sheet left to
/// right and the Arabic columns read backwards.
List<int> _rightToLeft(List<int> bytes) {
  final archive = ZipDecoder().decodeBytes(bytes);
  final out = Archive();
  for (final file in archive) {
    var data = file.content as List<int>;
    final name = file.name;
    if (name.startsWith('xl/worksheets/sheet') && name.endsWith('.xml')) {
      final xml = utf8.decode(data);
      if (!xml.contains('rightToLeft')) {
        final patched = xml.contains('<sheetView ')
            ? xml.replaceFirst('<sheetView ', '<sheetView rightToLeft="1" ')
            : xml.replaceFirstMapped(
                RegExp(r'<worksheet[^>]*>'),
                (m) => '${m[0]}<sheetViews>'
                    '<sheetView rightToLeft="1" workbookViewId="0"/>'
                    '</sheetViews>');
        data = utf8.encode(patched);
      }
    }
    out.addFile(ArchiveFile(name, data.length, data));
  }
  return ZipEncoder().encode(out) ?? bytes;
}

/// Asks the merchant for a period, then writes the workbook wherever they
/// pick. Returns the saved path, or null when they cancelled.
Future<String?> exportOrdersToFile(BuildContext context) async {
  final range = await showOrdersPeriodDialog(context);
  if (range == null) return null;

  final data = await fetchOrdersForExport(from: range.from, to: range.to);
  if (data == null) return null;
  if (data.orders.isEmpty) return '';

  final bytes = buildOrdersWorkbook(data);
  if (bytes.isEmpty) return '';

  final fileName = 'othman_orders_'
      '${_date(range.from).replaceAll('/', '-')}_'
      '${_date(range.to).replaceAll('/', '-')}.xlsx';
  final location = await getSaveLocation(suggestedName: fileName);
  if (location == null) return null;
  final file = XFile.fromData(
    Uint8List.fromList(bytes),
    name: fileName,
    mimeType:
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  );
  await file.saveTo(location.path);
  return location.path;
}

/// A period picked by the merchant, already widened to whole days.
class OrdersExportRange {
  const OrdersExportRange(this.from, this.to);

  /// First moment of the first day, local time.
  final DateTime from;

  /// Last moment of the last day, local time.
  final DateTime to;
}

/// The period picker: three quick ranges and a custom from/to.
Future<OrdersExportRange?> showOrdersPeriodDialog(BuildContext context) {
  return showDialog<OrdersExportRange>(
    context: context,
    builder: (_) => const _OrdersPeriodDialog(),
  );
}

class _OrdersPeriodDialog extends StatefulWidget {
  const _OrdersPeriodDialog();

  @override
  State<_OrdersPeriodDialog> createState() => _OrdersPeriodDialogState();
}

class _OrdersPeriodDialogState extends State<_OrdersPeriodDialog> {
  String _quick = 'اليوم';
  DateTime? _from;
  DateTime? _to;

  static const _quicks = ['اليوم', 'هذا الأسبوع', 'هذا الشهر', 'مدة مخصصة'];

  OrdersExportRange? _range() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (_quick) {
      case 'اليوم':
        return OrdersExportRange(
            today, DateTime(now.year, now.month, now.day, 23, 59, 59));
      case 'هذا الأسبوع':
        // Weeks start on Saturday in Egypt.
        final start = today.subtract(Duration(days: (today.weekday + 1) % 7));
        return OrdersExportRange(
            start, DateTime(now.year, now.month, now.day, 23, 59, 59));
      case 'هذا الشهر':
        return OrdersExportRange(DateTime(now.year, now.month, 1),
            DateTime(now.year, now.month, now.day, 23, 59, 59));
      default:
        final from = _from;
        final to = _to;
        if (from == null || to == null) return null;
        final start = DateTime(from.year, from.month, from.day);
        final end = DateTime(to.year, to.month, to.day, 23, 59, 59);
        if (end.isBefore(start)) return null;
        return OrdersExportRange(start, end);
    }
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? _from : _to) ?? now,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final range = _range();
    return AlertDialog(
      title: const Text('تصدير الطلبات لإكسيل'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('اختار المدة',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final quick in _quicks)
                  ChoiceChip(
                    label: Text(quick),
                    selected: _quick == quick,
                    onSelected: (_) => setState(() => _quick = quick),
                  ),
              ],
            ),
            if (_quick == 'مدة مخصصة') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickDate(isFrom: true),
                      child: Text(_from == null ? 'من تاريخ' : _date(_from!)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickDate(isFrom: false),
                      child: Text(_to == null ? 'إلى تاريخ' : _date(_to!)),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Text(
              range == null
                  ? 'اختار التاريخين الأول'
                  : 'من ${_date(range.from)} إلى ${_date(range.to)}',
              style: const TextStyle(fontSize: 11.5),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: range == null
              ? null
              : () => Navigator.of(context).pop(range),
          child: const Text('تصدير'),
        ),
      ],
    );
  }
}

double _num(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

String _date(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/'
    '${value.month.toString().padLeft(2, '0')}/'
    '${value.year}';

String _time(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}';

String _orderStatusLabel(Object? raw) {
  final name = '${raw ?? ''}';
  return OrderStatus.values
      .firstWhere((s) => s.name == name, orElse: () => OrderStatus.awaitingMerchant)
      .label;
}

String _paymentMethodLabel(Object? raw) {
  final name = '${raw ?? ''}';
  return PaymentMethod.values
      .firstWhere((m) => m.name == name, orElse: () => PaymentMethod.cash)
      .label;
}

String _paymentStateLabel(Object? raw) {
  final name = '${raw ?? ''}';
  return PaymentState.values
      .firstWhere((s) => s.name == name, orElse: () => PaymentState.none)
      .label;
}
