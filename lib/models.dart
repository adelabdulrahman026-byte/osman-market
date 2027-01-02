import 'package:flutter/material.dart';

import 'core/l10n.dart';
import 'core/theme.dart';
import 'core/weight.dart';

// ─────────────────────────────  Banners  ─────────────────────────────

enum BannerSlot { top, middle, bottom }

class PromoBanner {
  const PromoBanner({
    required this.id,
    required this.slot,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.colors,
    this.code,
    this.cta = 'اطلب دلوقتي',
    this.imageUrl,
    this.action = '',
    this.actionValue = '',
  });

  final String? imageUrl;

  final String id;
  final BannerSlot slot;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String emoji;
  final List<Color> colors;
  final String? code;
  final String cta;

  /// What the button does: 'product', 'page', 'link', or empty for the old
  /// behaviour (close the sheet and show the offers).
  final String action;

  /// The product id, the page name, or the URL the action points at.
  final String actionValue;
}

// ─────────────────────────────  Catalog  ─────────────────────────────

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colors,
    this.imageUrl = '',
    this.sort = 0,
    this.nameEn = '',
    this.nameFr = '',
  });

  final String imageUrl;

  /// The catalogue's own order for the home row.
  final int sort;
  final String id;
  final String name;
  final String emoji;
  final List<Color> colors;

  /// The same name in English and French, from the row. Empty until the
  /// merchant or the translation run fills it.
  final String nameEn;
  final String nameFr;

  /// The name the customer reads: their language, with Arabic as the fallback.
  String get displayName => nameInLang(name, nameEn, nameFr);
}

class Brand {
  const Brand({
    required this.id,
    required this.name,
    this.logoUrl = '',
    this.productCount = 0,
    this.isFeatured = false,
    this.featuredSort = 0,
    this.nameEn = '',
    this.nameFr = '',
  });

  final String id;
  final String name;
  final String logoUrl;
  final int productCount;

  /// Chosen for the home shelf, and where it sits there. Both are set on the
  /// brand row, so the shelf can be changed without a new build.
  final bool isFeatured;
  final int featuredSort;

  final String nameEn;
  final String nameFr;

  /// The name the customer reads: their language, with Arabic as the fallback.
  String get displayName => nameInLang(name, nameEn, nameFr);
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.price,
    required this.unit,
    required this.categoryId,
    this.categoryOverride = '',
    required this.emoji,
    required this.tint,
    this.oldPrice,
    this.onlinePrice,
    this.discountActive = true,
    this.rating = 4.8,
    this.reviews = 120,
    this.badge,
    this.description = '',
    this.features = const [],
    this.shopName = 'سوبر ماركت عثمان',
    this.shopEmoji = '🏬',
    this.isPopular = false,
    this.brandId = '',
    this.imageUrl = '',
    this.barcode = '',
    this.stock = 100,
    this.lowStockThreshold = 5,
    this.vatPercent = 0,
    this.vatIncluded = true,
    this.priceLocked = false,
    this.weightGrams,
    this.weighedByCategory = false,
    this.unit2Label = '',
    this.unit2Price,
    this.unit2Barcode = '',
    this.unit2Factor,
    this.piecesPerUnit = 1,
    this.nameEn = '',
    this.nameFr = '',
  });

  final String id;
  final String name;
  final String subtitle;
  final double price;

  /// The same name in English and French, from the row. Empty until the
  /// merchant or the translation run fills it.
  final String nameEn;
  final String nameFr;

  /// The name the customer reads: their language, with Arabic as the fallback.
  String get displayName => nameInLang(name, nameEn, nameFr);
  final double? oldPrice;

  /// The till's own online price for this product, when it has one. Lower than
  /// [price] means the shop is running a promotion on it.
  final double? onlinePrice;

  /// Whether that promotion is switched on. Turning a discount off keeps the
  /// online price on the row, so switching it back on restores the same
  /// number instead of asking the merchant to type it again.
  final bool discountActive;
  final String unit;
  final String categoryId;

  /// The department the merchant or the office chose for this product, when it
  /// differs from the till's group. The POS sync rewrites `category_id` on
  /// every item sync, so a choice that must survive it lives here.
  final String categoryOverride;

  /// Which department the app shows this product in: the override when there
  /// is one, the till's group otherwise.
  String get effectiveCategoryId =>
      categoryOverride.trim().isEmpty ? categoryId : categoryOverride;
  final String emoji;
  final Color tint;
  final double rating;
  final int reviews;
  final String? badge;
  final String description;
  final List<String> features;
  final String shopName;
  final String shopEmoji;
  final bool isPopular;

  /// Brand id from the catalog (products.brand_id). Empty when unbranded.
  final String brandId;

  /// Public URL of the product photo (Supabase Storage), or a local file
  /// path in demo mode. Empty shows a neutral photo placeholder.
  final String imageUrl;

  /// The market's product code / EAN barcode scanned at verification time.
  final String barcode;
  final double stock;

  /// A product the merchant has none of cannot be ordered.
  bool get inStock => stock > 0;

  /// True when the shop sells this product by weight: its unit is a weight
  /// unit, or it sits in the shop's «الأوزان» department. Set at catalogue
  /// load, because the department is a name the product row does not carry.
  bool get soldByWeight => isWeightUnit(unit) || weighedByCategory;

  /// Set when the product's department is «الأوزان».
  final bool weighedByCategory;

  /// The till's second purchase unit for this product («كرتونة», «علبة»).
  /// Empty when the product is sold in one unit only.
  final String unit2Label;

  /// The shelf price of one [unit2Label]. Null when the till has no price for
  /// that unit, or when the label is a bundle offer rather than a real unit.
  final double? unit2Price;

  /// The barcode printed on the second unit, when the till has one.
  final String unit2Barcode;

  /// How many unit-1 pieces one second unit holds (till unit2c / unit2cby).
  final double? unit2Factor;

  /// On the copy built by [asUnit2]: pieces in one of the units being sold.
  /// 1 for the normal product.
  final double piecesPerUnit;

  /// True when this product can be bought by a second unit with its own price.
  bool get hasUnit2 => unit2Label.trim().isNotEmpty && (unit2Price ?? 0) > 0;

  /// The same product, priced and labelled as its second unit. The customer
  /// sees «كرتونة» at the carton price, and [piecesPerUnit] lets the order
  /// send the base-piece count the till expects.
  Product asUnit2() {
    final factor = (unit2Factor ?? 1) <= 0 ? 1.0 : unit2Factor!;
    final pieces = factor > 1 ? factor : 1.0;
    return Product(
      id: id,
      name: name,
      subtitle: subtitle,
      price: unit2Price ?? price,
      unit: unit2Label,
      categoryId: categoryId,
      emoji: emoji,
      tint: tint,
      oldPrice: null,
      rating: rating,
      reviews: reviews,
      badge: badge,
      description: description,
      features: features,
      shopName: shopName,
      shopEmoji: shopEmoji,
      isPopular: isPopular,
      brandId: brandId,
      imageUrl: imageUrl,
      barcode: unit2Barcode.trim().isEmpty ? barcode : unit2Barcode,
      stock: pieces > 1 ? (stock / pieces).floorToDouble() : stock,
      lowStockThreshold: lowStockThreshold,
      vatPercent: vatPercent,
      vatIncluded: vatIncluded,
      priceLocked: priceLocked,
      weightGrams: weightGrams,
      weighedByCategory: weighedByCategory,
      piecesPerUnit: pieces,
    );
  }

  final int lowStockThreshold;
  final double vatPercent;
  final bool vatIncluded;

  /// True when the merchant pinned this price by hand (products.merchant_locked
  /// contains `price`). A locked price is the price everywhere; the market site
  /// does not get to overwrite it.
  final bool priceLocked;

  /// The product's weight in grams, when the market's own system has it. Null
  /// means the split falls back to the category weight.
  final int? weightGrams;
  double vatFor(double gross) => vatPercent <= 0
      ? 0
      : vatIncluded
          ? gross * vatPercent / (100 + vatPercent)
          : gross * vatPercent / 100;

  /// What the customer pays for one of these.
  ///
  /// The till's online price is the price the shop charges online, so it is
  /// the selling price whenever it is lower than the shelf price; otherwise
  /// the shelf price is what is charged.
  double get sellingPrice {
    if (!discountActive) return price;
    final online = onlinePrice;
    if (online != null && online > 0 && online < price) return online;
    return price;
  }

  /// The price to strike through, when there is a real discount: the shelf
  /// price for an online price, or a hand-set old price.
  double? get compareAtPrice {
    if (!discountActive) return null;
    if (sellingPrice < price) return price;
    if (oldPrice != null && oldPrice! > price) return oldPrice;
    return null;
  }

  /// Whether the row carries a discount at all, switched on or off. The
  /// merchant screen lists these, so an off one can be switched back on.
  bool get hasDiscountValue {
    final online = onlinePrice;
    if (online != null && online > 0 && online < price) return true;
    return oldPrice != null && oldPrice! > price;
  }

  /// How much the customer saves on one, in pounds.
  double get savingsAmount {
    final compare = compareAtPrice;
    if (compare == null) return 0;
    return compare - sellingPrice;
  }

  /// The discount the shop is running, as a percentage.
  ///
  /// The till sends its own online price for the products it has a promotion
  /// on, and that is the price the customer is charged, so it wins when it is
  /// lower than the shelf price. A struck-through old price is the fallback
  /// for products the merchant discounted by hand.
  int get discountPercent {
    if (!discountActive) return 0;
    final online = onlinePrice;
    if (online != null && online > 0 && online < price) {
      return (((price - online) / price) * 100).round();
    }
    if (oldPrice == null || oldPrice! <= price) return 0;
    return (((oldPrice! - price) / oldPrice!) * 100).round();
  }

  /// The same product with its promotion switched on or off. The online price
  /// stays on the row either way.
  Product withDiscountActive(bool active) => Product(
        id: id,
        name: name,
        nameEn: nameEn,
        nameFr: nameFr,
        subtitle: subtitle,
        price: price,
        oldPrice: oldPrice,
        onlinePrice: onlinePrice,
        discountActive: active,
        unit: unit,
        categoryId: categoryId,
        categoryOverride: categoryOverride,
        emoji: emoji,
        tint: tint,
        rating: rating,
        reviews: reviews,
        badge: badge,
        description: description,
        features: features,
        shopName: shopName,
        shopEmoji: shopEmoji,
        isPopular: isPopular,
        brandId: brandId,
        imageUrl: imageUrl,
        barcode: barcode,
        stock: stock,
        lowStockThreshold: lowStockThreshold,
        vatPercent: vatPercent,
        vatIncluded: vatIncluded,
        priceLocked: priceLocked,
        weightGrams: weightGrams,
        weighedByCategory: weighedByCategory,
        piecesPerUnit: piecesPerUnit,
        unit2Label: unit2Label,
        unit2Price: unit2Price,
        unit2Barcode: unit2Barcode,
        unit2Factor: unit2Factor,
      );

  /// The same product at a different price. Used when the market site's live
  /// price must travel with the item into the cart, so the customer is never
  /// charged a price the site no longer has.
  Product withPrice(double newPrice) => Product(
        id: id,
        name: name,
        subtitle: subtitle,
        price: newPrice,
        oldPrice: oldPrice,
        onlinePrice: onlinePrice,
        discountActive: discountActive,
        unit: unit,
        categoryId: categoryId,
        emoji: emoji,
        tint: tint,
        rating: rating,
        reviews: reviews,
        badge: badge,
        description: description,
        features: features,
        shopName: shopName,
        shopEmoji: shopEmoji,
        isPopular: isPopular,
        brandId: brandId,
        imageUrl: imageUrl,
        barcode: barcode,
        stock: stock,
        lowStockThreshold: lowStockThreshold,
        vatPercent: vatPercent,
        vatIncluded: vatIncluded,
        priceLocked: priceLocked,
        weightGrams: weightGrams,
        weighedByCategory: weighedByCategory,
        // A line that was a carton stays a carton: the pieces in it and the
        // till's own unit-2 facts must survive a price move, or the order
        // would send one piece instead of thirty.
        piecesPerUnit: piecesPerUnit,
        unit2Label: unit2Label,
        unit2Price: unit2Price,
        unit2Barcode: unit2Barcode,
        unit2Factor: unit2Factor,
      );
}

class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.tagline,
    required this.emoji,
    required this.tint,
    required this.rating,
    required this.minutes,
    required this.distanceKm,
    required this.promo,
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final String tagline;
  final String emoji;
  final Color tint;
  final double rating;
  final int minutes;
  final double distanceKm;
  final String promo;
  final bool isFeatured;
}

// ─────────────────────────────  Zones  ─────────────────────────────

class Zone {
  const Zone({
    required this.id,
    required this.name,
    required this.city,
    required this.emoji,
    required this.lat,
    required this.lng,
    required this.radiusKm,
    required this.votes,
    this.isActive = true,
    this.etaMinutes = 25,
    this.deliveryFee = 12,
    this.polygon = const [],
  });

  final String id;
  final String name;
  final String city;
  final String emoji;
  final double lat;
  final double lng;
  final double radiusKm;
  final int votes;
  final bool isActive;
  final int etaMinutes;
  final double deliveryFee;
  final List<GeoPoint> polygon;

  Zone copyWith({int? votes}) => Zone(
        id: id,
        name: name,
        city: city,
        emoji: emoji,
        lat: lat,
        lng: lng,
        radiusKm: radiusKm,
        votes: votes ?? this.votes,
        isActive: isActive,
        etaMinutes: etaMinutes,
        deliveryFee: deliveryFee,
        polygon: polygon,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'city': city,
        'emoji': emoji,
        'lat': lat,
        'lng': lng,
        'radius_km': radiusKm,
        'votes': votes,
        'is_active': isActive,
        'eta_minutes': etaMinutes,
        'delivery_fee': deliveryFee,
        'polygon': [
          for (final p in polygon) {'lat': p.lat, 'lng': p.lng}
        ],
      };
}

class GeoPoint {
  const GeoPoint(this.lat, this.lng);
  final double lat;
  final double lng;
}

// ─────────────────────────────  Cart  ─────────────────────────────

/// What the server says a promo code is worth for a given basket. It is a
/// preview only: the order trigger prices the order itself with the same rule,
/// so this number is for the customer to read before confirming, never for the
/// app to act on.
class PromoPreview {
  const PromoPreview({
    required this.ok,
    this.code = '',
    this.discount = 0,
    this.kind = '',
    this.value = 0,
    this.message = '',
  });

  final bool ok;
  final String code;

  /// Money off the order, as the server computed it.
  final double discount;

  /// percent | amount | free_delivery
  final String kind;

  /// The code's own number: 15 for 15%, 20 for 20 pounds, unused for free
  /// delivery.
  final double value;

  /// Why the code was refused, in the server's words.
  final String message;

  factory PromoPreview.fromJson(Map<String, dynamic> raw) => PromoPreview(
        ok: raw['ok'] == true,
        code: raw['code']?.toString() ?? '',
        discount: (raw['discount'] as num?)?.toDouble() ?? 0,
        kind: raw['kind']?.toString() ?? '',
        value: (raw['value'] as num?)?.toDouble() ?? 0,
        message: raw['message']?.toString() ?? '',
      );
}

/// One replacement the market offered for a sold-out line. The market can
/// offer several; the customer picks one or declines them all.
class SubstituteOption {
  const SubstituteOption({
    this.productId = '',
    required this.name,
    required this.price,
    this.imageUrl = '',
  });

  final String productId;
  final String name;
  final double price;
  final String imageUrl;

  factory SubstituteOption.fromJson(Map<String, dynamic> raw) =>
      SubstituteOption(
        productId: raw['product_id'] as String? ?? '',
        name: raw['name'] as String? ?? '',
        price: (raw['price'] as num?)?.toDouble() ?? 0,
        imageUrl: raw['image_url'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'name': name,
        'price': price,
        'image_url': imageUrl,
      };
}

class CartLine {
  CartLine({
    required this.product,
    required this.quantity,
    this.requestedQuantity,
    this.actualQuantity,
    this.priceOverride,
    this.lineId = '',
    this.lineStatus = 'ok',
    this.substituteName = '',
    this.substituteImageUrl = '',
    this.substitutePrice,
    this.substituteOptions = const [],
    this.substituteOfferedAt,
  });

  /// The product as it sits in the cart. Its price is the price the customer
  /// was shown, and it is replaced when a live check moves the market price.
  Product product;

  /// How many of this line: whole pieces for a normal product, kilos to three
  /// decimals for one sold by weight.
  double quantity;

  /// What the customer asked for, kept when the scale weight replaces
  /// [quantity] so the order can show both.
  double? requestedQuantity;

  /// The weight the market's scale actually showed, once it has weighed.
  double? actualQuantity;

  /// The price per kilo this line was agreed at, when the customer ordered by
  /// amount: the line then costs exactly what they typed, not a piastre more
  /// because the weight was rounded to the gram.
  double? priceOverride;

  /// The price one unit of this line costs.
  double get price => priceOverride ?? product.sellingPrice;

  /// The price before the shop's discount, when this line had one. The order
  /// keeps it at the moment it was placed, so the invoice reads the same
  /// months later.
  double? get listPrice {
    final was = product.compareAtPrice;
    if (was == null || was <= price) return null;
    return was;
  }

  /// What the discount took off this whole line, in pounds.
  double get savedAmount {
    final was = listPrice;
    if (was == null) return 0;
    return roundMoney((was - price) * quantity);
  }

  /// Server-side order_lines.id — empty for cart lines and demo orders.
  String lineId;

  /// ok | substitute_offered | substituted | removed
  String lineStatus;

  /// The substitute the market offered (when lineStatus is substitute_offered
  /// or substituted).
  String substituteName;
  String substituteImageUrl;
  double? substitutePrice;

  /// Every replacement the market offered for this line, in their order. One
  /// entry is the common case; more than one is the market giving a choice.
  List<SubstituteOption> substituteOptions;

  /// Time recorded by the server when a replacement was offered.
  DateTime? substituteOfferedAt;

  bool get offerOpen => lineStatus == 'substitute_offered';

  /// True when the market offered a list the customer has to pick from.
  bool get hasSubstituteChoices => substituteOptions.length > 1;

  /// The money this line costs. A weighed line multiplies a fractional weight
  /// by the kilo price, so the product is rounded to the piastre here - the
  /// order's subtotal is the sum of these, and it has to add up on a receipt.
  double get total => roundMoney(price * quantity);

  bool get isWeighed => product.soldByWeight;

  /// The weight the customer asked for: what they chose, or the billed
  /// quantity when the line was never re-weighed.
  double get wantedQuantity => requestedQuantity ?? quantity;

  /// The scale weight once the market has weighed, else null.
  double? get weighedQuantity => actualQuantity;

  /// True once the market has replaced the requested weight with the scale's.
  bool get wasWeighed => actualQuantity != null;

  /// How much heavier or lighter the real weight came out, in kilos. Positive
  /// means the customer got more than they asked for.
  double get weightDifference => actualQuantity == null
      ? 0
      : roundWeight(actualQuantity! - wantedQuantity);

  /// How much the final price moved from what the customer expected, in money.
  double get priceDifference {
    if (actualQuantity == null) return 0;
    return roundMoney(price * actualQuantity! - price * wantedQuantity);
  }

  Map<String, dynamic> toJson() => {
        'product_id': product.id,
        'product_name': product.name,
        'image_url': product.imageUrl,
        'barcode': product.barcode,
        'unit': product.unit,
        'pieces_per_unit': product.piecesPerUnit,
        'price': price,
        'vat_percent': product.vatPercent,
        'vat_included': product.vatIncluded,
        'quantity': quantity,
        'requested_quantity': requestedQuantity,
        'actual_quantity': actualQuantity,
        'id': lineId,
        'status': lineStatus,
        'substitute_name': substituteName,
        'substitute_image_url': substituteImageUrl,
        'substitute_price': substitutePrice,
        'substitute_options': [
          for (final option in substituteOptions) option.toJson(),
        ],
      };
}

/// One line whose market price moved under the customer's feet.
class PriceChange {
  const PriceChange({
    required this.productId,
    required this.name,
    required this.oldPrice,
    required this.newPrice,
  });

  final String productId;
  final String name;
  final double oldPrice;
  final double newPrice;

  bool get wentUp => newPrice > oldPrice;
  double get difference => (newPrice - oldPrice).abs();
}

class Address {
  Address({
    this.id = '',
    this.building = '',
    this.apartment = '',
    this.floor = '',
    this.notes = '',
    required this.label,
    required this.details,
    required this.zoneName,
    // Never a person's name and never a placeholder number: an address with no
    // receiver is empty, and the app fills it from the signed-in profile.
    this.receiver = '',
    this.phone = '',
    this.hasPin = false,
    this.lat = 30.0444,
    this.lng = 31.2357,
  });

  final String id, building, apartment, floor, notes;
  final String label;
  final String details;
  final String zoneName;
  final String receiver;
  final String phone;
  final bool hasPin;
  final double lat;
  final double lng;

  String get fullDetails => [
        details,
        if (building.isNotEmpty) 'عمارة $building',
        if (floor.isNotEmpty) 'الدور $floor',
        if (apartment.isNotEmpty) 'شقة $apartment',
        if (notes.isNotEmpty) 'ملاحظة: $notes'
      ].where((s) => s.isNotEmpty).join('، ');

  Address copyWith({
    String? id,
    building,
    apartment,
    floor,
    notes,
    String? label,
    String? details,
    String? zoneName,
    String? receiver,
    String? phone,
    bool? hasPin,
    double? lat,
    double? lng,
  }) =>
      Address(
        id: id ?? this.id,
        building: building ?? this.building,
        apartment: apartment ?? this.apartment,
        floor: floor ?? this.floor,
        notes: notes ?? this.notes,
        label: label ?? this.label,
        details: details ?? this.details,
        zoneName: zoneName ?? this.zoneName,
        receiver: receiver ?? this.receiver,
        phone: phone ?? this.phone,
        hasPin: hasPin ?? this.hasPin,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'building': building,
        'apartment': apartment,
        'floor': floor,
        'notes': notes,
        'label': label,
        'details': details,
        'zone': zoneName,
        'receiver': receiver,
        'phone': phone,
        'has_pin': hasPin,
        'lat': lat,
        'lng': lng,
      };

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json['id']?.toString() ?? '',
        building: json['building']?.toString() ?? '',
        apartment: json['apartment']?.toString() ?? '',
        floor: json['floor']?.toString() ?? '',
        notes: json['notes']?.toString() ?? '',
        label: json['label'] as String? ?? 'البيت',
        details: json['details'] as String? ?? '',
        zoneName: json['zone'] as String? ?? '',
        receiver: json['receiver'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        hasPin: json['has_pin'] == true,
        lat: (json['lat'] as num?)?.toDouble() ?? 30.0444,
        lng: (json['lng'] as num?)?.toDouble() ?? 31.2357,
      );
}

// ─────────────────────────────  Payments  ─────────────────────────────

enum PaymentMethod { cash, card, fawry, wallet, osmanPay }

extension PaymentMethodX on PaymentMethod {
  String get label => switch (this) {
        PaymentMethod.cash => tr('method.cash'),
        PaymentMethod.card => tr('method.card'),
        PaymentMethod.fawry => tr('method.fawry'),
        PaymentMethod.wallet => tr('method.wallet'),
        PaymentMethod.osmanPay => tr('method.osmanPay'),
      };

  String get subtitle => switch (this) {
        PaymentMethod.cash => tr('method.cashSub'),
        PaymentMethod.card => tr('method.cardSub'),
        PaymentMethod.fawry => tr('method.fawrySub'),
        PaymentMethod.wallet => tr('method.walletSub'),
        PaymentMethod.osmanPay => tr('method.osmanPaySub'),
      };

  String get emoji => switch (this) {
        PaymentMethod.cash => '💵',
        PaymentMethod.card => '💳',
        PaymentMethod.fawry => '🏪',
        PaymentMethod.wallet => '📱',
        PaymentMethod.osmanPay => '👛',
      };

  IconData get icon => switch (this) {
        PaymentMethod.cash => Icons.payments_rounded,
        PaymentMethod.card => Icons.credit_card_rounded,
        PaymentMethod.fawry => Icons.storefront_rounded,
        PaymentMethod.wallet => Icons.smartphone_rounded,
        PaymentMethod.osmanPay => Icons.account_balance_wallet_rounded,
      };

  bool get isOnline => this != PaymentMethod.cash;

  String get badge => switch (this) {
        // The shop's own wallet is the newest way to pay, so the card — the
        // one most customers reach for — is what the chip points at.
        PaymentMethod.cash => '',
        PaymentMethod.card => 'الأكثر استخدامًا',
        PaymentMethod.fawry => 'كود فوري',
        PaymentMethod.wallet => '',
        PaymentMethod.osmanPay => '',
      };
}

enum PaymentState {
  none,
  authorized,
  captured,
  cashOnDelivery,
  failed,
  refunded
}

extension PaymentStateX on PaymentState {
  String get label => switch (this) {
        PaymentState.none => tr('payState.none'),
        PaymentState.authorized => tr('payState.authorized'),
        PaymentState.captured => tr('payState.captured'),
        PaymentState.cashOnDelivery => tr('payState.cashOnDelivery'),
        PaymentState.failed => tr('payState.failed'),
        PaymentState.refunded => tr('payState.refunded'),
      };

  Color get color => switch (this) {
        PaymentState.authorized => kAmber,
        PaymentState.captured => kMint,
        PaymentState.cashOnDelivery => kBlue,
        PaymentState.failed => kRose,
        PaymentState.refunded => kMuted,
        PaymentState.none => kMuted,
      };

  bool get isPaid => this == PaymentState.captured;
}

// ─────────────────────────────  Orders  ─────────────────────────────

enum OrderStatus {
  /// A card order whose money has not landed yet. The market never sees it:
  /// the server keeps it out of the merchant's list until the payment webhook
  /// confirms, and cancels it by itself if the customer walks away.
  awaitingPayment,
  awaitingMerchant,
  confirmed,
  preparing,
  onTheWay,
  delivered,
  cancelled,
}

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
        OrderStatus.awaitingPayment => tr('status.awaitingPayment'),
        OrderStatus.awaitingMerchant => tr('status.awaitingMerchant'),
        OrderStatus.confirmed => tr('status.confirmed'),
        OrderStatus.preparing => tr('status.preparing'),
        OrderStatus.onTheWay => tr('status.onTheWay'),
        OrderStatus.delivered => tr('status.delivered'),
        OrderStatus.cancelled => tr('status.cancelled'),
      };

  String get hint => switch (this) {
        OrderStatus.awaitingPayment => tr('statusHint.awaitingPayment'),
        OrderStatus.awaitingMerchant => tr('statusHint.awaitingMerchant'),
        OrderStatus.confirmed => tr('statusHint.confirmed'),
        OrderStatus.preparing => tr('statusHint.preparing'),
        OrderStatus.onTheWay => tr('statusHint.onTheWay'),
        OrderStatus.delivered => tr('statusHint.delivered'),
        OrderStatus.cancelled => tr('statusHint.cancelled'),
      };

  int get step => switch (this) {
        OrderStatus.awaitingPayment => 0,
        OrderStatus.awaitingMerchant => 0,
        OrderStatus.confirmed => 1,
        OrderStatus.preparing => 2,
        OrderStatus.onTheWay => 3,
        OrderStatus.delivered => 4,
        OrderStatus.cancelled => 0,
      };

  IconData get icon => switch (this) {
        OrderStatus.awaitingPayment => Icons.credit_card_rounded,
        OrderStatus.awaitingMerchant => Icons.hourglass_top_rounded,
        OrderStatus.confirmed => Icons.verified_rounded,
        OrderStatus.preparing => Icons.inventory_2_rounded,
        OrderStatus.onTheWay => Icons.delivery_dining_rounded,
        OrderStatus.delivered => Icons.check_circle_rounded,
        OrderStatus.cancelled => Icons.cancel_rounded,
      };
}

const kSubstituteCallAfter = Duration(minutes: 5);

class Order {
  Order({
    required this.id,
    required this.code,
    required this.lines,
    required this.subtotal,
    this.vatAmount = 0,
    this.vatAdded = 0,
    required this.deliveryFee,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    required this.paymentState,
    required this.status,
    required this.createdAt,
    required this.address,
    required this.zoneName,
    required this.etaMinutes,
    this.paymentReference,
    this.fawryCode,
    this.promoCode,
    this.note = '',
    this.merchantConfirmed = false,
    this.scheduledFor,
    this.tipEgp = 0,
    this.paymentFeeEgp = 0,
    this.capturedAt,
    this.paymentPageUrl,
    this.driverName = '',
    this.driverVehicleType = '',
    this.driverVehicleModel = '',
    this.driverPlateNumber = '',
    this.driverPhone = '',
    this.driverPhotoUrl = '',
    this.pickupPhotoUrl = '',
    this.dispatchedAt,
    this.deliveredAt,
    this.customerName = '',
    this.customerPhone = '',
    this.isTestPayment = false,
    this.needsReview = false,
    this.reviewReason = '',
    this.refundedAmount = 0,
    this.shiftId = '',
    this.confirmedBy = '',
    this.confirmedByName = '',
  });

  final String id;
  final String code;

  /// الشيفت اللي الطلب اتسجل عليه، والكاشير اللي أكده. فاضيين على الطلبات
  /// القديمة وعلى الطلبات اللي اتأكدت قبل ما الشيفتات تتسجل.
  final String shiftId;
  final String confirmedBy;
  final String confirmedByName;

  /// Who placed the order, from their account (profiles.name / profiles.phone).
  /// The address snapshot carries a receiver and a phone too, but those are
  /// what the customer typed into the address form, and every order placed
  /// before that form was filled in carries the app's placeholder instead.
  /// So the account wins, and the snapshot is only the fallback.
  final String customerName;
  final String customerPhone;

  /// الاسم اللي بيتعرض للعميل: اسمه، وإلا اللي كتبه في العنوان، وإلا رقمه.
  ///
  /// بعض الحسابات بترجّع معرّفها (UUID) في خانة الاسم، والمعرّف ده مش اسم
  /// يتعرض لحد — بنشيله وننزل على الرقم.
  String get customerDisplayName {
    for (final candidate in [customerName, address.receiver]) {
      final shown = candidate.trim();
      if (shown.isNotEmpty && !_looksLikeAccountId(shown)) return shown;
    }
    final phone = customerDisplayPhone;
    if (phone.isNotEmpty) return phone;
    return 'عميل';
  }

  bool _looksLikeAccountId(String value) => RegExp(
          r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
          r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')
      .hasMatch(value);

  String get customerDisplayPhone =>
      customerPhone.trim().isNotEmpty ? customerPhone.trim() : address.phone;

  /// Whether there is a real number to dial. A staff account without the
  /// view_phone permission gets the number masked («012****0595»), and dialling
  /// that cannot connect, so the call buttons are not shown at all.
  bool get customerPhoneDialable {
    final phone = customerDisplayPhone.trim();
    return phone.isNotEmpty && !phone.contains('*');
  }

  final List<CartLine> lines;
  final double subtotal;
  final double vatAmount;
  final double vatAdded;
  final double deliveryFee;
  final double discount;
  final double total;
  final PaymentMethod paymentMethod;
  final PaymentState paymentState;
  final OrderStatus status;
  final DateTime createdAt;

  /// When this order runs, for an order placed while the shop was closed.
  /// Null is a normal order. While it is in the future the merchant sees it as
  /// scheduled and cannot start preparing it.
  final DateTime? scheduledFor;

  /// The tip the customer added for the captain, in pounds. Part of the total.
  final double tipEgp;

  /// The merchant's fee for the way this order was paid, in pounds.
  final double paymentFeeEgp;

  /// True while this order is still waiting for the shop to open.
  bool get isScheduled =>
      scheduledFor != null && scheduledFor!.isAfter(DateTime.now());
  final Address address;
  final String zoneName;
  final int etaMinutes;
  final String? paymentReference;

  /// True when this order was paid with the merchant's test switch on: the
  /// checkout completed without the gateway, and no money moved. Stamped at
  /// creation and never recomputed, so turning the switch off later cannot
  /// turn a test order into a real one.
  final bool isTestPayment;

  /// Money landed on an order that was already cancelled. It is neither
  /// fulfilled nor written off by itself: someone has to reconcile or refund
  /// it, so both sides see it flagged.
  final bool needsReview;
  final String reviewReason;

  /// How much of this order has already gone back to the customer's card. A
  /// refund of the price difference is a partial refund: the order stays paid,
  /// and this is the part that came back.
  final double refundedAmount;

  /// What is still charged on the order: the paid amount minus what came back.
  double get chargedAmount =>
      (total - refundedAmount).clamp(0, double.infinity).toDouble();

  final String? fawryCode;
  final String? promoCode;
  final String note;
  final bool merchantConfirmed;
  final DateTime? capturedAt;

  /// Paymob (or gateway) hosted payment page to finish an online payment.
  final String? paymentPageUrl;

  /// Assigned driver details (empty until a driver claims the order).
  final String driverName;
  final String driverVehicleType, driverVehicleModel, driverPlateNumber;
  final String driverPhone;

  /// Public photo of the courier delivering this order (copied onto the
  /// order by the server at claim time). Empty when none was set yet.
  final String driverPhotoUrl;

  /// Photo the driver takes of the order before dispatch.
  final String pickupPhotoUrl;
  final DateTime? dispatchedAt;
  final DateTime? deliveredAt;

  /// How many items the order holds. A weighed line counts as one item, the
  /// way a customer counts a bag of nuts as one thing, not as 0.25 of a thing.
  int get itemCount => lines.fold(
      0, (sum, line) => sum + (line.isWeighed ? 1 : line.quantity.round()));

  /// What the shop's discounts took off this order, in pounds: the sum of
  /// what every discounted line saved.
  double get savedTotal => roundMoney(
      lines.fold<double>(0, (sum, line) => sum + line.savedAmount));

  /// When the oldest substitute offer still waiting on the customer went out.
  /// Lines offered before the timestamp column existed fall back to the order
  /// time, which can only make the wait look longer, never shorter.
  DateTime? get oldestOpenOfferAt {
    DateTime? oldest;
    for (final line in lines) {
      if (!line.offerOpen) continue;
      final at = line.substituteOfferedAt ?? createdAt;
      if (oldest == null || at.isBefore(oldest)) oldest = at;
    }
    return oldest;
  }

  /// True once a customer has left a substitute offer unanswered for
  /// [kSubstituteCallAfter], so the market may settle it by phone instead.
  bool offerNeedsCall(DateTime now) {
    final at = oldestOpenOfferAt;
    return at != null && now.difference(at) >= kSubstituteCallAfter;
  }

  Order copyWith({
    bool? isTestPayment,
    bool? needsReview,
    String? reviewReason,
    double? refundedAmount,
    PaymentState? paymentState,
    OrderStatus? status,
    bool? merchantConfirmed,
    DateTime? scheduledFor,
    double? tipEgp,
    double? paymentFeeEgp,
    DateTime? capturedAt,
    String? paymentReference,
    int? etaMinutes,
    List<CartLine>? lines,
    double? subtotal,
    double? total,
    double? vatAmount,
    double? vatAdded,
    double? deliveryFee,
    double? discount,
    String? promoCode,
    String? fawryCode,
    String? paymentPageUrl,
    String? driverName,
    driverVehicleType,
    driverVehicleModel,
    driverPlateNumber,
    String? driverPhone,
    String? driverPhotoUrl,
    String? pickupPhotoUrl,
    DateTime? dispatchedAt,
    DateTime? deliveredAt,
  }) =>
      Order(
        id: id,
        code: code,
        lines: lines ?? this.lines,
        subtotal: subtotal ?? this.subtotal,
        vatAmount: vatAmount ?? this.vatAmount,
        vatAdded: vatAdded ?? this.vatAdded,
        deliveryFee: deliveryFee ?? this.deliveryFee,
        discount: discount ?? this.discount,
        total: total ?? this.total,
        paymentMethod: paymentMethod,
        paymentState: paymentState ?? this.paymentState,
        status: status ?? this.status,
        createdAt: createdAt,
        address: address,
        zoneName: zoneName,
        etaMinutes: etaMinutes ?? this.etaMinutes,
        paymentReference: paymentReference ?? this.paymentReference,
        isTestPayment: isTestPayment ?? this.isTestPayment,
        needsReview: needsReview ?? this.needsReview,
        reviewReason: reviewReason ?? this.reviewReason,
        refundedAmount: refundedAmount ?? this.refundedAmount,
        fawryCode: fawryCode ?? this.fawryCode,
        promoCode: promoCode ?? this.promoCode,
        note: note,
        merchantConfirmed: merchantConfirmed ?? this.merchantConfirmed,
        scheduledFor: scheduledFor ?? this.scheduledFor,
        tipEgp: tipEgp ?? this.tipEgp,
        paymentFeeEgp: paymentFeeEgp ?? this.paymentFeeEgp,
        capturedAt: capturedAt ?? this.capturedAt,
        paymentPageUrl: paymentPageUrl ?? this.paymentPageUrl,
        driverName: driverName ?? this.driverName,
        driverVehicleType: driverVehicleType ?? this.driverVehicleType,
        driverVehicleModel: driverVehicleModel ?? this.driverVehicleModel,
        driverPlateNumber: driverPlateNumber ?? this.driverPlateNumber,
        driverPhone: driverPhone ?? this.driverPhone,
        driverPhotoUrl: driverPhotoUrl ?? this.driverPhotoUrl,
        pickupPhotoUrl: pickupPhotoUrl ?? this.pickupPhotoUrl,
        dispatchedAt: dispatchedAt ?? this.dispatchedAt,
        deliveredAt: deliveredAt ?? this.deliveredAt,
      );

  /// Claimed by a captain that the shop has not handed the order to yet.
  bool get claimedNotDispatched =>
      status == OrderStatus.onTheWay && dispatchedAt == null;

  /// What the customer's headline says. Three honest states: no captain yet,
  /// a captain at the counter, and actually on the way.
  String get statusHeadline {
    if (status == OrderStatus.onTheWay) {
      return dispatchedAt == null
          ? 'الكابتن في المتجر بيستلم طلبك'
          : 'في الطريق إليك';
    }
    return status.label;
  }

  /// The line under the headline, kept consistent with it.
  String get statusSubline {
    if (status == OrderStatus.onTheWay) {
      return dispatchedAt == null
          // He is picking it up, not on the road. The headline says the same
          // thing; a subline that says he left puts the lie straight back.
          ? 'الكابتن بيستلم الطلب من المتجر دلوقتي — هيمشي عليك أول ما يخلص.'
          : 'الكابتن في الطريق ليك.';
    }
    return status.hint;
  }

  /// Which step of the tracker is current. A claimed order that the shop has
  /// not handed over is still being prepared, not on the road, so the tracker
  /// must not light up «في الطريق» while the headline says he is at the store.
  int get timelineStep {
    if (claimedNotDispatched) return 2;
    return switch (status) {
      OrderStatus.awaitingPayment => 0,
      OrderStatus.awaitingMerchant => 0,
      OrderStatus.confirmed => 1,
      OrderStatus.preparing => 2,
      OrderStatus.onTheWay => 3,
      OrderStatus.delivered => 4,
      OrderStatus.cancelled => 0,
    };
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'lines': lines.map((l) => l.toJson()).toList(),
        'subtotal': subtotal,
        'vat_amount': vatAmount,
        'vat_added': vatAdded,
        'delivery_fee': deliveryFee,
        'discount': discount,
        'total': total,
        'payment_method': paymentMethod.name,
        'payment_state': paymentState.name,
        'is_test_payment': isTestPayment,
        'status': status.name,
        'created_at': createdAt.toIso8601String(),
        'address': address.toJson(),
        'zone': zoneName,
        'eta_minutes': etaMinutes,
        'payment_reference': paymentReference,
        'fawry_code': fawryCode,
        'promo_code': promoCode,
        'note': note,
        'merchant_confirmed': merchantConfirmed,
        'captured_at': capturedAt?.toIso8601String(),
        'payment_page_url': paymentPageUrl,
        'driver_name': driverName,
        'driver_vehicle_type': driverVehicleType,
        'driver_vehicle_model': driverVehicleModel,
        'driver_plate_number': driverPlateNumber,
        'driver_phone': driverPhone,
        'driver_photo_url': driverPhotoUrl,
        'pickup_photo_url': pickupPhotoUrl,
        'dispatched_at': dispatchedAt?.toIso8601String(),
        'delivered_at': deliveredAt?.toIso8601String(),
      };

  factory Order.fromJson(
    Map<String, dynamic> json,
    List<Product> catalog,
  ) {
    final rawLines = (json['lines'] as List? ?? const []);
    final lines = <CartLine>[];
    for (final raw in rawLines) {
      if (raw is! Map) continue;
      final productId = raw['product_id'] as String?;
      Product? product;
      for (final candidate in catalog) {
        if (candidate.id == productId) {
          product = candidate;
          break;
        }
      }
      // Order snapshots take priority over today's catalog prices and photos.
      final current = product;
      product = Product(
        id: productId ?? 'unknown',
        name: raw['product_name'] as String? ??
            raw['name'] as String? ??
            current?.name ??
            'منتج',
        subtitle: '',
        price: (raw['price'] as num?)?.toDouble() ?? current?.price ?? 0,
        // The shelf price at the moment of the order, so the invoice can show
        // what the discount took off. Absent on older orders and on lines
        // that had no discount.
        oldPrice: (raw['list_price'] as num?)?.toDouble(),
        unit: raw['unit'] as String? ?? current?.unit ?? '',
        categoryId: current?.categoryId ?? '',
        emoji: raw['emoji'] as String? ?? current?.emoji ?? '',
        tint: current?.tint ?? kBlue,
        barcode: raw['barcode'] as String? ?? current?.barcode ?? '',
        imageUrl: (raw['image_url'] as String?)?.isNotEmpty == true
            ? raw['image_url'] as String
            : current?.imageUrl ?? '',
        vatPercent: (raw['vat_percent'] as num?)?.toDouble() ??
            current?.vatPercent ??
            0,
        vatIncluded:
            raw['vat_included'] as bool? ?? current?.vatIncluded ?? true,
      );
      lines.add(
        CartLine(
          product: product,
          quantity: (raw['quantity'] as num?)?.toDouble() ?? 1,
          requestedQuantity: (raw['requested_quantity'] as num?)?.toDouble(),
          actualQuantity: (raw['actual_quantity'] as num?)?.toDouble(),
          lineId: raw['id']?.toString() ?? '',
          lineStatus: raw['status'] as String? ?? 'ok',
          substituteName: raw['substitute_name'] as String? ?? '',
          substituteImageUrl: raw['substitute_image_url'] as String? ?? '',
          substitutePrice: (raw['substitute_price'] as num?)?.toDouble(),
          substituteOfferedAt:
              DateTime.tryParse(raw['substitute_offered_at']?.toString() ?? ''),
          substituteOptions: [
            for (final option
                in (raw['substitute_options'] as List? ?? const []))
              if (option is Map)
                SubstituteOption.fromJson(Map<String, dynamic>.from(option)),
          ],
        ),
      );
    }
    return Order(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      lines: lines,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      vatAmount: (json['vat_amount'] as num?)?.toDouble() ?? 0,
      vatAdded: (json['vat_added'] as num?)?.toDouble() ?? 0,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      paymentMethod: PaymentMethod.values.firstWhere(
        (m) => m.name == json['payment_method'],
        orElse: () => PaymentMethod.cash,
      ),
      paymentState: PaymentState.values.firstWhere(
        (s) => s.name == json['payment_state'],
        orElse: () => PaymentState.none,
      ),
      status: OrderStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => OrderStatus.awaitingMerchant,
      ),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      scheduledFor:
          DateTime.tryParse(json['scheduled_for'] as String? ?? ''),
      tipEgp: (json['tip_egp'] as num?)?.toDouble() ?? 0,
      paymentFeeEgp: (json['payment_fee_egp'] as num?)?.toDouble() ?? 0,
      address: Address.fromJson(
        // An order written by an older build (or by hand) can carry the
        // address as plain text. Reading it as a map threw and took the whole
        // merchant order list down with it, so anything that is not a map is
        // kept as the address line instead.
        _addressMap(json['address']),
      ),
      zoneName: json['zone'] as String? ?? '',
      etaMinutes: (json['eta_minutes'] as num?)?.toInt() ?? 25,
      paymentReference: json['payment_reference'] as String?,
      isTestPayment: json['is_test_payment'] as bool? ?? false,
      needsReview: json['needs_review'] as bool? ?? false,
      reviewReason: json['review_reason'] as String? ?? '',
      refundedAmount: (json['refunded_amount'] as num?)?.toDouble() ?? 0,
      shiftId: '${json['shift_id'] ?? ''}'.trim(),
      confirmedBy: '${json['confirmed_by'] ?? ''}'.trim(),
      confirmedByName: '${json['confirmed_by_name'] ?? ''}'.trim(),
      fawryCode: json['fawry_code'] as String?,
      promoCode: json['promo_code'] as String?,
      note: json['note'] as String? ?? '',
      merchantConfirmed: json['merchant_confirmed'] as bool? ?? false,
      capturedAt: DateTime.tryParse(json['captured_at'] as String? ?? ''),
      paymentPageUrl: json['payment_page_url'] as String?,
      driverName: _cleanDriverName(json['driver_name']),
      driverVehicleType: json['driver_vehicle_type']?.toString() ?? '',
      driverVehicleModel: json['driver_vehicle_model']?.toString() ?? '',
      driverPlateNumber: json['driver_plate_number']?.toString() ?? '',
      driverPhone: json['driver_phone'] as String? ?? '',
      driverPhotoUrl: json['driver_photo_url'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      customerPhone: json['customer_phone'] as String? ?? '',
      pickupPhotoUrl: json['pickup_photo_url'] as String? ?? '',
      dispatchedAt: json['dispatched_at'] != null
          ? DateTime.tryParse(json['dispatched_at'].toString())
          : null,
      deliveredAt: json['delivered_at'] != null
          ? DateTime.tryParse(json['delivered_at'].toString())
          : null,
    );
  }
}

// ─────────────────────────────  Notifications  ─────────────────────────────

enum NotificationKind { order, offer, account, zone, payment, substitution }

extension NotificationKindX on NotificationKind {
  IconData get icon => switch (this) {
        NotificationKind.order => Icons.receipt_long_rounded,
        NotificationKind.offer => Icons.local_offer_rounded,
        NotificationKind.account => Icons.person_rounded,
        NotificationKind.zone => Icons.location_on_rounded,
        NotificationKind.payment => Icons.credit_card_rounded,
        NotificationKind.substitution => Icons.swap_horiz_rounded,
      };

  Color get color => switch (this) {
        NotificationKind.order => kBlue,
        NotificationKind.offer => kAmber,
        NotificationKind.account => kViolet,
        NotificationKind.zone => kMint,
        NotificationKind.payment => kSky,
        NotificationKind.substitution => kAmber,
      };
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.read = false,
    this.kind = NotificationKind.order,
    this.orderId,
    this.destinationKind,
    this.destinationId,
    this.linkUrl,
    this.pointsAwarded,
    this.pointsTotal,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;
  final NotificationKind kind;
  final String? orderId;

  /// Where tapping it lands, when the shop picked somewhere. Null on an order
  /// notification, which opens its order.
  final String? destinationKind;
  final String? destinationId;
  final String? linkUrl;

  /// How many points the shop just gave, and the balance the customer has
  /// now. Both null on every notification that is not a counter award.
  final int? pointsAwarded;
  final int? pointsTotal;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        title: title,
        body: body,
        createdAt: createdAt,
        read: read ?? this.read,
        kind: kind,
        orderId: orderId,
        destinationKind: destinationKind,
        destinationId: destinationId,
        linkUrl: linkUrl,
        pointsAwarded: pointsAwarded,
        pointsTotal: pointsTotal,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'created_at': createdAt.toIso8601String(),
        'read': read,
        'kind': kind.name,
        'order_id': orderId,
        if (destinationKind != null) 'destination_kind': destinationKind,
        if (destinationId != null) 'destination_id': destinationId,
        if (linkUrl != null) 'link_url': linkUrl,
        if (pointsAwarded != null) 'points_awarded': pointsAwarded,
        if (pointsTotal != null) 'points_total': pointsTotal,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
            DateTime.now(),
        read: json['read'] as bool? ?? false,
        kind: NotificationKind.values.firstWhere(
          (k) => k.name == json['kind'],
          orElse: () => NotificationKind.order,
        ),
        orderId: json['order_id'] as String?,
        destinationKind: json['destination_kind'] as String?,
        destinationId: json['destination_id'] as String?,
        linkUrl: json['link_url'] as String?,
        pointsAwarded: (json['points_awarded'] as num?)?.toInt(),
        pointsTotal: (json['points_total'] as num?)?.toInt(),
      );
}

// ─────────────────────────────  Profile  ─────────────────────────────

class UserProfile {
  UserProfile({
    required this.name,
    required this.phone,
    this.zoneId,
    this.zoneName,
    this.points = 0,
    this.walletBalance = 0,
    DateTime? joinedAt,
    this.pinHash,
    this.biometricsEnabled = true,
    this.whatsappVerified = false,
    this.photoBase64,
    this.avatarUrl,
    this.avatarId = 1,
  }) : joinedAt = joinedAt ?? DateTime.now();

  final String name;
  final String phone;
  final String? zoneId;
  final String? zoneName;
  final int points;

  /// Osman wallet balance in pounds. Written only by the wallet function on
  /// the server, never by the app.
  final double walletBalance;
  final DateTime joinedAt;
  final String? pinHash;
  final bool biometricsEnabled;
  final bool whatsappVerified;

  /// The customer's own profile picture, as a path to a file this app saved
  /// on the device. Empty means no picture yet, and the initials stand in.
  final String? photoBase64;

  /// The same picture on the account itself, so it comes back after a
  /// reinstall or on another phone. The local bytes above win while they are
  /// there, because they work with no network.
  final String? avatarUrl;

  /// Which of the six ready pictures is the customer's, 1 to 6. Default 1, so
  /// an account made before the pictures existed still has one.
  final int avatarId;

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? 'صديقنا' : parts.first;
  }

  UserProfile copyWith({
    String? name,
    String? phone,
    String? zoneId,
    String? zoneName,
    int? points,
    double? walletBalance,
    String? pinHash,
    bool? biometricsEnabled,
    bool? whatsappVerified,
    String? photoBase64,
    String? avatarUrl,
    int? avatarId,
  }) =>
      UserProfile(
        name: name ?? this.name,
        phone: phone ?? this.phone,
        zoneId: zoneId ?? this.zoneId,
        zoneName: zoneName ?? this.zoneName,
        points: points ?? this.points,
        walletBalance: walletBalance ?? this.walletBalance,
        joinedAt: joinedAt,
        pinHash: pinHash ?? this.pinHash,
        biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
        whatsappVerified: whatsappVerified ?? this.whatsappVerified,
        photoBase64: photoBase64 ?? this.photoBase64,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        avatarId: avatarId ?? this.avatarId,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'zone_id': zoneId,
        'zone_name': zoneName,
        'points': points,
        'wallet_balance_egp': walletBalance,
        'joined_at': joinedAt.toIso8601String(),
        'pin_hash': pinHash,
        'biometrics_enabled': biometricsEnabled,
        'whatsapp_verified': whatsappVerified,
        'photo_base64': photoBase64,
        'avatar_url': avatarUrl,
        'avatar_id': avatarId,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String? ?? 'عثمان',
        phone: json['phone'] as String? ?? '',
        zoneId: json['zone_id'] as String?,
        zoneName: json['zone_name'] as String?,
        points: (json['points'] as num?)?.toInt() ?? 0,
        joinedAt: DateTime.tryParse(json['joined_at'] as String? ?? ''),
        pinHash: json['pin_hash'] as String?,
        biometricsEnabled: json['biometrics_enabled'] as bool? ?? true,
        whatsappVerified: json['whatsapp_verified'] as bool? ?? false,
        photoBase64: json['photo_base64'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        avatarId: ((json['avatar_id'] as num?)?.toInt() ?? 1).clamp(1, 6),
      );
}

/// Drops the placeholder names a server or a fallback can hand us, so no screen
/// can print «unknown» as if it were the captain.
String _cleanDriverName(Object? raw) {
  final text = (raw ?? '').toString().trim();
  if (text.isEmpty) return '';
  final lower = text.toLowerCase();
  const placeholders = {
    'unknown',
    'null',
    'undefined',
    'n/a',
    '-',
    'غير معروف'
  };
  if (placeholders.contains(lower)) return '';
  final words = lower.split(RegExp(r'\s+'));
  if (words.length > 1 && words.toSet().length == 1) return '';
  return text;
}


/// The address of an order as a map, whatever shape the row holds it in.
Map<String, dynamic> _addressMap(Object? raw) {
  if (raw is Map) return Map<String, dynamic>.from(raw);
  if (raw is String && raw.trim().isNotEmpty) {
    return <String, dynamic>{'details': raw.trim()};
  }
  return <String, dynamic>{};
}
