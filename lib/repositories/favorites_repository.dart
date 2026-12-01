import '../core/constants.dart';
import '../models/coffee.dart';
import '../services/local_storage_service.dart';

/// Favorites are stored as full coffee snapshots, so the Favorites page keeps
/// working even when the API is unreachable.
class FavoritesRepository {
  FavoritesRepository(this._storage);

  final LocalStorageService _storage;

  /// Ordered oldest -> newest.
  List<Coffee> loadAll() {
    final raw = _storage.readJson(StorageKeys.favorites);
    if (raw is! List) return [];
    final coffees = <Coffee>[];
    for (final item in raw) {
      if (item is! Map) continue;
      try {
        coffees.add(Coffee.fromJson(Map<String, dynamic>.from(item)));
      } catch (_) {
        continue;
      }
    }
    return coffees;
  }

  Future<bool> saveAll(List<Coffee> coffees) {
    return _storage.writeJson(
      StorageKeys.favorites,
      coffees.map((c) => c.toJson()).toList(),
    );
  }

  Future<bool> clear() => _storage.remove(StorageKeys.favorites);
}
