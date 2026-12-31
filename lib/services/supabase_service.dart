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

  /// The server's own message from the most recent failed call, when it sent
  /// one. A database trigger that refuses a row (a bad promo code, for one)
  /// raises its Arabic sentence, and PostgREST hands it over as `message`;
  /// that sentence is what the customer should read, not our wrapper text.
  String? lastServerMessage;

  /// The Postgres error code of the most recent failed call, when the server
  /// gave one. 23505 is a duplicate key: the row exists, even if this account
  /// cannot read it.
  String? lastServerCode;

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
    Map<String, dynamic> body, {
    int timeoutSeconds = 45,
  }) async {
    final supabase = client;
    if (supabase == null) return null;
    try {
      final response = await supabase.functions
          .invoke(functionName.replaceAll('/', '-'), body: body)
          .timeout(Duration(seconds: timeoutSeconds));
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

  /// Call a Postgres function through PostgREST. A function that returns a
  /// table answers with a list, so the first row is unwrapped here: callers get
  /// one map or null, and [lastServerMessage] carries the sentence the database
  /// wrote when it refused.
  Future<Map<String, dynamic>?> rpc(
    String function, [
    Map<String, dynamic> params = const {},
  ]) async {
    final supabase = client;
    if (supabase == null) return null;
    try {
      final result = await supabase.rpc(function, params: params);
      lastServerMessage = null;
      lastServerCode = null;
      if (result is List) {
        if (result.isEmpty) return null;
        final first = result.first;
        return first is Map ? Map<String, dynamic>.from(first) : null;
      }
      if (result is Map) return Map<String, dynamic>.from(result);
      return null;
    } catch (error) {
      failures++;
      lastServerMessage = _serverMessage(error);
      lastServerCode = _serverCode(error);
      lastError = 'RPC $function failed: $error';
      debugPrint(lastError);
      return null;
    }
  }

  /// An RPC that answers with a table: every row, in the order the function
  /// gave them. [rpc] unwraps to the first row, which is wrong for a list.
  Future<List<Map<String, dynamic>>?> rpcRows(
    String function,
    Map<String, dynamic> params, {
    int timeoutSeconds = 20,
  }) async {
    final supabase = client;
    if (supabase == null) return null;
    try {
      final result = await supabase
          .rpc(function, params: params)
          .timeout(Duration(seconds: timeoutSeconds));
      lastServerMessage = null;
      lastServerCode = null;
      if (result is! List) return const [];
      return [
        for (final row in result)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    } catch (error) {
      failures++;
      lastServerMessage = _serverMessage(error);
      lastServerCode = _serverCode(error);
      lastError = 'RPC $function failed: $error';
      debugPrint(lastError);
      return null;
    }
  }

  /// The sentence a trigger or a constraint wrote, when there is one. Our own
  /// wrapper text stays in [lastError] for the logs.
  String? _serverMessage(Object error) => serverMessageOf(error);

  /// Same rule, exposed so the wording a trigger raises can be checked without
  /// a live database.
  static String? _serverCode(Object error) =>
      error is PostgrestException ? error.code : null;

  /// A duplicate key: the row this write wanted already exists.
  bool get lastWasDuplicateKey => lastServerCode == '23505';

  @visibleForTesting
  static String? serverMessageOf(Object error) {
    if (error is PostgrestException) {
      final message = error.message.trim();
      if (message.isNotEmpty) return message;
    }
    return null;
  }

  Future<bool> insert(String table, Map<String, dynamic> values,
      {int timeoutSeconds = 20}) async {
    final supabase = client;
    if (supabase == null) return false;
    try {
      // A write on a bad connection must give up rather than hang the caller:
      // an order that never returns leaves the customer on a spinner.
      await supabase
          .from(table)
          .insert(values)
          .timeout(Duration(seconds: timeoutSeconds));
      lastServerMessage = null;
      lastServerCode = null;
      return true;
    } catch (error) {
      lastServerMessage = _serverMessage(error);
      lastServerCode = _serverCode(error);
      lastError = 'Insert into $table failed: $error';
      debugPrint(lastError);
      return false;
    }
  }

  Future<bool> upsert(
    String table,
    Map<String, dynamic> values, {
    String onConflict = 'id',
    int timeoutSeconds = 20,
  }) async {
    final supabase = client;
    if (supabase == null) return false;
    try {
      await supabase
          .from(table)
          .upsert(values, onConflict: onConflict)
          .timeout(Duration(seconds: timeoutSeconds));
      lastServerMessage = null;
      lastServerCode = null;
      return true;
    } catch (error) {
      lastServerMessage = _serverMessage(error);
      lastServerCode = _serverCode(error);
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

  /// The shared filter set every read uses. Kept in one place so a new filter
  /// cannot be added to one read and forgotten in another.
  dynamic _filtered(
    dynamic query, {
    String? eqColumn,
    Object? eqValue,
    String? notFalseColumn,
    String? notNullColumn,
    String? notEmptyColumn,
    String? inColumn,
    List<String>? inValues,
    String? ilikeColumn,
    String? ilikePattern,
    String? orFilter,
    String? orderBy,
    bool ascending = false,
  }) {
    if (eqColumn != null && eqValue != null) {
      query = query.eq(eqColumn, eqValue);
    }
    if (inColumn != null && inValues != null && inValues.isNotEmpty) {
      query = query.inFilter(inColumn, inValues);
    }
    if (notFalseColumn != null) {
      query = query.not(notFalseColumn, 'is', false);
    }
    if (notNullColumn != null) {
      query = query.not(notNullColumn, 'is', null);
    }
    if (notEmptyColumn != null) {
      query = query.neq(notEmptyColumn, '');
    }
    if (ilikeColumn != null && ilikePattern != null) {
      query = query.ilike(ilikeColumn, ilikePattern);
    }
    if (orFilter != null && orFilter.isNotEmpty) {
      query = query.or(orFilter);
    }
    if (orderBy != null) {
      query = query.order(orderBy, ascending: ascending);
    }
    return query;
  }

  /// The exact number of rows behind a filtered read, taken from the server's
  /// own count instead of downloading rows to count them. Null when the read
  /// failed, so a caller can tell "no rows" from "no answer".
  Future<int?> countExact(
    String table, {
    String? eqColumn,
    Object? eqValue,
    String? notFalseColumn,
    String? notNullColumn,
    String? notEmptyColumn,
    String? inColumn,
    List<String>? inValues,
    String? ilikeColumn,
    String? ilikePattern,
    String? orFilter,
    int timeoutSeconds = 15,
  }) async {
    final supabase = client;
    if (supabase == null) return null;
    try {
      dynamic query = supabase.from(table).select('id');
      query = _filtered(
        query,
        eqColumn: eqColumn,
        eqValue: eqValue,
        notFalseColumn: notFalseColumn,
        notNullColumn: notNullColumn,
        notEmptyColumn: notEmptyColumn,
        inColumn: inColumn,
        inValues: inValues,
        ilikeColumn: ilikeColumn,
        ilikePattern: ilikePattern,
        orFilter: orFilter,
      );
      final response = await query
          .count(CountOption.exact)
          .timeout(Duration(seconds: timeoutSeconds));
      return (response.count as num?)?.toInt();
    } catch (error) {
      failures++;
      lastError = 'Count on $table failed: $error';
      debugPrint(lastError);
      return null;
    }
  }

  /// Same as [select] but keeps only rows whose [column] is one of [values].
  /// The split screen needs the weights of exactly the products in an order,
  /// not the whole catalog.
  Future<List<Map<String, dynamic>>> selectIn(
    String table, {
    String columns = '*',
    required String column,
    required List<Object> values,
    int limit = 200,
    int timeoutSeconds = 15,
  }) async {
    final supabase = client;
    if (supabase == null) return const [];
    if (values.isEmpty) return const [];
    try {
      final rows = await supabase
          .from(table)
          .select(columns)
          .inFilter(column, values)
          .limit(limit)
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

  Future<List<Map<String, dynamic>>> select(
    String table, {
    String columns = '*',
    String? eqColumn,
    Object? eqValue,
    String? notFalseColumn,
    String? notNullColumn,
    String? notEmptyColumn,
    String? inColumn,
    List<String>? inValues,
    String? ilikeColumn,
    String? ilikePattern,
    String? orFilter,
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
      query = _filtered(
        query,
        eqColumn: eqColumn,
        eqValue: eqValue,
        notFalseColumn: notFalseColumn,
        notNullColumn: notNullColumn,
        notEmptyColumn: notEmptyColumn,
        inColumn: inColumn,
        inValues: inValues,
        ilikeColumn: ilikeColumn,
        ilikePattern: ilikePattern,
        orFilter: orFilter,
        orderBy: orderBy,
        ascending: ascending,
      );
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
    String? notNullColumn,
    String? notEmptyColumn,
    String? inColumn,
    List<String>? inValues,
    String? ilikeColumn,
    String? ilikePattern,
    String? orFilter,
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
      query = _filtered(
        query,
        eqColumn: eqColumn,
        eqValue: eqValue,
        notFalseColumn: notFalseColumn,
        notNullColumn: notNullColumn,
        notEmptyColumn: notEmptyColumn,
        inColumn: inColumn,
        inValues: inValues,
        ilikeColumn: ilikeColumn,
        ilikePattern: ilikePattern,
        orFilter: orFilter,
        orderBy: orderBy,
        ascending: ascending,
      );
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

  /// Active product count per category, in one request. The home row may only
  /// show categories that actually hold something, and the count also decides
  /// which of two categories with the same sort value comes first.
  /// Active products per department, counted on the department the app shows.
  ///
  /// The RPC counts coalesce(category_override, category_id), so a product the
  /// office moved counts in its new department. If the function is not on the
  /// server yet, the old join answers instead and the row still paints.
  Future<Map<String, int>?> categoryActiveCounts() async {
    final supabase = client;
    if (supabase == null) return null;
    try {
      final rows = await supabase
          .rpc('category_active_counts')
          .timeout(const Duration(seconds: 20));
      final out = <String, int>{};
      for (final row in (rows as List).whereType<Map>()) {
        final id = row['category_id']?.toString() ?? '';
        final total = (row['total'] as num?)?.toInt() ?? 0;
        if (id.isNotEmpty && total > 0) out[id] = total;
      }
      if (out.isNotEmpty) return out;
    } catch (_) {
      // Not there yet: fall through to the join below.
    }
    try {
      final rows = await supabase
          .from('categories')
          // The relationship has to be named: products carries two foreign keys
          // into categories, category_id and category_override, so a bare
          // products!inner is ambiguous and the server rejects the whole read
          // (PGRST201). Naming category_id keeps this counting the department a
          // product sits in at the till, which is what the join always did.
          .select('id, products!products_category_id_fkey!inner(count)')
          .not('products.is_active', 'is', false)
          .limit(1000)
          .timeout(const Duration(seconds: 20));
      final out = <String, int>{};
      for (final row in (rows as List).whereType<Map>()) {
        final id = row['id']?.toString() ?? '';
        final list = row['products'];
        if (id.isEmpty || list is! List || list.isEmpty) continue;
        final first = list.first;
        if (first is! Map) continue;
        out[id] = (first['count'] as num?)?.toInt() ?? 0;
      }
      return out;
    } catch (error) {
      failures++;
      lastError = 'Category counts failed: $error';
      debugPrint(lastError);
      return null;
    }
  }

  /// Active product count per brand, in one request. A brand with nothing
  /// behind it has no place on a shelf, and the count decides who leads.
  Future<Map<String, int>?> brandActiveCounts() async {
    final supabase = client;
    if (supabase == null) return null;
    try {
      final rows = await supabase
          .from('brands')
          .select('id, products!inner(count)')
          .not('products.is_active', 'is', false)
          .limit(1000)
          .timeout(const Duration(seconds: 20));
      final out = <String, int>{};
      for (final row in (rows as List).whereType<Map>()) {
        final id = row['id']?.toString() ?? '';
        final list = row['products'];
        if (id.isEmpty || list is! List || list.isEmpty) continue;
        final first = list.first;
        if (first is! Map) continue;
        out[id] = (first['count'] as num?)?.toInt() ?? 0;
      }
      return out;
    } catch (error) {
      failures++;
      lastError = 'Brand counts failed: $error';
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
      final rows = await query.timeout(Duration(seconds: timeoutSeconds));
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

  /// Realtime push for every chat message the signed-in account is allowed to
  /// see. Used by the customer app to light up the right order without opening
  /// one channel per order.
  RealtimeChannel? listenToAllOrderMessages(
    void Function(Map<String, dynamic> row) onRow,
  ) {
    final supabase = client;
    if (supabase == null) return null;
    try {
      return supabase
          .channel('order_messages:all')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'order_messages',
            callback: (payload) => onRow(payload.newRecord),
          )
          .subscribe();
    } catch (error) {
      debugPrint('Order chat watch failed: $error');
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
