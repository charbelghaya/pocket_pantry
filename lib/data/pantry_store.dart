import 'package:flutter/foundation.dart';

import '../models/pantry_item.dart';
import 'pantry_repository.dart';

/// Holds the current list in memory and keeps the phone storage in sync.
/// Screens listen to it and rebuild when it changes.
class PantryStore extends ChangeNotifier {
  PantryStore(this._repository);

  final PantryRepository _repository;

  List<PantryItem> _items = [];
  bool _loaded = false;

  List<PantryItem> get items => List.unmodifiable(_items);
  bool get loaded => _loaded;

  Future<void> load() async {
    _items = await _repository.load();
    _loaded = true;
    notifyListeners();
  }

  Future<void> add(PantryItem item) async {
    _items = [..._items, item];
    notifyListeners();
    await _repository.save(_items);
  }

  Future<void> update(PantryItem item) async {
    _items = [for (final i in _items) i.id == item.id ? item : i];
    notifyListeners();
    await _repository.save(_items);
  }

  Future<void> delete(String id) async {
    _items = _items.where((i) => i.id != id).toList();
    notifyListeners();
    await _repository.save(_items);
  }
}