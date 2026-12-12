import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show RealtimeChannel;

import 'storage_service.dart';
import 'supabase_service.dart';

/// Unread chat counts per order, for the customer app.
///
/// The count comes from realtime inserts on `order_messages` that the customer
/// did not write himself, so a merchant or driver message lights up the order
/// it belongs to even while the customer is somewhere else in the app. Opening
/// that order's chat clears it. The read marks are kept on the device, so a
/// restart does not resurrect messages he already read.
class OrderChatBadges extends ChangeNotifier {
  OrderChatBadges._();

  static final OrderChatBadges instance = OrderChatBadges._();

  static const String _kReadAt = 'osman.order_chat_read_at';

  final Map<String, int> _unread = {};
  final Map<String, DateTime> _readAt = {};
  RealtimeChannel? _channel;
  bool _started = false;

  /// Orders the customer currently has on this device. Messages for anything
  /// outside this set are ignored, which keeps the channel cheap.
  Set<String> _orderIds = {};

  int unreadFor(String orderId) => _unread[orderId] ?? 0;

  int get total => _unread.values.fold(0, (a, b) => a + b);

  void _loadReadMarks() {
    final raw = StorageService.read(_kReadAt);
    if (raw == null || raw.isEmpty) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      for (final entry in map.entries) {
        final at = DateTime.tryParse(entry.value?.toString() ?? '');
        if (at != null) _readAt[entry.key] = at;
      }
    } catch (_) {
      /* a corrupt mark just means everything reads as unread */
    }
  }

  void _saveReadMarks() {
    final map = {
      for (final entry in _readAt.entries)
        entry.key: entry.value.toIso8601String(),
    };
    unawaited(StorageService.write(_kReadAt, jsonEncode(map)));
  }

  /// Starts listening once, for the orders the customer has right now.
  void watch(Iterable<String> orderIds) {
    _orderIds = orderIds.where((id) => id.trim().isNotEmpty).toSet();
    if (_started) return;
    _loadReadMarks();
    _started = true;
    _channel = SupabaseService.instance.listenToAllOrderMessages(_onRow);
  }

  void _onRow(Map<String, dynamic> row) {
    final orderId = row['order_id']?.toString() ?? '';
    if (orderId.isEmpty || !_orderIds.contains(orderId)) return;
    final role = row['sender_role']?.toString() ?? '';
    if (role == 'customer') return;
    final createdAt =
        DateTime.tryParse(row['created_at']?.toString() ?? '') ?? DateTime.now();
    final readAt = _readAt[orderId];
    if (readAt != null && createdAt.isBefore(readAt)) return;
    _unread[orderId] = (_unread[orderId] ?? 0) + 1;
    notifyListeners();
    onIncoming?.call(orderId, row);
  }

  /// Set by the app so an arriving message also raises a notification.
  void Function(String orderId, Map<String, dynamic> row)? onIncoming;

  void markRead(String orderId) {
    if ((_unread[orderId] ?? 0) == 0) {
      _readAt[orderId] = DateTime.now();
      _saveReadMarks();
      return;
    }
    _unread.remove(orderId);
    _readAt[orderId] = DateTime.now();
    _saveReadMarks();
    notifyListeners();
  }

  @visibleForTesting
  void resetForTests() {
    _unread.clear();
    _readAt.clear();
    _orderIds = {};
    _started = false;
    onIncoming = null;
  }
}
