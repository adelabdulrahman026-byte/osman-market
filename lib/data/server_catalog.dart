import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models.dart';
import 'price_lock.dart';

/// Mappers from Supabase rows to app models. Used by
/// `AppState.loadServerCatalog()`; every mapper tolerates missing columns so a
/// partially filled catalog never crashes the app.

Color _hexColor(String? value, Color fallback) {
  if (value == null) return fallback;
  var hex = value.trim().replaceAll('#', '');
  if (hex.length == 6) hex = 'FF$hex';
  final parsed = int.tryParse(hex, radix: 16);
  return parsed == null ? fallback : Color(parsed);
}

/// The shop's own word for a single unit («ظرف», «بيضة», «علبة»). It lives in
/// `unit_label_override` because the POS sync rewrites `unit` from the till on
/// every cycle; the override wins when it is set, and `unit` is the fallback.
String unitLabelFromRow(Map<String, dynamic> row) {
  final manual = (row['unit_label_override'] as String?)?.trim();
  if (manual != null && manual.isNotEmpty) return manual;
  return row['unit'] as String? ?? '';
}

Product productFromRow(Map<String, dynamic> row,
    {bool weighedByCategory = false}) {
  final emoji = (row['emoji'] as String?)?.trim() ?? '';
  final description = (row['description'] as String?)?.trim() ?? '';
  return Product(
    id: row['id'] as String? ?? '',
    name: row['name'] as String? ?? '',
    nameEn: (row['name_en'] as String?)?.trim() ?? '',
    nameFr: (row['name_fr'] as String?)?.trim() ?? '',
    subtitle: cleanSubtitle(row['subtitle'] as String?),
    imageUrl: realImageUrl(row['image_url'] as String?),
    barcode: row['barcode'] as String? ?? '',
    stock: (row['stock'] as num?)?.toDouble() ?? 0,
    vatPercent: (row['vat_percent'] as num?)?.toDouble() ?? 0,
    vatIncluded: row['vat_included'] as bool? ?? true,
    lowStockThreshold: (row['low_stock_threshold'] as num?)?.toInt() ?? 5,
    price: (row['price'] as num?)?.toDouble() ?? 0,
    oldPrice: (row['old_price'] as num?)?.toDouble(),
    onlinePrice: (row['online_price'] as num?)?.toDouble(),
    // A database without the column yet reads as "every discount is on",
    // which is exactly what the app did before the flag existed.
    discountActive: row['discount_active'] as bool? ?? true,
    unit: unitLabelFromRow(row),
    categoryId: row['category_id'] as String? ?? '',
    categoryOverride: row['category_override'] as String? ?? '',
    emoji: emoji.isEmpty ? '🛒' : emoji,
    tint: kBlue,
    description: description,
    isPopular: row['is_popular'] as bool? ?? false,
    brandId: row['brand_id'] as String? ?? '',
    priceLocked: lockPinsPrice(row['merchant_locked']),
    weightGrams: (row['weight_grams'] as num?)?.toInt(),
    weighedByCategory: weighedByCategory,
    unit2Label: (row['unit2_label'] as String?)?.trim() ?? '',
    unit2Price: (row['unit2_price'] as num?)?.toDouble(),
    unit2Barcode: (row['unit2_barcode'] as String?)?.trim() ?? '',
    unit2Factor: (row['unit2_factor'] as num?)?.toDouble(),
    piecesPerUnit: (row['pieces_per_unit'] as num?)?.toDouble() ?? 1,
  );
}

Category categoryFromRow(Map<String, dynamic> row) => Category(
      imageUrl: row['image_url'] as String? ?? '',
      id: row['id'] as String? ?? '',
      name: row['name'] as String? ?? '',
      nameEn: (row['name_en'] as String?)?.trim() ?? '',
      nameFr: (row['name_fr'] as String?)?.trim() ?? '',
      emoji: (row['emoji'] as String?)?.isNotEmpty == true
          ? row['emoji'] as String
          : '🛒',
      colors: const [kSky, kBlue],
      sort: (row['sort'] as num?)?.toInt() ?? 0,
    );

Brand brandFromRow(Map<String, dynamic> row) => Brand(
      id: row['id']?.toString() ?? '',
      name: row['name'] as String? ?? '',
      nameEn: (row['name_en'] as String?)?.trim() ?? '',
      nameFr: (row['name_fr'] as String?)?.trim() ?? '',
      logoUrl: row['logo_url'] as String? ?? '',
      productCount: (row['product_count'] as num?)?.toInt() ?? 0,
      isFeatured: row['is_featured'] == true,
      featuredSort: (row['featured_sort'] as num?)?.toInt() ?? 0,
    );

Shop shopFromRow(Map<String, dynamic> row) => Shop(
      id: row['id'] as String? ?? '',
      name: row['name'] as String? ?? '',
      tagline: '',
      emoji: (row['emoji'] as String?)?.isNotEmpty == true
          ? row['emoji'] as String
          : '🏪',
      tint: kBlue,
      rating: (row['rating'] as num?)?.toDouble() ?? 4.8,
      minutes: (row['eta_minutes'] as num?)?.toInt() ?? 30,
      distanceKm: 0,
      promo: '',
      isFeatured: true,
    );

PromoBanner bannerFromRow(Map<String, dynamic> row) {
  final slotName = row['slot'] as String? ?? 'top';
  final slot = BannerSlot.values.firstWhere(
    (s) => s.name == slotName,
    orElse: () => BannerSlot.top,
  );
  return PromoBanner(
    id: row['id']?.toString() ?? '',
    slot: slot,
    eyebrow: (row['eyebrow'] as String?)?.isNotEmpty == true
        ? row['eyebrow'] as String
        : 'عرض',
    code: (row['code'] as String?)?.isNotEmpty == true
        ? row['code'] as String
        : null,
    imageUrl: (row['image_url'] as String?)?.isNotEmpty == true
        ? row['image_url'] as String
        : null,
    title: row['title'] as String? ?? '',
    subtitle: row['subtitle'] as String? ?? '',
    emoji: (row['emoji'] as String?)?.isNotEmpty == true
        ? row['emoji'] as String
        : '🎉',
    colors: [
      _hexColor(row['gradient_from'] as String?, kBlue),
      _hexColor(row['gradient_to'] as String?, kSky),
    ],
    cta: (row['cta'] as String?)?.isNotEmpty == true
        ? row['cta'] as String
        : 'اطلب دلوقتي',
    action: row['action'] as String? ?? '',
    actionValue: row['action_value'] as String? ?? '',
  );
}

Zone zoneFromRow(Map<String, dynamic> row) => Zone(
      id: row['id']?.toString() ?? '',
      name: row['name'] as String? ?? '',
      city: '',
      emoji: '📍',
      lat: (row['lat'] as num?)?.toDouble() ?? 30.0444,
      lng: (row['lng'] as num?)?.toDouble() ?? 31.2357,
      radiusKm: (row['radius_km'] as num?)?.toDouble() ?? 3,
      votes: (row['votes'] as num?)?.toInt() ?? 0,
      isActive: row['active'] as bool? ?? true,
      etaMinutes: (row['eta_minutes'] as num?)?.toInt() ?? 30,
      deliveryFee: (row['delivery_fee'] as num?)?.toDouble() ?? 12,
      polygon: [
        for (final p in (row['polygon'] as List? ?? []))
          if (p is Map && p['lat'] is num && p['lng'] is num)
            GeoPoint((p['lat'] as num).toDouble(), (p['lng'] as num).toDouble())
      ],
    );

/// The market site's own logo artwork, which the catalog sync stored as the
/// photo of thousands of products that have no real photo. It is not a product
/// photo, so it counts as "no photo" and the generated tile is shown instead.
const _placeholderImageMarkers = ['appp134290195783991699'];

String realImageUrl(String? url) {
  final value = (url ?? '').trim();
  if (value.isEmpty) return '';
  for (final marker in _placeholderImageMarkers) {
    if (value.contains(marker)) return '';
  }
  return value;
}

/// The catalog fills `subtitle` with the system word "generic" when a product
/// has none. Customers must never see it.
String cleanSubtitle(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty || text.toLowerCase() == 'generic') return '';
  return text;
}

/// Pack size read from the product name, e.g. "ميرو لبن بودرة 400 جم" gives
/// "400 جم". Null when the name carries no size.
String? packSizeFromName(String name) {
  final match = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(كجم|كيلو|جرام|جم|مل|لتر|ل|قطعة|قطع|حبة|حبات|حفاضة|حفاضه|بيضة|متر|سم)',
  ).firstMatch(name);
  if (match == null) return null;
  return '${match.group(1)} ${match.group(2)}';
}
