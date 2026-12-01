import 'dart:convert';

import 'package:brewlog/data/demo_coffee_data.dart';
import 'package:brewlog/models/account.dart';
import 'package:brewlog/models/coffee.dart';
import 'package:brewlog/models/journal_entry.dart';
import 'package:brewlog/services/password_hasher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Coffee.fromApi', () {
    final raw = jsonDecode('''
    [
      {"title":"Latte","description":"Creamy","ingredients":["Espresso","Steamed Milk"],"image":"http://example.com/latte.jpg","id":1},
      {"title":"  ","description":"x","ingredients":[],"image":"","id":2},
      {"title":"Black","description":"","ingredients":["Coffee"],"image":"notaurl","id":3},
      {"title":"Mocha","ingredients":"Espresso, Chocolate, Milk","id":4}
    ]''') as List;

    final parsed = <Coffee>[];
    var skipped = 0;
    for (final item in raw) {
      try {
        parsed.add(
          Coffee.fromApi(
            Map<String, dynamic>.from(item as Map),
            CoffeeCategory.hot,
          ),
        );
      } on FormatException {
        skipped++;
      }
    }

    test('skips items without a title', () {
      expect(skipped, 1);
      expect(parsed.length, 3);
    });

    test('builds composite ids and upgrades http images', () {
      expect(parsed[0].id, 'hot-1');
      expect(parsed[0].imageUrl, 'https://example.com/latte.jpg');
      expect(parsed[1].imageUrl, isNull);
    });

    test('derives labels used by Explore filters', () {
      expect(parsed[0].labels, contains('Milk-based'));
      expect(parsed[1].labels, contains('Black'));
      expect(parsed[2].labels, contains('Chocolate'));
    });

    test('favorites JSON round trip', () {
      final copy = Coffee.fromJson(
        jsonDecode(jsonEncode(parsed[0].toJson())) as Map<String, dynamic>,
      );
      expect(copy, parsed[0]);
      expect(copy.title, 'Latte');
    });
  });

  group('category inference', () {
    test('iced drinks listed under /hot are shown as Iced', () {
      final coffee = Coffee.fromApi({
        'id': 14,
        'title': 'Iced Latte',
        'ingredients': ['Espresso', 'Milk', 'Ice'],
      }, CoffeeCategory.hot);
      expect(coffee.category, CoffeeCategory.iced);
      // The id keeps the API category so ids stay unique across lists.
      expect(coffee.id, 'hot-14');
    });

    test('a normal hot drink stays Hot', () {
      final coffee = Coffee.fromApi({
        'id': 4,
        'title': 'Cappuccino',
        'ingredients': ['Espresso', 'Steamed Milk', 'Milk Foam'],
      }, CoffeeCategory.hot);
      expect(coffee.category, CoffeeCategory.hot);
    });
  });

  group('coffee-only curation', () {
    Coffee make(String title, List<String> ingredients) => Coffee.fromApi({
      'id': 1,
      'title': title,
      'ingredients': ingredients,
    }, CoffeeCategory.hot);

    test('keeps real coffee drinks', () {
      expect(
        make('Cold Brew', ['Long steeped coffee', 'Ice']).isCoffeeDrink,
        isTrue,
      );
      expect(make('Latte', ['Espresso', 'Steamed milk']).isCoffeeDrink, isTrue);
    });

    test('hides juice, tea and lemonade', () {
      expect(
        make('Orange Juice', ['Fresh oranges', 'Ice']).isCoffeeDrink,
        isFalse,
      );
      expect(make('Black Tea', ['Tea']).isCoffeeDrink, isFalse);
      expect(
        make('Matcha Latte', ['Matcha powder', 'Milk']).isCoffeeDrink,
        isFalse,
      );
    });
  });

  group('PasswordHasher / Account', () {
    test('verifies the right password and rejects wrong ones', () {
      final salt = PasswordHasher.newSalt();
      final hash = PasswordHasher.hash('Secret123', salt);
      expect(PasswordHasher.verify('Secret123', salt, hash), isTrue);
      expect(PasswordHasher.verify('secret123', salt, hash), isFalse);
      expect(PasswordHasher.verify('', salt, hash), isFalse);
    });

    test('salts make equal passwords hash differently', () {
      final a = PasswordHasher.newSalt();
      final b = PasswordHasher.newSalt();
      expect(a, isNot(b));
      expect(
        PasswordHasher.hash('Secret123', a),
        isNot(PasswordHasher.hash('Secret123', b)),
      );
    });

    test('the stored account never contains the password', () {
      final salt = PasswordHasher.newSalt();
      final account = Account(
        name: 'Raihan',
        email: 'r@example.com',
        salt: salt,
        passwordHash: PasswordHasher.hash('Secret123', salt),
      );
      final json = jsonEncode(account.toJson());
      expect(json.contains('Secret123'), isFalse);
      expect(
        Account.fromJson(jsonDecode(json) as Map<String, dynamic>).email,
        'r@example.com',
      );
    });
  });

  group('demo data', () {
    test('is always flagged as demo and has unique ids', () {
      final demo = demoCoffees();
      expect(demo.every((c) => c.isDemo), isTrue);
      expect(demo.map((c) => c.id).toSet().length, demo.length);
    });
  });

  group('JournalEntry', () {
    final now = DateTime(2026, 11, 22, 9, 30);

    test('JSON round trip keeps fields and photo', () {
      final entry = JournalEntry(
        id: '1',
        coffeeName: 'Ethiopia V60',
        date: DateTime(2026, 11, 20),
        rating: 5,
        tags: ['Floral', 'Citrus'],
        notes: 'Bright and tea-like.',
        photoBase64: base64Encode([1, 2, 3, 4]),
        createdAt: now,
        updatedAt: now,
      );
      final back = JournalEntry.fromJson(
        jsonDecode(jsonEncode(entry.toJson())) as Map<String, dynamic>,
      );
      expect(back.coffeeName, 'Ethiopia V60');
      expect(back.tags, ['Floral', 'Citrus']);
      expect(back.photoBytes?.length, 4);
    });

    test('corrupt photo data does not crash', () {
      final entry = JournalEntry.fromJson({
        'id': 'x',
        'coffeeName': 'Y',
        'date': '2026-01-01T00:00:00.000',
        'rating': 99,
        'createdAt': '2026-01-01T00:00:00.000',
        'photoBase64': '%%%not base64%%%',
      });
      expect(entry.rating, 5);
      expect(entry.hasPhoto, isFalse);
    });
  });
}
