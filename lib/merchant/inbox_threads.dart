import '../core/l10n.dart';

/// One conversation in the store's inbox.
///
/// The inbox is a list of customers, not a list of orders: a customer with six
/// orders is still one thread, and the row shows their latest order as the one
/// it is about. The values come straight from the `merchant_inbox` function;
/// nothing here invents a name or a time.
class InboxThread {
  const InboxThread({
    required this.key,
    required this.customerName,
    required this.customerPhone,
    required this.lastAt,
    required this.lastBody,
    required this.lastRole,
    required this.orderId,
    required this.orderCode,
    required this.orderStatus,
    required this.ordersCount,
    required this.complaintCount,
    required this.complaintBody,
    required this.complaintOrderCode,
    required this.unread,
    this.lastKind = 'text',
  });

  /// `c:<customer id>` for a customer we know, `p:<phone>` for one we only
  /// know by phone. It is also the key the read mark is stored under.
  final String key;
  final String customerName;
  final String customerPhone;
  final DateTime? lastAt;
  final String lastBody;

  /// customer, merchant, driver or complaint.
  final String lastRole;
  /// The order the row is about, when there is one.
  final String orderId;
  final String orderCode;
  final String orderStatus;
  final int ordersCount;
  final int complaintCount;
  final String complaintBody;
  final String complaintOrderCode;
  final int unread;

  /// What the newest message is: text, a voice note, a photo or a product.
  final String lastKind;

  /// One row per customer, from `merchant_customer_inbox`: the general
  /// conversation and the order chats merged by the database.
  factory InboxThread.fromCustomerRow(Map<String, dynamic> row) => InboxThread(
        key: row['customer_key']?.toString() ?? '',
        customerName: row['customer_name']?.toString() ?? '',
        customerPhone: row['customer_phone']?.toString() ?? '',
        lastAt: _time(row['last_at']),
        lastBody: row['last_body']?.toString() ?? '',
        lastRole: row['last_role']?.toString() ?? '',
        orderId: row['last_order_id']?.toString() ?? '',
        orderCode: row['last_order_code']?.toString() ?? '',
        orderStatus: '',
        ordersCount: _int(row['orders_count']),
        complaintCount: _int(row['complaint_count']),
        complaintBody: '',
        complaintOrderCode: '',
        unread: _int(row['unread_count']),
        lastKind: row['last_kind']?.toString() ?? 'text',
      );

  /// What the row says under the name: his newest message, or what it was
  /// when it was not text.
  String get previewLabel => switch (lastKind) {
        'voice' => 'فويس نوت',
        'photo' => 'صورة',
        'product' => 'منتج من الكتالوج',
        // The newest thing on the order was the shop's offer or the customer's
        // answer to it: say that, not the paragraph the card carries.
        'substitute_offer' => 'اقتراح بديل',
        'substitute_answer' => 'رد على البديل',
        _ => preview,
      };

  static DateTime? _time(Object? raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString())?.toLocal();
  }

  static int _int(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '') ?? 0;
  }

  static String _text(Object? raw) => (raw ?? '').toString().trim();

  factory InboxThread.fromRow(Map<String, dynamic> row) {
    return InboxThread(
      key: _text(row['thread_key']),
      customerName: _text(row['customer_name']),
      customerPhone: _text(row['customer_phone']),
      lastAt: _time(row['last_at']),
      lastBody: _text(row['last_body']),
      lastRole: _text(row['last_role']),
      orderId: _text(row['last_order_id']),
      orderCode: _text(row['last_order_code']),
      orderStatus: _text(row['last_order_status']),
      ordersCount: _int(row['orders_count']),
      complaintCount: _int(row['complaint_count']),
      complaintBody: _text(row['last_complaint']),
      complaintOrderCode: _text(row['last_complaint_order_code']),
      unread: _int(row['unread_count']),
    );
  }

  /// What the row calls the customer. A complaint can arrive from someone with
  /// no account, so the phone stands in for the name rather than the row
  /// showing an empty line.
  String get title {
    if (customerName.isNotEmpty) return customerName;
    if (customerPhone.isNotEmpty) return customerPhone;
    return 'عميل';
  }

  bool get hasUnread => unread > 0;

  /// The last thing said came in as a complaint, so the row shows the
  /// complaint card instead of a chat line.
  bool get lastIsComplaint => lastRole == 'complaint';

  /// One line of the conversation, cut to what fits the row.
  String get preview {
    final body = lastIsComplaint && complaintBody.isNotEmpty
        ? complaintBody
        : lastBody;
    if (body.isEmpty) return '';
    final single = body.replaceAll(RegExp(r'\s+'), ' ');
    return single.length <= 70 ? single : '${single.substring(0, 70)}…';
  }

  /// The order the row is about, when there is one.
  ///
  /// The count is the number of orders in this customer's conversation, and it
  /// is spelled out as a total: next to an order number a bare «٣ طلبات» reads
  /// as that order's count, and an Arabic-Indic ١٠ ends in a zero that reads
  /// like nothing at all.
  String get orderLine {
    if (orderCode.isEmpty) return '';
    final parts = <String>['طلب ${trNum(orderCode)}'];
    if (ordersCount > 1) parts.add('إجمالي ${trNum(ordersCount)} طلبات');
    return parts.join(' • ');
  }
}

/// The three headings the owner picked: اليوم، أمس، أقدم.
enum InboxGroup { today, yesterday, older }

class InboxSection {
  const InboxSection(this.group, this.threads);

  final InboxGroup group;
  final List<InboxThread> threads;

  String get label => switch (group) {
        InboxGroup.today => 'اليوم',
        InboxGroup.yesterday => 'أمس',
        InboxGroup.older => 'أقدم',
      };
}

/// Which heading a thread belongs under, measured against the store's own
/// clock rather than the server's.
InboxGroup groupFor(DateTime? at, DateTime now) {
  if (at == null) return InboxGroup.older;
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(at.year, at.month, at.day);
  final diff = today.difference(day).inDays;
  if (diff <= 0) return InboxGroup.today;
  if (diff == 1) return InboxGroup.yesterday;
  return InboxGroup.older;
}

/// The list as the screen draws it: newest first inside each heading, and a
/// heading only when it has something under it, so an empty inbox is empty
/// rather than three empty titles.
List<InboxSection> groupThreads(List<InboxThread> threads, DateTime now) {
  final buckets = <InboxGroup, List<InboxThread>>{
    InboxGroup.today: <InboxThread>[],
    InboxGroup.yesterday: <InboxThread>[],
    InboxGroup.older: <InboxThread>[],
  };
  for (final thread in threads) {
    buckets[groupFor(thread.lastAt, now)]!.add(thread);
  }
  for (final list in buckets.values) {
    list.sort((a, b) {
      final at = a.lastAt, bt = b.lastAt;
      if (at == null && bt == null) return 0;
      if (at == null) return 1;
      if (bt == null) return -1;
      return bt.compareTo(at);
    });
  }
  return [
    for (final group in InboxGroup.values)
      if (buckets[group]!.isNotEmpty) InboxSection(group, buckets[group]!),
  ];
}

/// How long ago, in the words a shopkeeper reads. Digits are Arabic-Indic.
String whenLabel(DateTime? at, DateTime now) {
  if (at == null) return '';
  final diff = now.difference(at);
  if (diff.isNegative || diff.inMinutes < 1) return 'دلوقتي';
  // The label follows the calendar, not the hour count: a message from nine
  // last night sits under «أمس» and must not read «قبل ١٩ ساعة» beside it.
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(at.year, at.month, at.day);
  final days = today.difference(day).inDays;
  if (days <= 0) {
    if (diff.inMinutes < 60) return 'قبل ${trNum(diff.inMinutes)} دقيقة';
    return 'قبل ${trNum(diff.inHours)} ساعة';
  }
  if (days == 1) return 'امبارح';
  if (days < 30) return 'قبل ${trNum(days)} يوم';
  return '${trNum(at.day)}/${trNum(at.month)}/${trNum(at.year)}';
}

/// The count beside the customer's name: nothing at zero, and ٩+ above nine so
/// the badge never grows wider than the name it sits next to.
String unreadLabel(int unread) {
  if (unread <= 0) return '';
  return unread > 9 ? '${trNum(9)}+' : trNum(unread);
}
