import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/card_gateway.dart';

/// The shop's fee for keeping a card is charged on the card, in the same call
/// that saves it. A save that does not happen leaves no charge behind.
void main() {
  const details = CardDetails(
    number: '4242424242424242',
    holder: 'TEST HOLDER',
    month: '12',
    year: '2030',
    cvv: '123',
  );

  test('a card that was not saved charges nothing', () async {
    final result = await saveCardForLater(
      details,
      notConnectedMessage: 'not connected',
      failedMessage: 'refused',
      fee: const CardSaveFee(15),
    );
    expect(result.saved, isFalse);
    expect(result.feeCharged, 0,
        reason: 'no card, no charge — the fee rides on the same call');
  });

  test('a zero fee is no fee at all', () {
    expect(const CardSaveFee(0).applies, isFalse);
    expect(const CardSaveFee(15).applies, isTrue);
  });
}
