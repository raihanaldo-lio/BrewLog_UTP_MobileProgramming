import 'package:flutter/foundation.dart';

import '../models/coffee.dart';
import '../repositories/coffee_repository.dart';

enum LoadStatus { loading, ready }

/// Discovery state: the coffee list (live API or demo fallback), search query
/// and category filter. All filtering logic lives here, not in widgets.
class CoffeeProvider extends ChangeNotifier {
  CoffeeProvider(this._repo);

  final CoffeeRepository _repo;

  static const String allFilter = 'All';
  static const List<String> _filterOrder = [
    'Hot',
    'Iced',
    'Milk-based',
    'Black',
    'Chocolate',
  ];

  LoadStatus _status = LoadStatus.loading;
  bool _refreshing = false;
  List<Coffee> _all = const [];
  CoffeeDataSource _source = CoffeeDataSource.dataset;
  List<CoffeeCategory> _failed = const [];
  String? _message;
  String _query = '';
  String _filter = allFilter;

  LoadStatus get status => _status;
  bool get isLoading => _status == LoadStatus.loading;
  bool get isRefreshing => _refreshing;
  List<Coffee> get all => _all;

  CoffeeDataSource get source => _source;

  /// True when the screen shows bundled demo data instead of live data.
  bool get isDemo => _source == CoffeeDataSource.demo;

  /// True when the BREWLOG dataset failed and the public API was used instead.
  bool get isPublicApi => _source == CoffeeDataSource.publicApi;
  List<CoffeeCategory> get failedCategories => _failed;
  String? get message => _message;
  bool get hasProblem => isDemo || isPublicApi || _failed.isNotEmpty;

  String get query => _query;
  String get filter => _filter;
  bool get hasActiveFilters => _query.trim().isNotEmpty || _filter != allFilter;

  Future<void> load() async {
    _refreshing = true;
    if (_all.isEmpty) _status = LoadStatus.loading;
    notifyListeners();

    final result = await _repo.load();
    _all = result.coffees;
    _source = result.source;
    _failed = result.failedCategories;
    _message = result.message;
    _status = LoadStatus.ready;
    _refreshing = false;

    // Drop a filter that no longer exists in the new data set.
    if (!filters.contains(_filter)) {
      _filter = allFilter;
    }
    notifyListeners();
  }

  /// Filter chips for Explore; only those with at least one coffee.
  List<String> get filters {
    final present = <String>{for (final c in _all) ...c.labels};
    return [allFilter, ..._filterOrder.where(present.contains)];
  }

  List<Coffee> get filtered {
    final q = _query.trim().toLowerCase();
    return _all.where((coffee) {
      if (_filter != allFilter && !coffee.labels.contains(_filter)) {
        return false;
      }
      if (q.isEmpty) return true;
      return coffee.title.toLowerCase().contains(q) ||
          coffee.ingredients.any((i) => i.toLowerCase().contains(q)) ||
          coffee.description.toLowerCase().contains(q);
    }).toList();
  }

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  void setFilter(String value) {
    if (value == _filter) return;
    _filter = value;
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _filter = allFilter;
    notifyListeners();
  }

  Coffee? byId(String id) {
    for (final coffee in _all) {
      if (coffee.id == id) return coffee;
    }
    return null;
  }

  /// A stable "coffee of the day": prefers items that have a photo.
  Coffee? get featured {
    if (_all.isEmpty) return null;
    final withImage = _all.where((c) => c.imageUrl != null).toList();
    final pool = withImage.isNotEmpty ? withImage : _all;
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays;
    return pool[dayOfYear % pool.length];
  }

  /// Coffees that share the most labels / ingredients with [coffee].
  List<Coffee> related(Coffee coffee, {int limit = 4}) {
    final ingredients = coffee.ingredients.map((e) => e.toLowerCase()).toSet();
    final scored = <MapEntry<Coffee, int>>[];
    for (final other in _all) {
      if (other.id == coffee.id) continue;
      var score = 0;
      for (final label in other.labels) {
        if (coffee.labels.contains(label)) score += 2;
      }
      for (final ingredient in other.ingredients) {
        if (ingredients.contains(ingredient.toLowerCase())) score += 1;
      }
      scored.add(MapEntry(other, score));
    }
    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.take(limit).map((e) => e.key).toList();
  }
}
