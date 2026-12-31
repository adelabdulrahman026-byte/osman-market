import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import 'storage_service.dart';
import 'supabase_service.dart';

/// One customer review of a product.
class ProductReview {
  ProductReview({
    required this.productId,
    required this.name,
    required this.stars,
    required this.text,
    required this.at,
    this.mine = false,
    this.avatarId = 1,
  });

  final String productId;
  final String name;
  final int stars;
  final String text;
  final DateTime at;
  final bool mine;

  /// Which of the six ready avatars the author picked, 1 to 6. A review from
  /// before the column existed has none, and the first picture stands in.
  final int avatarId;

  Map<String, dynamic> toJson() => {
        'product': productId,
        'name': name,
        'stars': stars,
        'text': text,
        'at': at.toIso8601String(),
        'avatar': avatarId,
      };

  factory ProductReview.fromJson(Map<String, dynamic> json) => ProductReview(
        productId: json['product']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        stars: (json['stars'] as num?)?.toInt() ?? 5,
        text: json['text']?.toString() ?? '',
        at: DateTime.tryParse(json['at']?.toString() ?? '') ?? DateTime.now(),
        avatarId: ((json['avatar'] as num?)?.toInt() ?? 1).clamp(1, 6),
      );
}

/// Product reviews written inside the app.
///
/// Reviews written on this phone are kept locally so they show immediately, and
/// are pushed to the `product_reviews` table when the backend has it. Until the
/// store has real reviews, each product shows a few seeded examples so the
/// section is never an empty box.
class ReviewService {
  ReviewService._();

  static final ReviewService instance = ReviewService._();

  static const _kKey = 'osman.reviews';
  static const _salt =
      String.fromEnvironment('REVIEW_SALT', defaultValue: 'osman-reviews-v1');

  /// Salted one-way hash used to recognise a customer's own review. The phone
  /// number itself is never sent to the reviews table.
  static String authorHash(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final tail =
        digits.length > 10 ? digits.substring(digits.length - 10) : digits;
    return sha256.convert(utf8.encode('$_salt:$tail')).toString();
  }

  final List<ProductReview> _mine = [];
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    final raw = StorageService.read(_kKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final data = jsonDecode(raw);
      if (data is List) {
        _mine.addAll(data
            .whereType<Map>()
            .map((e) => ProductReview.fromJson(e.cast<String, dynamic>())));
      }
    } catch (error) {
      debugPrint('reviews not loaded: $error');
    }
  }

  /// Reviews shown for a product: only reviews customers really wrote.
  /// Nothing is invented to fill the section.
  List<ProductReview> reviewsFor(String productId) =>
      _mine.where((r) => r.productId == productId).toList();

  /// Every real review for one product: the ones written on this phone plus
  /// the ones the store has from other customers. Nothing invented.
  Future<List<ProductReview>> forProduct(String productId) async {
    await load();
    final all = <ProductReview>[
      ..._mine.where((r) => r.productId == productId),
    ];
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      try {
        final rows = await _rows(supabase,
            columns: 'id,product_id,name,stars,body,created_at,avatar_id',
            eqColumn: 'product_id',
            eqValue: productId,
            limit: 30);
        for (final row in rows) {
          final text = (row['body'] ?? '').toString().trim();
          if (text.isEmpty) continue;
          final review = ProductReview(
            productId: productId,
            name: (row['name'] ?? '').toString().trim().isEmpty
                ? 'عميل عثمان'
                : row['name'].toString().trim(),
            stars: ((row['stars'] as num?)?.toInt() ?? 5).clamp(1, 5),
            text: text,
            at: DateTime.tryParse(row['created_at']?.toString() ?? '') ??
                DateTime.now(),
            avatarId: ((row['avatar_id'] as num?)?.toInt() ?? 1).clamp(1, 6),
          );
          final dup = all.any((r) =>
              r.text == review.text &&
              r.name == review.name &&
              r.stars == review.stars);
          if (!dup) all.add(review);
        }
      } catch (error) {
        debugPrint('reviews for $productId not loaded: $error');
      }
    }
    all.sort((a, b) => b.at.compareTo(a.at));
    return all;
  }

  /// Latest real store reviews for the home screen: the newest reviews on the
  /// server (safe columns only, the phone is never stored) merged with the
  /// ones written on this phone. Empty when nobody has reviewed yet.
  Future<List<ProductReview>> recent({int limit = 12}) async {
    await load();
    final all = <ProductReview>[..._mine];
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      try {
        final rows = await _rows(supabase,
            columns: 'id,product_id,name,stars,body,created_at,avatar_id',
            limit: limit);
        for (final row in rows) {
          final text = (row['body'] ?? '').toString().trim();
          if (text.isEmpty) continue;
          final review = ProductReview(
            productId: row['product_id']?.toString() ?? '',
            name: (row['name'] ?? '').toString().trim().isEmpty
                ? 'عميل عثمان'
                : row['name'].toString().trim(),
            stars: ((row['stars'] as num?)?.toInt() ?? 5).clamp(1, 5),
            text: text,
            at: DateTime.tryParse(row['created_at']?.toString() ?? '') ??
                DateTime.now(),
            avatarId: ((row['avatar_id'] as num?)?.toInt() ?? 1).clamp(1, 6),
          );
          final dup = all.any((r) =>
              r.productId == review.productId &&
              r.text == review.text &&
              r.name == review.name);
          if (!dup) all.add(review);
        }
      } catch (error) {
        debugPrint('recent reviews not loaded: $error');
      }
    }
    all.sort((a, b) => b.at.compareTo(a.at));
    return all.take(limit).toList();
  }

  /// Saves a review. A review counts only when the server has it: the phone
  /// keeps nothing that the market cannot see, because the customer would
  /// otherwise be told it was published when it was not.
  Future<ReviewSave> addReview({
    String productId = '',
    required String name,
    required int stars,
    required String text,
    String phone = '',
    String? orderId,
    int avatarId = 1,
  }) async {
    await load();
    final review = ProductReview(
      productId: productId,
      name: name.trim().isEmpty ? 'عميل عثمان' : name.trim(),
      stars: stars.clamp(1, 5),
      text: text.trim(),
      at: DateTime.now(),
      mine: true,
      avatarId: avatarId.clamp(1, 6),
    );

    final supabase = SupabaseService.instance;
    if (!supabase.isReady) {
      // Demo build: there is no server to disagree with.
      await _keepLocally(review);
      return ReviewSave(review: review, saved: true);
    }

    final base = <String, dynamic>{
      'product_id': productId,
      if (phone.trim().isNotEmpty) 'author_hash': authorHash(phone),
      'name': review.name,
      'stars': review.stars,
      'body': review.text,
      'avatar_id': review.avatarId,
    };

    var ok = false;
    if (orderId != null && orderId.trim().isNotEmpty) {
      ok = await supabase.insert('product_reviews', {
        ...base,
        'order_id': orderId.trim(),
      });
      // A project that has not taken the order_id column yet must not lose the
      // review: write it without the reference and say so.
      if (!ok && _missingColumn(supabase)) {
        ok = await supabase.insert('product_reviews', base);
      }
    } else {
      ok = await supabase.insert('product_reviews', base);
    }
    // Same for the picture: a table that has not taken the avatar column yet
    // keeps the review, without the picture.
    if (!ok && _missingAvatarColumn(supabase)) {
      final without = Map<String, dynamic>.from(base)..remove('avatar_id');
      ok = await supabase.insert('product_reviews', {
        ...without,
        if (orderId != null && orderId.trim().isNotEmpty)
          'order_id': orderId.trim(),
      });
    }

    if (!ok) {
      return ReviewSave(
        review: review,
        saved: false,
        error: supabase.lastServerMessage?.trim().isNotEmpty == true
            ? supabase.lastServerMessage
            : 'التقييم ماطلعش للسيرفر. جرّب تاني.',
      );
    }
    await _keepLocally(review);
    return ReviewSave(review: review, saved: true);
  }

  /// Reads review rows with the avatar column, and without it on a table that
  /// has not taken the migration yet: a missing column must cost the picture,
  /// never the reviews.
  Future<List<Map<String, dynamic>>> _rows(
    SupabaseService supabase, {
    required String columns,
    String? eqColumn,
    Object? eqValue,
    int limit = 50,
  }) async {
    // selectOrNull, not select: select answers an empty list on a failed
    // request, so a missing avatar column would look like "no reviews" and the
    // retry below would never run.
    Future<List<Map<String, dynamic>>?> run(String cols) =>
        supabase.selectOrNull(
          'product_reviews',
          columns: cols,
          eqColumn: eqColumn,
          eqValue: eqValue,
          orderBy: 'created_at',
          limit: limit,
        );
    final first = await run(columns);
    if (first != null) return first;
    final without = columns.replaceAll(',avatar_id', '');
    if (without == columns) return const [];
    return await run(without) ?? const [];
  }

  bool _missingAvatarColumn(SupabaseService supabase) {
    final code = supabase.lastServerCode ?? '';
    final message = (supabase.lastServerMessage ?? '').toLowerCase();
    return code == 'PGRST204' || message.contains('avatar_id');
  }

  bool _missingColumn(SupabaseService supabase) {
    final code = supabase.lastServerCode ?? '';
    final message = (supabase.lastServerMessage ?? '').toLowerCase();
    return code == 'PGRST204' || message.contains('order_id');
  }

  Future<void> _keepLocally(ProductReview review) async {
    _mine.insert(0, review);
    await StorageService.write(
      _kKey,
      jsonEncode(_mine.map((r) => r.toJson()).toList()),
    );
  }
}

/// The outcome of writing a review: the review itself, and whether the market
/// actually has it.
class ReviewSave {
  const ReviewSave({required this.review, required this.saved, this.error});

  final ProductReview review;
  final bool saved;
  final String? error;
}
