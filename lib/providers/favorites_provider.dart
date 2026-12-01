import 'package:flutter/foundation.dart';

import '../core/utils/snackbar.dart';
import '../models/coffee.dart';
import '../repositories/favorites_repository.dart';

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._repo) : _items = _repo.loadAll();

  final FavoritesRepository _repo;
  List<Coffee> _items;

  /// Newest favorite first.
  List<Coffee> get items => _items.reversed.toList();
  int get count => _items.length;

  bool isFavorite(String id) => _items.any((c) => c.id == id);

  Future<void> toggle(Coffee coffee) async {
    final previous = _items;
    if (isFavorite(coffee.id)) {
      _items = _items.where((c) => c.id != coffee.id).toList();
    } else {
      _items = [..._items, coffee];
    }
    notifyListeners();

    final ok = await _repo.saveAll(_items);
    if (!ok) {
      _items = previous;
      notifyListeners();
      showBrewSnack(
        'Could not save your favorites in this browser.',
        isError: true,
      );
    }
  }

  Future<void> clearAll() async {
    _items = [];
    notifyListeners();
    await _repo.clear();
  }
}
