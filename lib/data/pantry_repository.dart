import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pantry_item.dart';

/// Saves and loads the pantry list on the phone.
class PantryRepository {
  static const String _key = 'pantry_items';

  /// Reads all saved items. Returns an empty list if nothing is saved
  /// or if the saved data is damaged.
  Future<List<PantryItem>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return [];
    try {
      final list = jsonDecode(text) as List<dynamic>;
      return list
          .map((e) => PantryItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Writes the whole list, replacing what was saved before.
  Future<void> save(List<PantryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(items.map((i) => i.toJson()).toList());
    await prefs.setString(_key, text);
  }
}