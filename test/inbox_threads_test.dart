import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/merchant/inbox_threads.dart';

InboxThread thread({
  String key = 'c:1',
  String name = 'أحمد',
  String phone = '01000000000',
  DateTime? at,
  String body = 'الطلب وصل',
  String role = 'customer',
  String orderCode = '1042',
  int orders = 1,
  int complaints = 0,
  String complaintBody = '',
  int unread = 0,
}) {
  return InboxThread(
    key: key,
    customerName: name,
    customerPhone: phone,
    lastAt: at,
    lastBody: body,
    lastRole: role,
    orderId: '00000000-0000-0000-0000-000000000042',
    orderCode: orderCode,
    orderStatus: 'delivered',
    ordersCount: orders,
    complaintCount: complaints,
    complaintBody: complaintBody,
    complaintOrderCode: '',
    unread: unread,
  );
}

void main() {
  final now = DateTime(2026, 12, 24, 15, 30);

  test('an empty inbox draws no headings at all', () {
    expect(groupThreads(const [], now), isEmpty);
  });

  test('a customer with no orders still makes one row', () {
    // A complaint can arrive by phone with no account and no order behind it.
    final only = thread(
      key: 'p:01234567890',
      name: '',
      phone: '01234567890',
      at: now.subtract(const Duration(minutes: 5)),
      body: '',
      role: 'complaint',
      orderCode: '',
      complaintBody: 'الطلب ناقص صنف',
      complaints: 1,
      unread: 1,
    );
    final sections = groupThreads([only], now);
    expect(sections, hasLength(1));
    expect(sections.single.group, InboxGroup.today);
    expect(sections.single.threads.single.title, '01234567890');
    expect(sections.single.threads.single.lastIsComplaint, isTrue);
    expect(sections.single.threads.single.preview, 'الطلب ناقص صنف');
    expect(sections.single.threads.single.orderLine, '');
  });

  test('six threads land under today, yesterday and older', () {
    final six = [
      thread(key: 'c:1', name: 'أحمد', at: now.subtract(const Duration(minutes: 2))),
      thread(key: 'c:2', name: 'منى', at: now.subtract(const Duration(hours: 6))),
      thread(
          key: 'c:3',
          name: 'سيد',
          at: DateTime(2026, 12, 23, 20),
          orders: 3),
      thread(key: 'c:4', name: 'هدى', at: DateTime(2026, 12, 23, 9)),
      thread(key: 'c:5', name: 'كريم', at: DateTime(2026, 12, 18, 12)),
      thread(
          key: 'c:6',
          name: 'نور',
          at: DateTime(2026, 11, 2, 12),
          role: 'complaint',
          complaints: 1),
    ];
    final sections = groupThreads(six, now);
    expect(sections.map((s) => s.label).toList(), ['اليوم', 'أمس', 'أقدم']);
    expect(sections[0].threads.map((t) => t.title).toList(), ['أحمد', 'منى']);
    expect(sections[1].threads.map((t) => t.title).toList(), ['سيد', 'هدى']);
    expect(sections[2].threads.map((t) => t.title).toList(), ['كريم', 'نور']);
    // Newest first inside a heading.
    expect(sections[1].threads.first.lastAt!.hour, 20);
  });

  test('a thread with three orders still shows the latest one', () {
    final one = thread(orders: 3, orderCode: '1042');
    expect(one.orderLine, contains('١٠٤٢'));
    expect(one.orderLine, contains('٣ طلبات'));
    expect(thread().orderLine, 'طلب ١٠٤٢');
  });

  test('the unread count sits beside the name and stays short', () {
    expect(unreadLabel(0), '');
    expect(unreadLabel(3), '٣');
    expect(unreadLabel(9), '٩');
    expect(unreadLabel(40), '٩+');
  });

  test('how long ago reads the way a shopkeeper says it', () {
    expect(whenLabel(now.subtract(const Duration(seconds: 20)), now), 'دلوقتي');
    expect(whenLabel(now.subtract(const Duration(minutes: 7)), now),
        'قبل ٧ دقيقة');
    expect(whenLabel(now.subtract(const Duration(hours: 3)), now), 'قبل ٣ ساعة');
    expect(whenLabel(DateTime(2026, 12, 23, 20), now), 'امبارح');
    expect(whenLabel(DateTime(2026, 12, 18, 12), now), 'قبل ٦ يوم');
    expect(whenLabel(DateTime(2026, 11, 2, 12), now), '٢/١١/٢٠٢٦');
  });

  test('a long message is cut, a noisy one is flattened', () {
    final long = thread(body: 'سطر\nتاني  ${'كلمة ' * 40}');
    expect(long.preview.endsWith('…'), isTrue);
    expect(long.preview.contains('\n'), isFalse);
    expect(long.preview.length, lessThanOrEqualTo(71));
  });

  test('a row from the database reads into the model', () {
    final row = <String, dynamic>{
      'thread_key': 'c:9',
      'customer_id': '00000000-0000-0000-0000-000000000009',
      'customer_name': 'أحمد',
      'customer_phone': '01000000000',
      'last_at': '2026-12-24T13:30:00+00:00',
      'last_body': 'تمام',
      'last_role': 'merchant',
      'last_order_id': '00000000-0000-0000-0000-000000000042',
      'last_order_code': '1042',
      'last_order_status': 'delivered',
      'orders_count': 2,
      'complaint_count': 0,
      'last_complaint': null,
      'last_complaint_order_code': null,
      'unread_count': 0,
    };
    final parsed = InboxThread.fromRow(row);
    expect(parsed.key, 'c:9');
    expect(parsed.title, 'أحمد');
    expect(parsed.ordersCount, 2);
    expect(parsed.hasUnread, isFalse);
    expect(parsed.lastAt, isNotNull);
    expect(parsed.complaintBody, '');
  });

  test('the newest thing on an order says what it is', () {
    // A substitution card used to arrive as its paragraph, and an order count
    // next to the order number read like that order's own count.
    final card = InboxThread.fromCustomerRow({
      'customer_key': 'c:7',
      'customer_name': 'أحمد',
      'last_body': 'المنتج «شاي» مش متوفر — المتجر بيقترح بديل',
      'last_kind': 'substitute_offer',
      'last_role': 'merchant',
      'last_order_code': '1020',
      'orders_count': 2,
      'complaint_count': 0,
      'unread_count': 0,
    });
    expect(card.previewLabel, 'اقتراح بديل');
    expect(card.orderLine, contains('إجمالي'));
    expect(card.orderLine, contains('٢ طلبات'));
  });
}
