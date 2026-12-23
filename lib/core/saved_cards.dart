import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/supabase_service.dart';

/// The most cards one customer can keep. The button that adds a fourth is
/// disabled at this number and says why in plain words.
const int kMaxSavedCards = 3;

/// A card the customer saved at checkout.
///
/// Only what the app may see: the masked number, the network, the expiry and
/// which card is primary. The token that can charge the card never leaves the
/// server (public.saved_cards grants the client those columns and no more).
class SavedCard {
  const SavedCard({
    required this.id,
    required this.maskedPan,
    required this.brand,
    required this.isPrimary,
    this.expiryMonth = '',
    this.expiryYear = '',
    this.createdAt,
  });

  final String id;

  /// PayMob's masked form, e.g. `xxxx-xxxx-xxxx-2346`.
  final String maskedPan;

  /// `Visa`, `MasterCard`, `Meeza`… as PayMob names the card subtype.
  final String brand;
  final bool isPrimary;
  final String expiryMonth;
  final String expiryYear;
  final DateTime? createdAt;

  factory SavedCard.fromRow(Map<String, dynamic> row) => SavedCard(
        id: '${row['id'] ?? ''}',
        maskedPan: '${row['masked_pan'] ?? ''}',
        brand: '${row['brand'] ?? ''}',
        isPrimary: row['is_primary'] == true,
        expiryMonth: '${row['expiry_month'] ?? ''}',
        expiryYear: '${row['expiry_year'] ?? ''}',
        createdAt: DateTime.tryParse('${row['created_at'] ?? ''}'),
      );

  /// The last four digits, or an empty string when the mask carries none.
  String get last4 {
    final digits = maskedPan.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length >= 4 ? digits.substring(digits.length - 4) : '';
  }

  /// `09/29` — the card's own expiry, exactly as the gateway sent it.
  String get expiryLabel {
    final month = expiryMonth.trim();
    final year = expiryYear.trim();
    if (month.isEmpty || year.isEmpty) return '';
    final mm = month.padLeft(2, '0');
    final yy = year.length > 2 ? year.substring(year.length - 2) : year.padLeft(2, '0');
    return '$mm/$yy';
  }

  /// `visa`, `mastercard` or `card`, for the little mark on the card face.
  String get network {
    final name = brand.toLowerCase();
    if (name.contains('visa')) return 'visa';
    if (name.contains('master')) return 'mastercard';
    if (name.contains('meeza')) return 'meeza';
    return 'card';
  }

  SavedCard copyWith({bool? isPrimary}) => SavedCard(
        id: id,
        maskedPan: maskedPan,
        brand: brand,
        isPrimary: isPrimary ?? this.isPrimary,
        expiryMonth: expiryMonth,
        expiryYear: expiryYear,
        createdAt: createdAt,
      );
}

/// The cards this customer saved. An empty list is a normal answer: the card
/// integration may not have tokenization switched on yet, or nobody has saved
/// a card.
Future<List<SavedCard>> loadSavedCards() async {
  final client = SupabaseService.instance.client;
  if (client == null) return const [];
  try {
    final rows = await client
        .from('saved_cards')
        .select(
          'id, masked_pan, brand, is_primary, expiry_month, expiry_year, '
          'created_at',
        )
        .order('created_at', ascending: true)
        .timeout(const Duration(seconds: 12));
    return [
      for (final row in (rows as List))
        SavedCard.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  } catch (error) {
    // No table yet, no session, no connection: the page shows its empty state
    // rather than an error nobody can act on.
    debugPrint('saved cards could not be read: $error');
    return const [];
  }
}

/// Makes one card the primary one. The server clears the others in the same
/// statement, so two cards can never both be primary.
Future<bool> setPrimarySavedCard(String id) async {
  final client = SupabaseService.instance.client;
  if (client == null) return false;
  try {
    await client
        .rpc('set_primary_saved_card', params: {'p_id': id})
        .timeout(const Duration(seconds: 12));
    return true;
  } catch (error) {
    debugPrint('set primary card failed: $error');
    return false;
  }
}

/// Removes a card. If it was the primary one the server promotes another, so
/// the customer is never left with cards and no primary.
Future<bool> deleteSavedCard(String id) async {
  final client = SupabaseService.instance.client;
  if (client == null) return false;
  try {
    await client
        .rpc('delete_saved_card', params: {'p_id': id})
        .timeout(const Duration(seconds: 12));
    return true;
  } catch (error) {
    debugPrint('delete card failed: $error');
    return false;
  }
}
