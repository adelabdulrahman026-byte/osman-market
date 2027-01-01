import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:osman_market/core/restock.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/models.dart';

/// «اللي ناقصك» reads the customer's own orders, so these tests pin the rules:
/// a product has to be bought more than once, cancelled orders never count, an
/// item out of stock is never offered, and an account with no habit gets an
/// empty list instead of an empty box.
Product _product(
  String id, {
  String name = 'منتج',
  double price = 20,
  double stock = 50,
}) =>
    Product(
      id: id,
      name: name,
      subtitle: '',
      price: price,
      unit: 'قطعة',
      categoryId: 'c',
      emoji: '🛒',
      tint: kBlue,
      stock: stock,
    );

Order _order({
  required String id,
  required List<Product> products,
  required DateTime at,
  OrderStatus status = OrderStatus.delivered,
}) =>
    Order(
      id: id,
      code: id,
      lines: [
        for (final product in products)
          CartLine(product: product, quantity: 1),
      ],
      subtotal: products.fold(0.0, (sum, p) => sum + p.price),
      deliveryFee: 10,
      discount: 0,
      total: products.fold(0.0, (sum, p) => sum + p.price) + 10,
      paymentMethod: PaymentMethod.cash,
      paymentState: PaymentState.none,
      status: status,
      createdAt: at,
      address: demoAddress,
      zoneName: 'سموحة',
      etaMinutes: 25,
    );

void main() {
  final milk = _product('milk', name: 'حليب', price: 52);
  final eggs = _product('eggs', name: 'بيض', price: 175);
  final bread = _product('bread', name: 'عيش', price: 30);

  test('an account with no orders gets nothing', () {
    final items = restockCandidates(
      orders: const [],
      catalog: [milk, eggs, bread],
      now: DateTime(2027, 1, 1),
    );
    expect(items, isEmpty);
  });

  test('a product bought once is not a habit yet', () {
    final items = restockCandidates(
      orders: [
        _order(id: 'o1', products: [milk], at: DateTime(2026, 12, 28)),
      ],
      catalog: [milk],
      now: DateTime(2027, 1, 1),
    );
    expect(items, isEmpty);
  });

  test('the item furthest into its own rhythm comes first', () {
    final items = restockCandidates(
      orders: [
        // Milk every 7 days, last one 8 days ago: due.
        _order(id: 'o1', products: [milk], at: DateTime(2026, 12, 10)),
        _order(id: 'o2', products: [milk], at: DateTime(2026, 12, 17)),
        _order(id: 'o3', products: [milk], at: DateTime(2026, 12, 24)),
        // Eggs every 7 days, last one 3 days ago: not due yet.
        _order(id: 'o4', products: [eggs], at: DateTime(2026, 12, 22)),
        _order(id: 'o5', products: [eggs], at: DateTime(2026, 12, 29)),
      ],
      catalog: [milk, eggs],
      now: DateTime(2027, 1, 1),
    );
    // Milk is a week past its own rhythm, eggs three days into theirs.
    expect(items.map((i) => i.product.id), ['milk', 'eggs']);
    expect(items.first.daysAgo, 8);
  });

  test('two orders on one day count as a daily item, not a divide by zero', () {
    final items = restockCandidates(
      orders: [
        _order(id: 'o1', products: [bread], at: DateTime(2026, 12, 31, 9)),
        _order(id: 'o2', products: [bread], at: DateTime(2026, 12, 31, 20)),
      ],
      catalog: [bread],
      now: DateTime(2027, 1, 1, 21),
    );
    expect(items, hasLength(1));
    expect(items.first.gapDays, 1);
    expect(items.first.ratio, greaterThan(1));
  });

  test('a cancelled order never counts, so a single real purchase is nothing',
      () {
    final items = restockCandidates(
      orders: [
        _order(id: 'o1', products: [milk], at: DateTime(2026, 12, 1)),
        _order(
          id: 'o2',
          products: [milk],
          at: DateTime(2026, 12, 20),
          status: OrderStatus.cancelled,
        ),
      ],
      catalog: [milk],
      now: DateTime(2027, 1, 1),
    );
    expect(items, isEmpty);
  });

  test('an item out of stock, or gone from the catalogue, is never offered', () {
    final items = restockCandidates(
      orders: [
        _order(id: 'o1', products: [milk, eggs], at: DateTime(2026, 12, 10)),
        _order(id: 'o2', products: [milk, eggs], at: DateTime(2026, 12, 20)),
      ],
      catalog: [
        _product('milk', name: 'حليب', stock: 0),
        // eggs is not in the catalogue at all any more
      ],
      now: DateTime(2027, 1, 1),
    );
    expect(items, isEmpty);
  });

  test('the list stops at four rows and the total is one of each', () {
    final catalog = [for (var i = 0; i < 6; i++) _product('p$i', price: 10)];
    final items = restockCandidates(
      orders: [
        _order(id: 'o1', products: catalog, at: DateTime(2026, 12, 1)),
        _order(id: 'o2', products: catalog, at: DateTime(2026, 12, 15)),
      ],
      catalog: catalog,
      now: DateTime(2027, 1, 1),
    );
    expect(items, hasLength(4));
    expect(restockTotal(items), 40);
  });
}
