import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config.dart';
import 'secure_session_storage.dart';
import 'storage_service.dart';

/// Owns the single Supabase client and every server call.
///
/// If `--dart-define` keys are missing the whole app falls back to the local
/// demo repository, so nothing throws while the backend is still being built.
class SupabaseService {
  SupabaseService._();

  static final SupabaseService instance = SupabaseService._();

  bool _ready = false;

  /// Human-readable detail of the most recent failed server call. Cleared on
  /// the next successful call. Surfaced in the UI instead of failing silently.
  String? lastError;

  /// Count of failed server calls. Lets a caller tell "no rows" apart
  /// from "no answer" without waiting forever for one.
  int failures = 0;

  Future<void> init({bool customerAuth = false}) async {
    if (!AppConfig.hasSupabase || _ready) return;
    try {
      if (customerAuth) {
        SecureSessionStorage.instance.allowPersistence =
            StorageService.readFlag('customer.remember', fallback: true);
        // Do not silently import old plaintext tokens into the new auth flow.
        final host = Uri.parse(AppConfig.supabaseUrl).host.split('.').first;
        await StorageService.remove('sb-$host-auth-token');
      }
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabaseAnonKey,
        debug: false,
        authOptions: FlutterAuthClientOptions(
          localStorage: customerAuth ? SecureSessionStorage.instance : null,
        ),
      );
      _ready = true;
    } catch (error, stack) {
      debugPrint('Supabase init skipped: $error');
      if (kDebugMode) debugPrint('$stack');
      _ready = false;
    }
  }

  bool get isReady => _ready;

  SupabaseClient? get client => _ready ? Supabase.instance.client : null;

  String? get userId => client?.auth.currentUser?.id;

  bool get hasSession => client?.auth.currentSession != null;

  /// Calls an Edge Function and returns its JSON object.
  /// Like [invoke] but keeps the JSON body of non-2xx replies (for example a lockout message).
  Future<Map<String, dynamic>?> invokeKeepingErrors(
    String functionName,
    Map<String, dynamic> body,
  ) async {
    final supabase = client;
    if (supabase == null) return null;
    try {
      final response = await supabase.functions
          .invoke(functionName.replaceAll('/', '-'), body: body)
          .timeout(const Duration(seconds: 20));
      final data = response.data;
      return data is Map ? Map<String, dynamic>.from(data) : null;
    } on FunctionException catch (error) {
      final details = error.details;
      return details is Map ? Map<String, dynamic>.from(details) : null;
    } catch (error) {
      lastError = 'Edge function "$functionName" failed';
      return null;
    }
  }

  Future<Map<String, dynamic>?> invoke(
    String functionName,
    Map<String, dynamic> body,
  ) async {
    final supabase = client;
    if (supabase == null) return null;
    try {
      final response = await supabase.functions
          .invoke(functionName.replaceAll('/', '-'), body: body)
          .timeout(const Duration(seconds: 20));
      final data = response.data;
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
      return null;
    } catch (error) {
      lastError = 'Edge function "$functionName" failed: $error';
      debugPrint(lastError);
      return null;
    }
  }

  Future<bool> insert(String table, Map<String, dynamic> values) async {
    final supabase = client;
    if (supabase == null) return false;
    try {
      await supabase.from(table).insert(values);
      return true;
    } catch (error) {
      lastError = 'Insert into $table failed: $error';
      debugPrint(lastError);
      return false;
    }
  }

  Future<bool> upsert(
    String table,
    Map<String, dynamic> values, {
    String onConflict = 'id',
  }) async {
    final supabase = client;
    if (supabase == null) return false;
    try {
      await supabase.from(table).upsert(values, onConflict: onConflict);
      return true;
    } catch (error) {
      lastError = 'Upsert into $table failed: $error';
      debugPrint(lastError);
      return false;
    }
  }

  /// PATCH a row. Used where an upsert would be wrong: an upsert always
  /// forms a full INSERT tuple, so a partial payload trips NOT NULL columns
  /// that already have values in the existing row.
  Future<bool> update(
    String table,
    Map<String, dynamic> values, {
    required String eqColumn,
    required Object eqValue,
    int timeoutSeconds = 20,
  }) async {
    final supabase = client;
    if (supabase == null) return false;
    try {
      await supabase
          .from(table)
          .update(values)
          .eq(eqColumn, eqValue)
          .timeout(Duration(seconds: timeoutSeconds));
      return true;
    } catch (error) {
      lastError = 'Update on $table failed: $error';
      debugPrint(lastError);
      return false;
    }
  }

  Future<bool> deleteRows(
    String table, {
    required String eqColumn,
    required Object eqValue,
  }) async {
    final supabase = client;
    if (supabase == null) return false;
    try {
      await supabase.from(table).delete().eq(eqColumn, eqValue);
      return true;
    } catch (error) {
      lastError = 'Delete from $table failed: $error';
      debugPrint(lastError);
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> select(
    String table, {
    String columns = '*',
    String? eqColumn,
    Object? eqValue,
    String? notFalseColumn,
    String? orderBy,
    bool ascending = false,
    int limit = 50,
    int offset = 0,
    int timeoutSeconds = 15,
  }) async {
    final supabase = client;
    if (supabase == null) return const [];
    try {
      dynamic query = supabase.from(table).select(columns);
      if (eqColumn != null && eqValue != null) {
        query = query.eq(eqColumn, eqValue);
      }
      if (notFalseColumn != null) {
        query = query.not(notFalseColumn, 'is', false);
      }
      if (orderBy != null) {
        query = query.order(orderBy, ascending: ascending);
      }
      // A phone on a bad connection can leave a request open forever;
      // every read gives up instead of hanging the caller.
      final rows = await (offset > 0
              ? query.range(offset, offset + limit - 1)
              : query.limit(limit))
          .timeout(Duration(seconds: timeoutSeconds));
      return (rows as List)
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    } catch (error) {
      failures++;
      lastError = 'Select from $table failed: $error';
      debugPrint(lastError);
      return const [];
    }
  }

  /// Same as [select], but `null` means the request failed (timeout or
  /// error) instead of an empty table, so the catalog can tell the two apart
  /// and show a retry.
  Future<List<Map<String, dynamic>>?> selectOrNull(
    String table, {
    String columns = '*',
    String? eqColumn,
    Object? eqValue,
    String? notFalseColumn,
    String? orderBy,
    bool ascending = false,
    int limit = 50,
    int offset = 0,
    int timeoutSeconds = 15,
  }) async {
    final supabase = client;
    if (supabase == null) return null;
    try {
      dynamic query = supabase.from(table).select(columns);
      if (eqColumn != null && eqValue != null) {
        query = query.eq(eqColumn, eqValue);
      }
      if (notFalseColumn != null) {
        query = query.not(notFalseColumn, 'is', false);
      }
      if (orderBy != null) {
        query = query.order(orderBy, ascending: ascending);
      }
      final rows = await (offset > 0
              ? query.range(offset, offset + limit - 1)
              : query.limit(limit))
          .timeout(Duration(seconds: timeoutSeconds));
      return (rows as List)
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    } catch (error) {
      failures++;
      lastError = 'Select from $table failed: $error';
      debugPrint(lastError);
      return null;
    }
  }

  Future<int> count(String table,
      {String? eqColumn, Object? eqValue, int timeoutSeconds = 15}) async {
    final supabase = client;
    if (supabase == null) return 0;
    try {
      var query = supabase.from(table).select('id');
      if (eqColumn != null && eqValue != null) {
        query = query.eq(eqColumn, eqValue);
      }
      final rows =
          await query.timeout(Duration(seconds: timeoutSeconds));
      return (rows as List).length;
    } catch (error) {
      failures++;
      lastError = 'Count on $table failed: $error';
      debugPrint(lastError);
      return 0;
    }
  }

  /// Realtime push: the app listens to its own notification rows. In
  /// production the same rows are also sent through FCM by a database trigger.
  RealtimeChannel? listenToNotifications(
    void Function(Map<String, dynamic> row) onRow,
  ) {
    final supabase = client;
    final id = userId;
    if (supabase == null || id == null) return null;
    try {
      return supabase
          .channel('notifications:$id')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'notifications',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'user_id',
              value: id,
            ),
            callback: (payload) => onRow(payload.newRecord),
          )
          .subscribe();
    } catch (error) {
      debugPrint('Realtime subscribe failed: $error');
      return null;
    }
  }

  /// Realtime push for one order's chat messages.
  RealtimeChannel? listenToOrderMessages(
    String orderId,
    void Function(Map<String, dynamic> row) onRow,
  ) {
    final supabase = client;
    if (supabase == null) return null;
    try {
      return supabase
          .channel('order_messages:$orderId')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'order_messages',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'order_id',
              value: orderId,
            ),
            callback: (payload) => onRow(payload.newRecord),
          )
          .subscribe();
    } catch (error) {
      debugPrint('Order chat subscribe failed: $error');
      return null;
    }
  }
}
