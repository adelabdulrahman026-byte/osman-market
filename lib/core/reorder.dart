/// Arranging a list by hand.
library;

/// Moves the item at [from] (0-based) to [place] (1-based) and slides the rest
/// along, so 1..n stay 1..n with no gaps and no repeats. A place outside the
/// list lands on the nearest end.
List<T> moveToPlace<T>(List<T> items, int from, int place) {
  if (items.isEmpty) return items;
  if (from < 0 || from >= items.length) return items;
  final target = place.clamp(1, items.length) - 1;
  if (target == from) return items;
  final next = [...items];
  final item = next.removeAt(from);
  next.insert(target, item);
  return next;
}
