import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A promo code the database refuses arrives as a raised exception, and the
/// customer must read the database's own Arabic sentence, not our wrapper.
void main() {
  test('a raised trigger message is kept as the server said it', () {
    final error = PostgrestException(
      message: 'الكود منتهي ومش بيتقبل',
      code: 'P0001',
    );

    expect(SupabaseService.serverMessageOf(error), 'الكود منتهي ومش بيتقبل');
  });

  test('an empty message is not passed on as a message', () {
    expect(
      SupabaseService.serverMessageOf(
        PostgrestException(message: '   ', code: 'P0001'),
      ),
      isNull,
    );
  });

  test('a failure that is not a server answer has no message', () {
    expect(SupabaseService.serverMessageOf(Exception('socket closed')), isNull);
  });
}
