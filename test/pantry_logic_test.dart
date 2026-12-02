import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/logic/pantry_logic.dart';
import 'package:pocket_pantry/models/pantry_item.dart';

void main() {
  // Fixed "today" so tests never depend on the real date.
  final today = DateTime(2026, 12, 2);

  PantryItem item(String id, String name, int daysFromToday) => PantryItem(
        id: id,
        name: name,
        expiry: DateTime(2026, 12, 2 + daysFromToday),
        quantity: 1,
        unit: 'pcs',
      );

  group('Status rule (threshold = 2 days)', () {
    test('-1 day left is Expired', () {
      expect(statusFor(-1), ItemStatus.expired);
    });

    test('0 days left is Soon', () {
      expect(statusFor(0), ItemStatus.soon);
    });

    test('2 days left (the threshold) is Soon', () {
      expect(statusFor(2), ItemStatus.soon);
    });

    test('3 days left (threshold + 1) is OK', () {
      expect(statusFor(3), ItemStatus.ok);
    });
  });

  group('daysLeft', () {
    test('counts calendar days between today and expiry', () {
      expect(daysLeft(DateTime(2026, 12, 5), today), 3);
      expect(daysLeft(DateTime(2026, 12, 2), today), 0);
      expect(daysLeft(DateTime(2026, 12, 1), today), -1);
    });
  });

  group('Sort rule (by name A-Z, tie: fewest days left first)', () {
    test('sorts by name A-Z, ignoring case', () {
      final sorted = sortItems([
        item('1', 'milk', 5),
        item('2', 'Apple', 5),
        item('3', 'Bread', 5),
      ], today);
      expect(sorted.map((i) => i.name).toList(), ['Apple', 'Bread', 'milk']);
    });

    test('same name: fewest days left comes first', () {
      final sorted = sortItems([
        item('a', 'Milk', 10),
        item('b', 'Milk', -2),
        item('c', 'Milk', 3),
      ], today);
      expect(sorted.map((i) => i.id).toList(), ['b', 'c', 'a']);
    });
  });

  group('Text helpers', () {
    test('daysText', () {
      expect(daysText(0), 'today');
      expect(daysText(1), 'in 1 day');
      expect(daysText(3), 'in 3 days');
      expect(daysText(-2), '2 days ago');
    });
  });
}