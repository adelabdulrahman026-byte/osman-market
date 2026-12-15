/// Arabic counting for the numbers a captain reads on the delivery screens.
///
/// Arabic agrees the noun with the number: one is singular, two is the dual,
/// three to ten take the plural, and eleven and up go back to the singular.
/// «4 صنف» is the kind of thing a driver reads as careless, so every count on
/// these screens goes through here instead of being spelled inline.
library;

/// «صنف واحد»، «صنفين»، «4 أصناف»، «12 صنف».
String itemsCount(int n) {
  if (n == 1) return 'صنف واحد';
  if (n == 2) return 'صنفين';
  if (n >= 3 && n <= 10) return '$n أصناف';
  return '$n صنف';
}

/// The same noun with "another" agreeing with it: «صنف واحد تاني»،
/// «صنفين تانيين»، «4 أصناف تانية»، «12 صنف تاني».
String moreItems(int n) {
  if (n == 1) return 'صنف واحد تاني';
  if (n == 2) return 'صنفين تانيين';
  if (n >= 3 && n <= 10) return '$n أصناف تانية';
  return '$n صنف تاني';
}

/// «توصيلة واحدة»، «توصيلتين»، «4 توصيلات»، «12 توصيلة».
String deliveriesCount(int n) {
  if (n == 1) return 'توصيلة واحدة';
  if (n == 2) return 'توصيلتين';
  if (n >= 3 && n <= 10) return '$n توصيلات';
  return '$n توصيلة';
}
