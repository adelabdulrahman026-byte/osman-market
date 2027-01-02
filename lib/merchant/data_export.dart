import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:file_selector/file_selector.dart';

import '../services/supabase_service.dart';

/// تصدير إكسيل لشاشات البيانات (العملاء، سجل الحركة، الموظفين).
///
/// نفس طريقة تصدير الطلبات بالظبط: نفس المكتبة، نفس اتجاه الورقة من اليمين
/// للشمال، ونفس نافذة الحفظ — فالملف بيتفتح في إكسيل بنفس الشكل.
///
/// اللي بيتصدّر هو اللي الشاشة شايفاه: العملاء بالفترة المختارة، وسجل الحركة
/// بالفلتر الحالي، والموظفين بالصلاحيات الظاهرة.

/// ورقة واحدة جاهزة: عنوانها، أعمدتها، وصفوفها.
class ExportSheet {
  ExportSheet({required this.name, required this.headers, required this.rows});

  final String name;
  final List<String> headers;
  final List<List<CellValue?>> rows;
}

/// عميل واحد في ملف العملاء.
class CustomerExportRow {
  const CustomerExportRow({
    required this.name,
    required this.phone,
    required this.orders,
    required this.total,
    this.lastOrderAt,
  });

  final String name;
  final String phone;
  final int orders;
  final double total;
  final DateTime? lastOrderAt;
}

/// يبني الملف من ورقة أو أكتر. بيرجع فاضي لو مفيش صفوف خالص.
List<int> buildWorkbook(List<ExportSheet> sheets) {
  final book = Excel.createExcel();
  var wrote = false;
  for (final sheet in sheets) {
    if (sheet.rows.isEmpty) continue;
    final ws = book[sheet.name];
    ws.appendRow([for (final h in sheet.headers) TextCellValue(h)]);
    for (final row in sheet.rows) {
      ws.appendRow(row);
    }
    wrote = true;
  }
  book.delete('Sheet1');
  if (!wrote) return <int>[];
  final encoded = book.encode();
  if (encoded == null) return <int>[];
  return _rightToLeft(encoded);
}

/// نفس معالجة ملف الطلبات: `excel` بتسيب علم الاتجاه من اليمين للشمال على
/// الملف الجديد، فبنكتبه في XML الورقة بعد الحفظ.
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

/// يسأل فين يتحفظ، ويكتب الملف. بيرجع المسار، أو null لو المستخدم لغى، أو
/// نص فاضي لو مفيش بيانات.
Future<String?> _saveWorkbook(
    String fileName, List<int> bytes, String emptyMessage) async {
  if (bytes.isEmpty) return '';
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

String exportDate(DateTime value) => '${value.day.toString().padLeft(2, '0')}/'
    '${value.month.toString().padLeft(2, '0')}/'
    '${value.year}';

String exportTime(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}';

String exportStamp(DateTime value) =>
    '${value.year}${value.month.toString().padLeft(2, '0')}'
    '${value.day.toString().padLeft(2, '0')}_'
    '${value.hour.toString().padLeft(2, '0')}'
    '${value.minute.toString().padLeft(2, '0')}';

double _money(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

/// العملاء: ورقة بالعملاء وإجمالياتهم، وورقة بمعاملاتهم في نفس الفترة.
///
/// المعاملات بتتقرأ من قاعدة البيانات بنفس الفترة اللي على الشاشة، فالمبلغ
/// اللي في الملف هو اللي العميل شايفه مش رقم محسوب في التطبيق.
Future<String?> exportCustomersToFile({
  required DateTime from,
  required DateTime to,
  required List<CustomerExportRow> customers,
}) async {
  if (customers.isEmpty) return '';

  final sheets = <ExportSheet>[
    ExportSheet(
      name: 'العملاء',
      headers: const [
        'العميل',
        'الموبايل',
        'عدد الطلبات',
        'الإجمالي',
        'آخر طلب',
      ],
      rows: [
        for (final c in customers)
          [
            TextCellValue(c.name),
            TextCellValue(c.phone),
            DoubleCellValue(c.orders.toDouble()),
            DoubleCellValue(c.total),
            TextCellValue(c.lastOrderAt == null
                ? ''
                : '${exportDate(c.lastOrderAt!)} ${exportTime(c.lastOrderAt!)}'),
          ],
      ],
    ),
  ];

  final client = SupabaseService.instance.client;
  if (client != null) {
    final rows = await client
        .from('orders')
        .select('id, code, created_at, status, total, user_id, address')
        .gte('created_at', from.toUtc().toIso8601String())
        .lte('created_at', to.toUtc().toIso8601String())
        .order('created_at', ascending: false);
    final orders = (rows as List).cast<Map<String, dynamic>>();

    final names = <String, String>{};
    final ids = orders
        .map((o) => o['user_id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();
    if (ids.isNotEmpty) {
      final people = await client
          .from('profiles')
          .select('id, name, phone')
          .inFilter('id', ids);
      for (final p in (people as List).cast<Map<String, dynamic>>()) {
        names['${p['id']}'] =
            '${p['name'] ?? ''}'.trim().isEmpty ? 'عميل' : '${p['name']}'.trim();
      }
    }

    sheets.add(ExportSheet(
      name: 'المعاملات',
      headers: const [
        'كود الطلب',
        'التاريخ',
        'الوقت',
        'العميل',
        'الإجمالي',
        'الحالة',
        'العنوان',
      ],
      rows: [
        for (final o in orders)
          [
            TextCellValue('${o['code'] ?? ''}'),
            TextCellValue(_stampOf(o['created_at'])?.$1 ?? ''),
            TextCellValue(_stampOf(o['created_at'])?.$2 ?? ''),
            TextCellValue(names['${o['user_id']}'] ?? 'عميل'),
            DoubleCellValue(_money(o['total'])),
            TextCellValue('${o['status'] ?? ''}'),
            TextCellValue('${o['address'] ?? ''}'.trim()),
          ],
      ],
    ));
  }

  final bytes = buildWorkbook(sheets);
  return _saveWorkbook(
      'othman_customers_${exportStamp(from)}_${exportStamp(to)}.xlsx',
      bytes,
      'مفيش عملاء');
}

(String, String)? _stampOf(Object? raw) {
  final parsed = DateTime.tryParse('${raw ?? ''}')?.toLocal();
  if (parsed == null) return null;
  return (exportDate(parsed), exportTime(parsed));
}

/// سجل الحركة: نفس الصفوف اللي على الشاشة بعد الفلتر، كل صف بمين عملها
/// وإيه اللي عمله وامتى.
Future<String?> exportActivityToFile(
    List<Map<String, dynamic>> rows) async {
  if (rows.isEmpty) return '';
  final bytes = buildWorkbook([
    ExportSheet(
      name: 'سجل الحركة',
      headers: const [
        'التاريخ',
        'الوقت',
        'اللي عمل الحركة',
        'صلاحيته',
        'الحركة',
        'على إيه',
        'التفاصيل',
        'قبل',
        'بعد',
      ],
      rows: [
        for (final row in rows)
          [
            TextCellValue(_stampOf(row['created_at'])?.$1 ?? ''),
            TextCellValue(_stampOf(row['created_at'])?.$2 ?? ''),
            TextCellValue('${row['actor_name'] ?? ''}'.trim()),
            TextCellValue('${row['actor_role'] ?? ''}'.trim()),
            TextCellValue('${row['action'] ?? ''}'.trim()),
            TextCellValue('${row['entity_label'] ?? row['entity'] ?? ''}'.trim()),
            TextCellValue('${row['details'] ?? ''}'.trim()),
            row['amount_before'] == null
                ? TextCellValue('')
                : DoubleCellValue(_money(row['amount_before'])),
            row['amount_after'] == null
                ? TextCellValue('')
                : DoubleCellValue(_money(row['amount_after'])),
          ],
      ],
    ),
  ]);
  return _saveWorkbook(
      'othman_activity_${exportStamp(DateTime.now())}.xlsx', bytes, 'مفيش حركة');
}

/// الموظفين وصلاحياتهم.
Future<String?> exportStaffToFile(
    List<Map<String, dynamic>> rows) async {
  if (rows.isEmpty) return '';
  final bytes = buildWorkbook([
    ExportSheet(
      name: 'الموظفين',
      headers: const [
        'الاسم',
        'الموبايل',
        'الوظيفة',
        'الحالة',
        'الصلاحيات',
        'تاريخ الإضافة',
      ],
      rows: [
        for (final row in rows)
          [
            TextCellValue('${row['name'] ?? ''}'.trim()),
            TextCellValue('${row['phone'] ?? ''}'.trim()),
            TextCellValue('${row['staff_role'] ?? 'cashier'}'),
            TextCellValue(row['active'] == false ? 'موقوف' : 'شغال'),
            TextCellValue(_permissions(row['permissions'])),
            TextCellValue(_stampOf(row['created_at'])?.$1 ?? ''),
          ],
      ],
    ),
  ]);
  return _saveWorkbook(
      'othman_staff_${exportStamp(DateTime.now())}.xlsx', bytes, 'مفيش موظفين');
}

String _permissions(Object? raw) {
  final map = (raw as Map?) ?? const <String, dynamic>{};
  final on = [
    for (final entry in map.entries)
      if (entry.value == true) '${entry.key}'
  ];
  return on.join('، ');
}
