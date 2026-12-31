import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/config.dart';
import 'supabase_service.dart';

/// Where «حدّث دلوقتي» goes when the server row names no link yet: the release
/// page, which always carries the newest APKs.
const String kFallbackApkUrl =
    'https://github.com/adelabdulrahman026-byte/osman-market/releases/latest';

/// The oldest version a given app may run, as the server states it.
///
/// One row per app in `app_release_policy`, so the customer, the merchant and
/// the captain are switched over one at a time. A missing table, a missing row
/// or a dead network answers null, and null never blocks the app: an app that
/// cannot reach the server must still open.
@immutable
class ReleasePolicy {
  const ReleasePolicy({
    required this.app,
    required this.minVersion,
    this.storeUrl,
    this.apkUrl,
  });

  final String app;
  final String minVersion;
  final String? storeUrl;
  final String? apkUrl;

  /// The link the update button opens: the store listing when the app is
  /// published, then the APK link from the row, then the release page.
  String get updateUrl {
    for (final url in [storeUrl, apkUrl, kFallbackApkUrl]) {
      final value = (url ?? '').trim();
      if (value.isNotEmpty) return value;
    }
    return kFallbackApkUrl;
  }

  /// True when [current] is older than the oldest version allowed.
  ///
  /// Compared piece by piece as numbers, so 1.5.9 is older than 1.5.10 (a
  /// plain string comparison says the opposite) and a build suffix such as
  /// `1.5.201+215` or `1.5.201 (215)` is ignored.
  bool blocks(String current) {
    final now = _parts(current);
    final floor = _parts(minVersion);
    if (floor.isEmpty) return false;
    for (var i = 0; i < floor.length; i++) {
      final mine = i < now.length ? now[i] : 0;
      if (mine < floor[i]) return true;
      if (mine > floor[i]) return false;
    }
    return false;
  }

  static List<int> _parts(String raw) {
    final cleaned = raw.trim().split(RegExp(r'[+\s(]')).first;
    return cleaned
        .split('.')
        .map((piece) => int.tryParse(piece.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
  }

  static ReleasePolicy? fromRow(Map<String, dynamic> row) {
    final min = (row['min_version'] ?? '').toString().trim();
    if (min.isEmpty) return null;
    return ReleasePolicy(
      app: (row['app'] ?? '').toString(),
      minVersion: min,
      storeUrl: (row['store_url'] ?? '').toString().trim().isEmpty
          ? null
          : row['store_url'].toString().trim(),
      apkUrl: (row['apk_url'] ?? '').toString().trim().isEmpty
          ? null
          : row['apk_url'].toString().trim(),
    );
  }

  /// Reads this app's row. Never throws: any failure is a null policy.
  static Future<ReleasePolicy?> load(String app) async {
    final supabase = SupabaseService.instance;
    if (AppConfig.isDemo || !supabase.isReady) return null;
    try {
      final row = await supabase.client!
          .from('app_release_policy')
          .select('app,min_version,store_url,apk_url')
          .eq('app', app)
          .maybeSingle()
          .timeout(const Duration(seconds: 6));
      if (row == null) return null;
      return ReleasePolicy.fromRow(Map<String, dynamic>.from(row as Map));
    } catch (error) {
      debugPrint('Release policy unavailable: $error');
      return null;
    }
  }
}
