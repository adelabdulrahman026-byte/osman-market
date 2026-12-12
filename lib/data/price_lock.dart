import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config.dart';

/// Merchant price lock.
///
/// A merchant can pin a product's price by hand in the market's admin
/// (`products.merchant_locked` holds `price`). The market site keeps its own
/// number, and the site is not always updated when the merchant edits the
/// price, so for a locked product the row price is the price: the site must not
/// be allowed to overwrite it at the product page, in the cart, or at checkout.

/// True when a row's `merchant_locked` value pins the price.
///
/// Accepts the Postgres `text[]` as a list, and the raw `{price}` / `["price"]`
/// text form in case a proxy hands the column back as a string.
bool lockPinsPrice(Object? raw) {
  if (raw == null) return false;
  if (raw is List) {
    return raw.any((entry) => entry.toString().trim().toLowerCase() == 'price');
  }
  if (raw is String) {
    final text = raw.replaceAll(RegExp(r'[\[\]{}"\s]'), '').toLowerCase();
    if (text.isEmpty) return false;
    return text.split(',').any((entry) => entry == 'price');
  }
  return false;
}

/// Locked prices out of a PostgREST response body: product id -> price.
/// Rows that are not locked, or have no usable price, are left out.
Map<String, double> parseLockedPrices(Object? decoded) {
  final locked = <String, double>{};
  if (decoded is! List) return locked;
  for (final row in decoded) {
    if (row is! Map) continue;
    final id = row['id']?.toString() ?? '';
    if (id.isEmpty) continue;
    if (!lockPinsPrice(row['merchant_locked'])) continue;
    final price = (row['price'] as num?)?.toDouble();
    if (price == null || price <= 0) continue;
    locked[id] = price;
  }
  return locked;
}

/// The price to show for one product, and the price the cart takes.
///
/// [lockKnown] is true once the products table has answered; [lockedPrice] is
/// the merchant's pinned price when the row is locked. When the table did not
/// answer, [rowLocked] (the flag the catalog row itself carried) decides.
/// An unlocked product keeps the old rule: the market site's live price when
/// it lands, the catalog price until then.
double resolvePrice({
  required double catalogPrice,
  double? livePrice,
  bool lockKnown = false,
  double? lockedPrice,
  bool rowLocked = false,
}) {
  if (lockKnown) return lockedPrice ?? livePrice ?? catalogPrice;
  if (rowLocked) return catalogPrice;
  return livePrice ?? catalogPrice;
}

/// Reads the locked prices for [ids] straight from the products table.
///
/// Returns an empty map when nothing is locked, and null when the read itself
/// failed, so the caller can fall back to the lock flag carried by the catalog
/// row instead of mistaking every product for an unlocked one.
Future<Map<String, double>?> fetchLockedPrices(List<String> ids) async {
  final wanted = <String>[];
  for (final id in ids) {
    final clean = id.trim();
    if (clean.isEmpty || wanted.contains(clean)) continue;
    wanted.add(clean);
  }
  if (wanted.isEmpty) return const {};
  if (!AppConfig.hasSupabase) return const {};
  final quoted = wanted.map((id) => '"${id.replaceAll('"', '')}"').join(',');
  try {
    final uri = Uri.parse('${AppConfig.supabaseUrl}/rest/v1/products').replace(
      queryParameters: {
        'select': 'id,price,merchant_locked',
        'id': 'in.($quoted)',
      },
    );
    final response = await http.get(uri, headers: {
      'apikey': AppConfig.supabaseAnonKey,
      'Authorization': 'Bearer ${AppConfig.supabaseAnonKey}',
      'Accept': 'application/json',
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) return null;
    return parseLockedPrices(jsonDecode(utf8.decode(response.bodyBytes)));
  } catch (error) {
    return null;
  }
}
