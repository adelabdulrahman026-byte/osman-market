/// Arabic-aware product search.
///
/// The till writes names in whichever spelling the cashier typed: «شيبسى» or
/// «شيبسي», «كافيه» or «كافية», «كرتونة» or «كرتونه», with or without the
/// harakat and the tatweel. A customer typing the same product gets nothing if
/// the two spellings are compared letter for letter, which is exactly what
/// happened when «شيبسى فلفل حلو» came back empty.
///
/// So both sides of the comparison are folded to one form here, and the query
/// is read word by word: every word the customer typed must appear somewhere in
/// the product, in any order, and each word may land in any of the columns.
library;

/// Harakat, tanween, shadda, sukun and the dagger alef - they change how a word
/// is read aloud, never which product it is.
final RegExp _diacritics = RegExp('[\u064B-\u0652\u0670\u0653-\u0655]');

/// Tatweel: the stretching stroke cashiers sometimes type between letters.
final RegExp _tatweel = RegExp('\u0640');

/// Everything the server's own filter grammar treats as syntax, and the marks
/// the till prints inside a name («3*1 كراميل», «شيبسي (فلفل)»). They are
/// deleted on *both* sides of the comparison - the query and the stored name -
/// so «3*1» in a name and «31» typed by a customer meet, and a bracket can
/// never break the request. Deleting rather than spacing keeps «3*1» one token;
/// a merged pair like «شيبسي(فلفل)» still answers to both words because the
/// match is a substring per word.
final RegExp _filterSyntax = RegExp(r'[,()*%:"]');

/// The same marks, minus the asterisk: inside a pattern PostgREST reads `*` as
/// `%`, so «3*1» asked for as `%3*1%` still meets the row the till stored.
final RegExp _termSyntax = RegExp(r'[,()%:"]');

final RegExp _spaces = RegExp(r'\s+');

/// One spelling for both sides of every comparison.
///
/// ى becomes ي, أ/إ/آ become ا, ة becomes ه, the harakat and the tatweel are
/// dropped, and the whitespace is collapsed. The letters that carry the same
/// sound in Egyptian product names are now the same letter.
String normaliseArabic(String input) {
  var text = input.toLowerCase();
  text = text.replaceAll(_diacritics, '');
  text = text.replaceAll(_tatweel, '');
  text = text
      .replaceAll('ى', 'ي')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ة', 'ه');
  text = text.replaceAll(_filterSyntax, '');
  return text.replaceAll(_spaces, ' ').trim();
}

/// The customer's query as the words that must all be found.
List<String> searchWords(String query) {
  final folded = normaliseArabic(query);
  if (folded.isEmpty) return const <String>[];
  return folded.split(' ').where((word) => word.isNotEmpty).toList();
}

/// True when every word of [query] appears in one of [haystacks], in any
/// order. An empty query matches nothing.
bool matchesSearchWords(Iterable<String> haystacks, String query) {
  final words = searchWords(query);
  if (words.isEmpty) return false;
  final hay = normaliseArabic(haystacks.where((h) => h.isNotEmpty).join(' '));
  if (hay.isEmpty) return false;
  return words.every(hay.contains);
}

/// The spellings a folded word may wear in the catalogue, so the server's
/// ilike finds the row before anything is folded on its side.
///
/// Only the three ambiguous letters have alternatives: ي (written ى), ا
/// (written أ, إ or آ) and ه (written ة). A word with no ambiguous letter comes
/// back as itself.
List<String> spellingVariants(String foldedWord, {int cap = 8}) {
  if (foldedWord.isEmpty) return const <String>[];
  const back = <String, List<String>>{
    'ي': ['ي', 'ى'],
    'ا': ['ا', 'أ', 'إ', 'آ'],
    'ه': ['ه', 'ة'],
  };
  var out = <String>{''};
  for (final letter in foldedWord.split('')) {
    final options = back[letter] ?? <String>[letter];
    final next = <String>{};
    for (final prefix in out) {
      for (final option in options) {
        next.add(prefix + option);
      }
    }
    out = next;
    if (out.length >= cap * 4) {
      // Keep the growth bounded on a long word: the first spellings are the
      // ones a cashier actually types.
      out = out.take(cap * 4).toSet();
    }
  }
  final list = out.toList()..sort();
  return list.length > cap ? list.take(cap).toList() : list;
}

/// The query as the pairs the server needs: the folded word (what the customer
/// meant) and the word as typed with only the grammar-breaking marks removed
/// (what the till may have stored). «3*1» folds to «31», but the catalogue
/// holds «3*1 كراميل», and PostgREST reads `*` as a wildcard inside a pattern,
/// so `%3*1%` still meets the stored row.
List<({String folded, String typed})> _serverWords(String query) {
  final tokens = query.trim().split(_spaces).where((t) => t.isNotEmpty);
  final out = <({String folded, String typed})>[];
  for (final token in tokens) {
    final folded = normaliseArabic(token);
    if (folded.isEmpty) continue;
    final typed = token
        .toLowerCase()
        .replaceAll(_diacritics, '')
        .replaceAll(_tatweel, '')
        .replaceAll(RegExp(r'[,()%:"]'), '')
        .trim();
    out.add((folded: folded, typed: typed));
  }
  return out;
}

/// The PostgREST filter that asks the server for every row that could hold the
/// query, word by word.
///
/// One `or(...)` group per word - every column and every spelling the word may
/// wear - and the groups joined by `and`, so the order of the words does not
/// matter but all of them must be there. [brandIdsFor] and [categoryIdsFor]
/// turn a word into the ids whose *names* hold it, so a brand or a department
/// is searchable even when the product name never mentions it.
///
/// Returns '' when the query holds nothing to search for.
String searchFilter(
  String query, {
  Set<String> Function(String word)? brandIdsFor,
  Set<String> Function(String word)? categoryIdsFor,
  List<String> columns = const ['name', 'subtitle', 'barcode'],
}) {
  final words = _serverWords(query);
  if (words.isEmpty) return '';
  final groups = <String>[];
  for (final word in words) {
    final terms = <String>[];
    final patterns = <String>{
      ...spellingVariants(word.folded),
      if (word.typed.isNotEmpty) word.typed,
    };
    for (final variant in patterns) {
      final clean = variant.replaceAll(_termSyntax, '').trim();
      if (clean.isEmpty) continue;
      for (final column in columns) {
        terms.add('$column.ilike.%$clean%');
      }
    }
    final brandIds = brandIdsFor?.call(word.folded) ?? const <String>{};
    if (brandIds.isNotEmpty) {
      terms.add('brand_id.in.(${brandIds.map((id) => '"$id"').join(',')})');
    }
    final categoryIds = categoryIdsFor?.call(word.folded) ?? const <String>{};
    if (categoryIds.isNotEmpty) {
      terms.add(
          'category_id.in.(${categoryIds.map((id) => '"$id"').join(',')})');
    }
    if (terms.isEmpty) return '';
    groups.add('or(${terms.join(',')})');
  }
  if (groups.length == 1) return groups.first;
  return 'and(${groups.join(',')})';
}

/// The looser filter used only when the precise one is refused: every spelling
/// of every word against every column, ORed. The rows it returns are then
/// narrowed here with [matchesSearchWords], so recall comes from the server and
/// the word rule is still enforced.
String searchFilterBroad(
  String query, {
  List<String> columns = const ['name', 'subtitle', 'barcode'],
}) {
  final words = _serverWords(query);
  if (words.isEmpty) return '';
  final terms = <String>[];
  for (final word in words) {
    final patterns = <String>{
      ...spellingVariants(word.folded),
      if (word.typed.isNotEmpty) word.typed,
    };
    for (final variant in patterns) {
      final clean = variant.replaceAll(_termSyntax, '').trim();
      if (clean.isEmpty) continue;
      for (final column in columns) {
        terms.add('$column.ilike.%$clean%');
      }
    }
  }
  if (terms.isEmpty) return '';
  return terms.join(',');
}
