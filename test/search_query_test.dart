import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/search_query.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/state/app_state.dart';

/// The three products the owner searched for and got nothing, exactly as the
/// till stores them. He typed «شيبسى فلفل حلو», «كراميل مملح كافيه» and
/// «كيت كات ميني».
const String _shibsi = '95 جرام شيبسى فلفل حلو';
const String _caramel = '3*1 كراميل مملح علي كافيه 18 جم';
const String _kitkat = '2 صوبع كيت كات ميني';

Product _product(
  String name, {
  String id = 'p1',
  String subtitle = '',
  String brandId = '',
  String categoryId = 'c1',
  String barcode = '',
}) =>
    Product(
      id: id,
      name: name,
      subtitle: subtitle,
      price: 10,
      unit: 'قطعة',
      categoryId: categoryId,
      emoji: '🛒',
      tint: const Color(0xFFEEEEEE),
      brandId: brandId,
      barcode: barcode,
    );

void main() {
  group('the fold', () {
    test('ى and ي are the same letter', () {
      expect(normaliseArabic('شيبسى'), normaliseArabic('شيبسي'));
    });

    test('أ إ آ and ا are the same letter', () {
      expect(normaliseArabic('أرز'), normaliseArabic('ارز'));
      expect(normaliseArabic('إيدام'), normaliseArabic('ايدام'));
      expect(normaliseArabic('آيس كريم'), normaliseArabic('ايس كريم'));
    });

    test('ة and ه are the same letter', () {
      expect(normaliseArabic('كرتونة'), normaliseArabic('كرتونه'));
    });

    test('tatweel and harakat are dropped', () {
      expect(normaliseArabic('شيـــبسى'), normaliseArabic('شيبسى'));
      expect(normaliseArabic('كِيت كَات'), normaliseArabic('كيت كات'));
    });

    test('the till marks are stripped on both sides', () {
      expect(normaliseArabic('3*1 كراميل'), normaliseArabic('31 كراميل'));
      expect(normaliseArabic('شيبسي (فلفل)'), normaliseArabic('شيبسي فلفل'));
    });
  });

  group('the three products he tried', () {
    test('«شيبسى فلفل حلو» finds the 95 gram bag', () {
      expect(matchesSearchWords([_shibsi], 'شيبسى فلفل حلو'), isTrue);
    });

    test('«كراميل مملح كافيه» finds the 3*1 bar', () {
      expect(matchesSearchWords([_caramel], 'كراميل مملح كافيه'), isTrue);
    });

    test('«كيت كات ميني» finds the kitkat', () {
      expect(matchesSearchWords([_kitkat], 'كيت كات ميني'), isTrue);
    });
  });

  test('the order of the words does not matter', () {
    expect(matchesSearchWords([_shibsi], 'فلفل حلو شيبسى'), isTrue);
    expect(matchesSearchWords([_caramel], 'كافيه مملح كراميل'), isTrue);
    expect(matchesSearchWords([_kitkat], 'ميني كيت كات'), isTrue);
  });

  test('ى and ي are interchangeable in the query and in the name', () {
    expect(matchesSearchWords(['شيبسي فلفل حلو'], 'شيبسى'), isTrue);
    expect(matchesSearchWords(['شيبسى فلفل حلو'], 'شيبسي'), isTrue);
    expect(matchesSearchWords(['كرتونه بيض'], 'كرتونة'), isTrue);
    expect(matchesSearchWords(['كرتونة بيض'], 'كرتونه'), isTrue);
  });

  test('the asterisk the till prints does not hide the product', () {
    expect(matchesSearchWords([_caramel], '3*1 كراميل'), isTrue);
    expect(matchesSearchWords(['31 كراميل مملح'], '3*1 كراميل'), isTrue);
  });

  test('a word that is not there still gives nothing', () {
    expect(matchesSearchWords([_shibsi], 'شيبسى كراميل'), isFalse);
    expect(matchesSearchWords([_shibsi], 'بسكويت'), isFalse);
  });

  group('the app search', () {
    test('the three products come back through AppState.search', () {
      final state = AppState()..phase = AppPhase.ready;
      state.setServerProductsForTest([
        _product(_shibsi, id: 'shibsi'),
        _product(_caramel, id: 'caramel'),
        _product(_kitkat, id: 'kitkat'),
      ]);
      expect(state.search('شيبسى فلفل حلو').map((p) => p.id), ['shibsi']);
      expect(state.search('كراميل مملح كافيه').map((p) => p.id), ['caramel']);
      expect(state.search('كيت كات ميني').map((p) => p.id), ['kitkat']);
    });

    test('a brand name finds a product whose name never says it', () {
      final state = AppState()..phase = AppPhase.ready;
      state.setServerBrandsForTest([
        const Brand(id: 'b-juhayna', name: 'جهينة'),
      ]);
      state.setServerProductsForTest([
        _product('لبن كامل الدسم ١ لتر', id: 'milk', brandId: 'b-juhayna'),
        _product(_shibsi, id: 'shibsi'),
      ]);
      expect(state.search('جهينه').map((p) => p.id), ['milk']);
    });

    test('a department name finds its products', () {
      final state = AppState()..phase = AppPhase.ready;
      state.setServerCategoriesForTest([
        const Category(
          id: 'c-bakery',
          name: 'مخبوزات',
          emoji: '🥖',
          colors: [],
        ),
      ]);
      state.setServerProductsForTest([
        _product('توست أبيض', id: 'toast', categoryId: 'c-bakery'),
        _product(_shibsi, id: 'shibsi', categoryId: 'c-snacks'),
      ]);
      expect(state.search('مخبوزات').map((p) => p.id), ['toast']);
    });
  });

  group('the server filter', () {
    test('one ANDed group per word, each with every spelling', () {
      final filter = searchFilter('شيبسى فلفل حلو');
      expect(filter.startsWith('and('), isTrue,
          reason: 'two words or more must be ANDed');
      expect('or('.allMatches(filter).length, 3,
          reason: 'one or() group per word');
      // «شيبسى» folds to «شيبسي», and the group carries both spellings
      expect(filter.contains('%شيبسي%'), isTrue);
      expect(filter.contains('%شيبسى%'), isTrue);
      expect(filter.contains('name.ilike.'), isTrue);
      expect(filter.contains('subtitle.ilike.'), isTrue);
      expect(filter.contains('barcode.ilike.'), isTrue);
    });

    test('a single word needs no AND wrapper', () {
      final filter = searchFilter('شيبسى');
      expect(filter.startsWith('or('), isTrue);
      expect(filter.contains('and('), isFalse);
    });

    test('a word that names a brand or a department asks for its ids', () {
      final filter = searchFilter(
        'جهينة لبن',
        brandIdsFor: (word) => word == 'جهينه' ? {'b1'} : <String>{},
        categoryIdsFor: (word) => word == 'لبن' ? {'c1', 'c2'} : <String>{},
      );
      expect(filter.contains('brand_id.in.("b1")'), isTrue);
      expect(filter.contains('category_id.in.("c1","c2")'), isTrue);
    });

    test('the till asterisk is asked for as typed and as folded', () {
      final filter = searchFilter('3*1 كراميل');
      // the catalogue stores «3*1 كراميل ...», the customer may type either
      expect(filter.contains('%3*1%'), isTrue,
          reason: 'the stored spelling must be asked for');
      expect(filter.contains('%31%'), isTrue,
          reason: 'and so must the folded one');
    });

    test('an empty query asks for nothing', () {
      expect(searchFilter('   '), '');
    });

    test('the broad fallback flattens every word into one or-list', () {
      final broad = searchFilterBroad('شيبسى فلفل');
      expect(broad.contains('and('), isFalse);
      expect(broad.contains('%شيبسي%'), isTrue);
      expect(broad.contains('%فلفل%'), isTrue);
    });
  });
}
