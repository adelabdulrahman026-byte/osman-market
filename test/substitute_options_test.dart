import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/models.dart';

/// The substitute list is a contract between the two apps: the merchant app
/// sends `options`, the edge function stores them on the order line as
/// `substitute_options`, and the customer app reads them back through
/// Order.fromJson into the line.
Order orderWithLine(Map<String, dynamic> line) => Order.fromJson({
      'id': 'order-1',
      'code': 'OM-1',
      'lines': [line],
      'subtotal': 5,
      'delivery_fee': 10,
      'discount': 0,
      'total': 15,
      'status': 'awaitingMerchant',
      'created_at': '2026-12-12T00:00:00Z',
    }, demoProducts);

Map<String, dynamic> baseLine() => {
      'id': 'line-1',
      'product_id': demoProducts.first.id,
      'product_name': demoProducts.first.name,
      'price': 5.0,
      'quantity': 1,
      'status': 'substitute_offered',
    };

void main() {
  test('a line reads every substitute the market offered', () {
    final order = orderWithLine({
      ...baseLine(),
      'substitute_options': [
        {'product_id': 'p1', 'name': 'اولكر البيلا', 'price': 5, 'image_url': ''},
        {'product_id': 'p2', 'name': 'العبد كوكيز', 'price': 10.5},
      ],
    });
    final line = order.lines.single;

    expect(line.lineStatus, 'substitute_offered');
    expect(line.substituteOptions.length, 2);
    expect(line.substituteOptions.first.name, 'اولكر البيلا');
    expect(line.substituteOptions[1].price, 10.5);
    expect(line.substituteOptions[1].imageUrl, '');
    expect(line.hasSubstituteChoices, isTrue);
  });

  test('a single offer is not a choice', () {
    final order = orderWithLine({
      ...baseLine(),
      'substitute_options': [
        {'product_id': 'p1', 'name': 'اولكر البيلا', 'price': 5},
      ],
    });
    final line = order.lines.single;

    expect(line.substituteOptions.length, 1);
    expect(line.hasSubstituteChoices, isFalse);
  });

  test('an offer made before the list existed still reads', () {
    final order = orderWithLine({
      ...baseLine(),
      'substitute_name': 'اولكر البيلا',
      'substitute_price': 5.0,
    });
    final line = order.lines.single;

    expect(line.substituteOptions, isEmpty);
    expect(line.hasSubstituteChoices, isFalse);
    expect(line.substituteName, 'اولكر البيلا');
    expect(line.substitutePrice, 5.0);
  });

  test('the list survives a round trip through the cart json', () {
    final line = CartLine(
      product: demoProducts.first,
      quantity: 1,
      substituteOptions: const [
        SubstituteOption(productId: 'p1', name: 'أ', price: 3),
        SubstituteOption(productId: 'p2', name: 'ب', price: 4.25, imageUrl: 'u'),
      ],
    );

    final order = orderWithLine(line.toJson());
    final back = order.lines.single;

    expect(back.substituteOptions.length, 2);
    expect(back.substituteOptions[1].name, 'ب');
    expect(back.substituteOptions[1].price, 4.25);
    expect(back.substituteOptions[1].imageUrl, 'u');
  });
}
