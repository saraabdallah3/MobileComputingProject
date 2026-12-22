import 'package:flutter_test/flutter_test.dart';
import 'package:padel_rental/models/cart_item.dart';
import 'package:padel_rental/models/equipment.dart';
import 'package:padel_rental/services/cart_service.dart';
import 'package:padel_rental/utils/formatters.dart';
import 'package:padel_rental/utils/pricing.dart';
import 'package:padel_rental/utils/search.dart';
import 'package:padel_rental/utils/validators.dart';

Equipment item(String id, {double price = 50, int available = 5}) => Equipment(
  id: id,
  name: 'Item $id',
  description: '',
  categoryId: 'c',
  barcode: '',
  imageUrl: '',
  pricePerDay: price,
  totalQuantity: available,
  availableQuantity: available,
);

void main() {
  group('Rental cart', () {
    test('total is price x quantity x days for every item', () {
      final cart = CartService()
        ..add(item('a', price: 50), 2)
        ..add(item('b', price: 19.99))
        ..setDays(3);
      expect(cart.total, 359.97);
      expect(cart.count, 3);
    });

    test('quantity can be edited but not above the stock', () {
      final cart = CartService()..add(item('a', available: 3));
      cart.setQuantity('a', 3);
      cart.setQuantity('a', 4);
      expect(cart.count, 3);
      expect(cart.add(item('a', available: 3)), isNotNull);
    });

    test('number of different items is limited', () {
      final cart = CartService();
      for (var i = 0; i < CartService.maxDifferentItems; i++) {
        expect(cart.add(item('$i')), isNull);
      }
      expect(cart.add(item('extra')), isNotNull);
    });

    test('refresh lowers quantity or removes a sold out item', () {
      final cart = CartService()..add(item('a'), 4);
      cart.refresh('a', item('a', available: 2));
      expect(cart.count, 2);
      cart.refresh('a', item('a', available: 0));
      expect(cart.isEmpty, isTrue);
    });

    test('accepts exact stock and rejects a zero-stock item', () {
      final cart = CartService();
      expect(cart.add(item('a', available: 2), 2), isNull);
      expect(cart.add(item('b', available: 0)), isNotNull);
      expect(cart.count, 2);
    });

    test('rejects invalid prices when adding or refreshing items', () {
      final cart = CartService();
      expect(cart.add(item('a', price: -1)), isNotNull);
      expect(cart.add(item('b', price: double.infinity)), isNotNull);
      expect(cart.isEmpty, isTrue);

      cart.add(item('c'));
      cart.refresh('c', item('c', price: double.nan));
      expect(cart.isEmpty, isTrue);
    });
  });

  test('search ignores case and punctuation', () {
    expect(matchesQuery('Padel rackets.', ['Pro', 'Padel Rackets']), isTrue);
    expect(matchesQuery('shoes', ['Padel Rackets']), isFalse);
    expect(matchesQuery('', ['anything']), isTrue);
  });

  test('validators', () {
    expect(Validators.email('a@b.com'), isNull);
    expect(Validators.email('ab.com'), isNotNull);
    expect(Validators.password('abc12345'), isNull);
    expect(Validators.password('abcdefgh'), isNotNull);
    expect(Validators.price('0'), isNotNull);
    expect(Validators.quantity('-1'), isNotNull);
  });

  group('Cart edge cases', () {
    test('adding the same item twice merges the quantity', () {
      final cart = CartService()
        ..add(item('a'))
        ..add(item('a'), 2);
      expect(cart.items.length, 1);
      expect(cart.count, 3);
    });

    test('adding more than the stock is refused and changes nothing', () {
      final cart = CartService()..add(item('a', available: 2));
      expect(cart.add(item('a', available: 2), 2), isNotNull);
      expect(cart.count, 1);
    });

    test('quantity below 1 is refused', () {
      final cart = CartService();
      expect(cart.add(item('a'), 0), isNotNull);
      expect(cart.isEmpty, isTrue);
      cart.add(item('a'), 2);
      cart.setQuantity('a', 0);
      expect(cart.count, 2);
    });

    test('rental days stay between 1 and 30', () {
      final cart = CartService()..add(item('a', price: 10));
      cart.setDays(0);
      expect(cart.days, 1);
      cart.setDays(99);
      expect(cart.days, CartService.maxDays);
      expect(cart.total, 300);
    });

    test('remove and clear empty the cart and reset the days', () {
      final cart = CartService()
        ..add(item('a'))
        ..add(item('b'))
        ..setDays(5);
      cart.remove('a');
      expect(cart.items.length, 1);
      cart.clear();
      expect(cart.isEmpty, isTrue);
      expect(cart.days, 1);
      expect(cart.total, 0);
    });

    test('listeners are told when the cart changes', () {
      final cart = CartService();
      var calls = 0;
      cart.addListener(() => calls++);
      cart.add(item('a'));
      cart.setDays(2);
      cart.remove('a');
      expect(calls, 3);
    });

    test('refresh uses the new price', () {
      final cart = CartService()..add(item('a', price: 50));
      cart.refresh('a', item('a', price: 60));
      expect(cart.total, 60);
    });
  });

  group('Pricing', () {
    test('line total is price x quantity x days, rounded to cents', () {
      expect(lineTotal(19.99, 3, 2), 119.94);
      expect(
        CartItem(equipment: item('a', price: 25), quantity: 2).total(3),
        150,
      );
    });

    test('sums do not show floating point noise', () {
      expect(sumMoney([0.1, 0.2]), 0.3);
      expect(sumMoney([]), 0);
    });

    test('zero inputs produce zero and negative inputs are rejected', () {
      expect(lineTotal(0, 3, 2), 0);
      expect(lineTotal(10, 0, 2), 0);
      expect(lineTotal(10, 3, 0), 0);
      expect(() => lineTotal(-1, 1, 1), throwsArgumentError);
      expect(() => lineTotal(1, -1, 1), throwsArgumentError);
      expect(() => lineTotal(1, 1, -1), throwsArgumentError);
    });

    test('non-finite money values are rejected', () {
      expect(() => lineTotal(double.nan, 1, 1), throwsArgumentError);
      expect(() => lineTotal(double.infinity, 1, 1), throwsArgumentError);
      expect(() => sumMoney([double.nan]), throwsArgumentError);
      expect(() => sumMoney([double.infinity]), throwsArgumentError);
      expect(() => sumMoney([-0.01]), throwsArgumentError);
    });
  });

  group('Equipment', () {
    test('stock helpers', () {
      final e = Equipment(
        id: 'x',
        name: 'x',
        description: '',
        categoryId: 'c',
        barcode: '',
        imageUrl: '',
        pricePerDay: 10,
        totalQuantity: 5,
        availableQuantity: 2,
      );
      expect(e.inStock, isTrue);
      expect(e.rentedQuantity, 3);
      expect(item('z', available: 0).inStock, isFalse);
    });
  });

  group('Search', () {
    test('every word must match, in any field', () {
      expect(matchesQuery('pro racket', ['Pro Racket 2', 'x']), isTrue);
      expect(matchesQuery('pro shoes', ['Pro Racket 2']), isFalse);
      expect(matchesQuery('628123', ['Ball', '628123456']), isTrue);
    });
  });

  group('Equipment filtering', () {
    final rackets = item('racket', available: 3);
    final shoes = Equipment(
      id: 'shoes',
      name: 'Pro Court Shoes',
      description: 'Lightweight',
      categoryId: 'shoes',
      barcode: '987654',
      imageUrl: '',
      pricePerDay: 30,
      totalQuantity: 2,
      availableQuantity: 2,
    );
    final equipment = [
      rackets,
      shoes,
      Equipment(
        id: 'ball',
        name: 'Training Ball',
        description: '',
        categoryId: 'balls',
        barcode: '123456',
        imageUrl: '',
        pricePerDay: 10,
        totalQuantity: 4,
        availableQuantity: 4,
      ),
    ];
    final categoryNames = {
      'c': 'Padel Rackets',
      'shoes': 'Shoes',
      'balls': 'Balls',
    };

    test('combines category and text filters', () {
      expect(
        filterEquipment(
          equipment,
          query: 'item racket',
          categoryNames: categoryNames,
          categoryId: 'c',
        ).map((e) => e.id),
        ['racket'],
      );
      expect(
        filterEquipment(
          equipment,
          query: 'pro',
          categoryNames: categoryNames,
          categoryId: 'c',
        ),
        isEmpty,
      );
    });

    test('supports voice text and barcode search and empty results', () {
      expect(
        filterEquipment(
          equipment,
          query: '  PRO court! ',
          categoryNames: categoryNames,
        ).map((e) => e.id),
        ['shoes'],
      );
      expect(
        filterEquipment(
          equipment,
          query: '123456',
          categoryNames: categoryNames,
        ).map((e) => e.id),
        ['ball'],
      );
      expect(
        filterEquipment(
          equipment,
          query: 'not found',
          categoryNames: categoryNames,
        ),
        isEmpty,
      );
    });
  });

  group('Validators and formatters', () {
    test('phone', () {
      expect(Validators.phone('01012345678'), isNull);
      expect(Validators.phone('+201012345678'), isNull);
      expect(Validators.phone('12345678'), isNull);
      expect(Validators.phone('123456789012345'), isNull);
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone('1234567890123456'), isNotNull);
      expect(Validators.phone('abc'), isNotNull);
    });

    test('required, password and price edge cases', () {
      expect(Validators.required('  '), isNotNull);
      expect(Validators.required('x'), isNull);
      expect(Validators.required(null), isNotNull);
      expect(Validators.email('  a@b.com  '), isNull);
      expect(Validators.email('a@b..com'), isNotNull);
      expect(Validators.email('.a@b.com'), isNotNull);
      expect(Validators.email('a@b.com.'), isNotNull);
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('12345678'), isNotNull);
      expect(Validators.password('abcdef1'), isNotNull);
      expect(Validators.password('abcdefgh1'), isNull);
      expect(Validators.price('abc'), isNotNull);
      expect(Validators.price('-1'), isNotNull);
      expect(Validators.price('NaN'), isNotNull);
      expect(Validators.price('Infinity'), isNotNull);
      expect(Validators.price('49.5'), isNull);
      expect(Validators.quantity('0'), isNull);
      expect(Validators.quantity(' 5 '), isNull);
      expect(Validators.quantity('-1'), isNotNull);
      expect(Validators.quantity('1.5'), isNotNull);
    });

    test('money and dates', () {
      expect(formatMoney(12.5), '12.50 EGP');
      expect(formatDate(DateTime(2026, 3, 5)), '05/03/2026');
      expect(formatDate(null), '-');
      expect(formatDateTime(DateTime(2026, 3, 5, 9, 7)), '05/03/2026 09:07');
    });
  });
}
