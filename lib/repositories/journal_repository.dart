import '../core/constants.dart';
import '../models/journal_entry.dart';
import '../services/local_storage_service.dart';

class JournalRepository {
  JournalRepository(this._storage);

  final LocalStorageService _storage;

  List<JournalEntry> loadAll() {
    final raw = _storage.readJson(StorageKeys.journal);
    if (raw is! List) return [];
    final entries = <JournalEntry>[];
    for (final item in raw) {
      if (item is! Map) continue;
      try {
        entries.add(JournalEntry.fromJson(Map<String, dynamic>.from(item)));
      } catch (_) {
        // Skip a corrupted record rather than losing the whole journal.
        continue;
      }
    }
    return entries;
  }

  Future<bool> saveAll(List<JournalEntry> entries) {
    return _storage.writeJson(
      StorageKeys.journal,
      entries.map((e) => e.toJson()).toList(),
    );
  }

  Future<bool> clear() => _storage.remove(StorageKeys.journal);
}
