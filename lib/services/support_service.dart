import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'storage_service.dart';
import 'supabase_service.dart';

/// One message in the customer's in-app support thread.
class SupportMessage {
  SupportMessage({
    required this.text,
    required this.fromCustomer,
    required this.at,
    this.delivered = true,
  });

  final String text;
  final bool fromCustomer;
  final DateTime at;

  /// False while the message is only on this phone (no connection, or the
  /// support table is not set up yet).
  final bool delivered;

  Map<String, dynamic> toJson() => {
        'text': text,
        'mine': fromCustomer,
        'at': at.toIso8601String(),
        'sent': delivered,
      };

  factory SupportMessage.fromJson(Map<String, dynamic> json) => SupportMessage(
        text: json['text']?.toString() ?? '',
        fromCustomer: json['mine'] == true,
        at: DateTime.tryParse(json['at']?.toString() ?? '') ?? DateTime.now(),
        delivered: json['sent'] != false,
      );
}

/// A complaint the customer filed, either general or about one order.
class ComplaintTicket {
  ComplaintTicket({
    required this.id,
    required this.kind,
    required this.reason,
    required this.note,
    required this.at,
    this.orderCode = '',
    this.sent = false,
  });

  final String id;

  /// 'general' for a complaint about the app or the store, 'order' for one
  /// about a specific delivered order.
  final String kind;
  final String reason;
  final String note;
  final DateTime at;
  final String orderCode;

  /// True once the ticket reached the server.
  final bool sent;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'reason': reason,
        'note': note,
        'at': at.toIso8601String(),
        'order_code': orderCode,
        'sent': sent,
      };

  factory ComplaintTicket.fromJson(Map<String, dynamic> json) =>
      ComplaintTicket(
        id: json['id']?.toString() ?? '',
        kind: json['kind']?.toString() ?? 'general',
        reason: json['reason']?.toString() ?? '',
        note: json['note']?.toString() ?? '',
        at: DateTime.tryParse(json['at']?.toString() ?? '') ?? DateTime.now(),
        orderCode: json['order_code']?.toString() ?? '',
        sent: json['sent'] == true,
      );
}

/// In-app support and complaints.
///
/// Everything is kept on the phone first, so the customer can write a complaint
/// with no connection, and pushed to the `support_messages` / `complaints`
/// tables when the backend has them. If those tables are missing the ticket
/// still exists locally and is marked as not delivered instead of pretending it
/// was sent.
class SupportService {
  SupportService._();

  static final SupportService instance = SupportService._();

  static const _kMessages = 'osman.support.messages';
  static const _kTickets = 'osman.support.tickets';

  final List<SupportMessage> _messages = [];
  final List<ComplaintTicket> _tickets = [];
  bool _loaded = false;

  List<SupportMessage> get messages => List.unmodifiable(_messages);
  List<ComplaintTicket> get tickets => List.unmodifiable(_tickets);

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    _messages
      ..clear()
      ..addAll(_decode(StorageService.read(_kMessages))
          .map(SupportMessage.fromJson));
    _tickets
      ..clear()
      ..addAll(_decode(StorageService.read(_kTickets))
          .map(ComplaintTicket.fromJson));
  }

  List<Map<String, dynamic>> _decode(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final data = jsonDecode(raw);
      if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  Future<void> _persist() async {
    await StorageService.write(
      _kMessages,
      jsonEncode(_messages.map((m) => m.toJson()).toList()),
    );
    await StorageService.write(
      _kTickets,
      jsonEncode(_tickets.map((t) => t.toJson()).toList()),
    );
  }

  /// Sends a message in the support thread. Returns false when it is stored
  /// only on the phone.
  Future<bool> sendMessage(String text, {String phone = ''}) async {
    final clean = text.trim();
    if (clean.isEmpty) return false;
    await load();
    final message = SupportMessage(
      text: clean,
      fromCustomer: true,
      at: DateTime.now(),
      delivered: false,
    );
    _messages.add(message);
    final supabase = SupabaseService.instance;
    var sent = false;
    if (supabase.isReady) {
      try {
        sent = await supabase.insert('support_messages', {
          'phone': phone,
          'body': clean,
          'direction': 'customer',
        });
      } catch (error) {
        debugPrint('support message not sent: $error');
      }
    }
    _messages[_messages.length - 1] = SupportMessage(
      text: clean,
      fromCustomer: true,
      at: message.at,
      delivered: sent,
    );
    await _persist();
    return sent;
  }

  /// Files a complaint. [orderCode] is set for a complaint about one order.
  Future<ComplaintTicket> fileComplaint({
    required String reason,
    String note = '',
    String orderCode = '',
    String phone = '',
  }) async {
    await load();
    final ticket = ComplaintTicket(
      id: 'C-${DateTime.now().millisecondsSinceEpoch}',
      kind: orderCode.isEmpty ? 'general' : 'order',
      reason: reason,
      note: note.trim(),
      at: DateTime.now(),
      orderCode: orderCode,
    );
    _tickets.insert(0, ticket);
    final supabase = SupabaseService.instance;
    var sent = false;
    if (supabase.isReady) {
      try {
        sent = await supabase.insert('complaints', {
          'phone': phone,
          'kind': ticket.kind,
          'reason': reason,
          'note': ticket.note,
          'order_code': orderCode,
        });
      } catch (error) {
        debugPrint('complaint not sent: $error');
      }
    }
    _tickets[0] = ComplaintTicket(
      id: ticket.id,
      kind: ticket.kind,
      reason: reason,
      note: ticket.note,
      at: ticket.at,
      orderCode: orderCode,
      sent: sent,
    );
    await _persist();
    return _tickets[0];
  }
}
