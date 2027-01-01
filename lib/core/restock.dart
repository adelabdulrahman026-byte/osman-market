/// What this customer is about to run out of.
///
/// Worked out from his own orders on the server, never from a list in the app:
/// a product he has bought in more than one order, the usual gap between those
/// purchases, and how long it has been since the last one. An account with no
/// repeat purchase gets nothing back, and the home then hides the section
/// instead of showing an empty box.
library;

import '../models.dart';

class RestockItem {
  const RestockItem({
    required this.product,
    required this.purchases,
    required this.last,
    required this.gapDays,
    required this.daysSince,
  });

  /// The live catalogue product, so the row shows today's price, photo and
  /// stock rather than the snapshot the old order carries.
  final Product product;

  /// How many orders had this product in them.
  final int purchases;

  /// When it was last bought.
  final DateTime last;

  /// The usual number of days between two purchases, at least one.
  final double gapDays;

  /// Days since the last purchase.
  final double daysSince;

  /// How far through his own rhythm he is: 1.0 means it is due today.
  double get ratio => gapDays <= 0 ? 0 : daysSince / gapDays;

  /// Whole days since the last purchase, for the line under the name.
  int get daysAgo => daysSince.floor();
}

/// One day is one rhythm: two orders on the same day mean a daily item, not a
/// zero-length gap that would divide by zero.
const double kRestockMinGapDays = 1;

/// The most rows the section shows. A long list stops being a shortcut and
/// becomes another shelf to read.
const int kRestockMax = 4;

/// Products this customer rebuys, the one furthest into his own rhythm first,
/// so whatever is due or nearly due leads the list. Cancelled orders never
/// count: nothing arrived, so nothing ran out.
List<RestockItem> restockCandidates({
  required List<Order> orders,
  required List<Product> catalog,
  required DateTime now,
  int max = kRestockMax,
  double dueRatio = 0,
}) {
  final bought = <String, List<DateTime>>{};
  for (final order in orders) {
    if (order.status == OrderStatus.cancelled) continue;
    for (final line in order.lines) {
      final id = line.product.id;
      if (id.isEmpty || id == 'unknown') continue;
      bought.putIfAbsent(id, () => []).add(order.createdAt);
    }
  }
  if (bought.isEmpty) return const [];

  final live = <String, Product>{for (final product in catalog) product.id: product};
  final items = <RestockItem>[];
  bought.forEach((id, dates) {
    if (dates.length < 2) return; // bought once: not a habit yet
    final product = live[id];
    // Gone from the catalogue, out of stock, or priceless: a plus button on it
    // would be a button that cannot work.
    if (product == null || !product.inStock || product.price <= 0) return;
    dates.sort();
    final first = dates.first;
    final last = dates.last;
    final span = last.difference(first).inMinutes / (60 * 24);
    final gap = dates.length > 1 ? span / (dates.length - 1) : 0.0;
    final gapDays = gap < kRestockMinGapDays ? kRestockMinGapDays : gap;
    final since = now.difference(last).inMinutes / (60 * 24);
    final item = RestockItem(
      product: product,
      purchases: dates.length,
      last: last,
      gapDays: gapDays,
      daysSince: since < 0 ? 0 : since,
    );
    if (item.ratio >= dueRatio) items.add(item);
  });

  items.sort((a, b) {
    final byRatio = b.ratio.compareTo(a.ratio);
    if (byRatio != 0) return byRatio;
    return a.last.compareTo(b.last);
  });
  return items.length > max ? items.sublist(0, max) : items;
}

/// The gap in words, for the line under the name: «كل ٣ أيام» or, when the two
/// purchases landed on one day, «كل يوم».
int restockGapDays(RestockItem item) => item.gapDays.round().clamp(1, 999);

/// What one of each row costs, which is what «ضيف كل اللي ناقص» puts in the
/// cart and what the button says.
double restockTotal(List<RestockItem> items) =>
    items.fold(0.0, (sum, item) => sum + item.product.price);
