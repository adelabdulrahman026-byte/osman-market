import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/notification_service.dart';
import '../services/supabase_service.dart';
import 'state.dart';

/// One safety row as the merchant reads it: the event plus the order code it
/// belongs to, so the notifications list can say which order it is about.
class MerchantSafetyEvent {
  const MerchantSafetyEvent({
    required this.id,
    required this.orderId,
    required this.orderCode,
    required this.trigger,
    required this.outcome,
    required this.occurredAt,
  });

  factory MerchantSafetyEvent.fromRow(
    Map<String, dynamic> row,
    String orderCode,
  ) {
    final raw = row['occurred_at'] ?? row['created_at'];
    return MerchantSafetyEvent(
      id: row['id']?.toString() ?? '',
      orderId: row['order_id']?.toString() ?? '',
      orderCode: orderCode,
      trigger: row['trigger']?.toString() ?? 'stationary',
      outcome: row['outcome']?.toString() ?? 'no_answer',
      occurredAt:
          DateTime.tryParse(raw?.toString() ?? '')?.toLocal() ?? DateTime.now(),
    );
  }

  final String id;
  final String orderId;
  final String orderCode;
  final String trigger;
  final String outcome;
  final DateTime occurredAt;

  /// Nobody answered: the case the market must act on.
  bool get needsAttention => outcome == 'no_answer';

  String get triggerLabel => trigger == 'impact'
      ? 'ارتطام أو فرملة قوية'
      : 'مفيش حركة أكتر من ٥ دقايق';

  String get outcomeLabel => switch (outcome) {
        'accident_ok' => 'الكابتن قال إنه تعرّض لحادث وهو بخير',
        'emergency_call' => 'الكابتن طلب الاتصال بالطوارئ',
        _ => 'مفيش رد — تم إبلاغ المتجر ومشرف التوصيل',
      };

  /// Short title for the row: what happened, on which order.
  String get title => orderCode.isEmpty
      ? triggerLabel
      : 'طلب $orderCode — $triggerLabel';
}

/// The market's side of driver safety: the rows the delivery app writes to
/// `order_safety_events`, newest first, with a per-device read mark so the
/// top bar can show how many are new.
///
/// Refresh is a short poll rather than realtime: the table is not in the
/// realtime publication, and one small select every 45 seconds is cheaper and
/// far more predictable than a socket that silently never fires. The list
/// still fills in on its own, with no pull to refresh.
class MerchantSafetyFeed extends ChangeNotifier {
  MerchantSafetyFeed._();

  static final MerchantSafetyFeed instance = MerchantSafetyFeed._();

  static const String readKey = 'merchant.safety.read';
  static const Duration pollEvery = Duration(seconds: 45);

  List<MerchantSafetyEvent> events = const [];
  Set<String> _read = <String>{};
  Timer? _timer;
  bool _loading = false;
  bool _started = false;
  bool _primed = false;
  final Set<String> _seen = <String>{};
  DateTime? lastSyncAt;
  String? error;

  int get unreadCount =>
      events.where((event) => !_read.contains(event.id)).length;

  bool isUnread(MerchantSafetyEvent event) => !_read.contains(event.id);

  /// Loads once, then keeps the list fresh on a timer. Safe to call twice.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    await _loadReadMarks();
    await refresh();
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || supabase.client?.auth.currentUser == null) {
      // No session (tests, demo mode, signed out): nothing to poll, and no
      // timer left running behind the screen.
      _started = false;
      return;
    }
    _timer ??= Timer.periodic(pollEvery, (_) => unawaited(refresh()));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _started = false;
  }

  Future<void> _loadReadMarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _read = (prefs.getStringList(readKey) ?? const <String>[]).toSet();
    } catch (_) {
      _read = <String>{};
    }
  }

  Future<void> _saveReadMarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(readKey, _read.toList());
    } catch (_) {
      // A phone that cannot write preferences still shows the list; only the
      // read marks are lost.
    }
  }

  Future<void> refresh() async {
    if (_loading) return;
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || supabase.client?.auth.currentUser == null) return;
    _loading = true;
    try {
      final rows = await supabase.select(
        'order_safety_events',
        columns: 'id,order_id,trigger,outcome,occurred_at,created_at',
        orderBy: 'created_at',
        ascending: false,
        limit: 60,
      );
      final codes = <String, String>{
        for (final order in MerchantState.instance.orders) order.id: order.code,
      };
      final loaded = [
        for (final row in rows)
          MerchantSafetyEvent.fromRow(
            Map<String, dynamic>.from(row),
            codes[row['order_id']?.toString() ?? ''] ?? '',
          ),
      ];
      // Ring once per row that is new to this phone. The first load only
      // primes the set: opening the app must not fire a siren per old row.
      final fresh = _primed
          ? loaded.where((event) => !_seen.contains(event.id)).toList()
          : const <MerchantSafetyEvent>[];
      _seen.addAll(loaded.map((event) => event.id));
      _primed = true;
      events = loaded;
      for (final event in fresh) {
        unawaited(NotificationService.instance.showSafetyAlert(
          id: event.id.hashCode & 0x7fffffff,
          title: event.needsAttention
              ? 'سلامة الكابتن — مفيش رد'
              : 'تنبيه سلامة من الكابتن',
          body: event.orderCode.isEmpty
              ? event.triggerLabel
              : 'طلب ${event.orderCode} — ${event.triggerLabel}',
          payload: event.orderId,
        ));
      }
      lastSyncAt = DateTime.now();
      error = null;
    } catch (_) {
      error = 'مقدرناش نحمّل إشعارات السلامة';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> markRead(String id) async {
    if (id.isEmpty || _read.contains(id)) return;
    _read = {..._read, id};
    notifyListeners();
    await _saveReadMarks();
  }

  Future<void> markAllRead() async {
    if (events.isEmpty) return;
    _read = {..._read, ...events.map((event) => event.id)};
    notifyListeners();
    await _saveReadMarks();
  }

  /// Test seam: hand the feed rows without a server.
  @visibleForTesting
  void seedForTest(
    List<MerchantSafetyEvent> rows, {
    Set<String> read = const <String>{},
  }) {
    events = List<MerchantSafetyEvent>.unmodifiable(rows);
    _read = {...read};
    _loading = false;
    error = null;
    notifyListeners();
  }
}
