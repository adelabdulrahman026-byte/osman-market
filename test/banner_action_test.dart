import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/merchant/banner_action_field.dart';

/// A banner's button has to carry its own instruction, or the merchant writes
/// one that opens nothing. These cover the two halves: the row becomes a
/// banner with its action, and the picker reports the choice back.
void main() {
  test('a banner row keeps what its button does', () {
    final banner = bannerFromRow({
      'id': 'b1',
      'slot': 'top',
      'title': 'لحوم هاني',
      'subtitle': 'طازة النهاردة',
      'action': 'product',
      'action_value': 'hany-1',
    });
    expect(banner.action, 'product');
    expect(banner.actionValue, 'hany-1');

    final plain = bannerFromRow({'id': 'b2', 'title': 'عرض'});
    expect(plain.action, '');
    expect(plain.actionValue, '');
  });

  testWidgets('the picker reports the page it chose', (tester) async {
    String action = '';
    String value = '';

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BannerActionField(
          action: '',
          value: '',
          onChanged: (a, v) {
            action = a;
            value = v;
          },
        ),
      ),
    ));
    await tester.pump();

    expect(find.text('الزر بيعمل إيه؟'), findsOneWidget);

    await tester.tap(find.text('يفتح صفحة'));
    await tester.pumpAndSettle();
    expect(find.text('السلة'), findsOneWidget);

    await tester.tap(find.text('السلة').last);
    await tester.pumpAndSettle();

    expect(action, 'page');
    expect(value, 'cart');
    expect(find.textContaining('الصفحة: السلة'), findsOneWidget);
  });
}
