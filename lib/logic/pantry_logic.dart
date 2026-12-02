import '../models/pantry_item.dart';

/// Rule A: last digit of ID 202400075 is 5 -> 2 days
const int soonThreshold = 2;

enum ItemStatus { expired, soon, ok }

/// Calendar days between today and the expiry date.
/// Uses UTC dates so hours and daylight saving never change the result.
int daysLeft(DateTime expiry, DateTime today) {
  final e = DateTime.utc(expiry.year, expiry.month, expiry.day);
  final t = DateTime.utc(today.year, today.month, today.day);
  return e.difference(t).inDays;
}

/// Status rule: <0 Expired, 0..threshold Soon, >threshold OK
ItemStatus statusFor(int days, {int threshold = soonThreshold}) {
  if (days < 0) return ItemStatus.expired;
  if (days <= threshold) return ItemStatus.soon;
  return ItemStatus.ok;
}

String statusLabel(ItemStatus s) {
  switch (s) {
    case ItemStatus.expired:
      return 'Expired';
    case ItemStatus.soon:
      return 'Soon';
    case ItemStatus.ok:
      return 'OK';
  }
}

/// "today", "in 3 days", "2 days ago"
String daysText(int days) {
  if (days == 0) return 'today';
  if (days > 0) return 'in $days ${days == 1 ? 'day' : 'days'}';
  final n = -days;
  return '$n ${n == 1 ? 'day' : 'days'} ago';
}

/// Rule B (odd digit 7): sort by name A-Z,
/// same name -> fewest days left first.
List<PantryItem> sortItems(List<PantryItem> items, DateTime today) {
  final sorted = List<PantryItem>.from(items);
  sorted.sort((a, b) {
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    if (byName != 0) return byName;
    return daysLeft(a.expiry, today).compareTo(daysLeft(b.expiry, today));
  });
  return sorted;
}