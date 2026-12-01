import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/journal_entry.dart';
import '../repositories/journal_repository.dart';

class JournalProvider extends ChangeNotifier {
  JournalProvider(this._repo) : _entries = _sorted(_repo.loadAll());

  final JournalRepository _repo;
  List<JournalEntry> _entries;

  static List<JournalEntry> _sorted(List<JournalEntry> list) {
    final copy = [...list];
    copy.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
    });
    return copy;
  }

  /// Newest first.
  List<JournalEntry> get entries => _entries;
  bool get isEmpty => _entries.isEmpty;

  JournalEntry? byId(String id) {
    for (final entry in _entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  // ---- Statistics ----------------------------------------------------------

  int get total => _entries.length;

  double? get averageRating {
    if (_entries.isEmpty) return null;
    final sum = _entries.fold<int>(0, (acc, e) => acc + e.rating);
    return sum / _entries.length;
  }

  int get thisMonth {
    final now = DateTime.now();
    return _entries
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .length;
  }

  /// The tasting tag that appears most often (null when nothing is tagged).
  String? get topFlavor {
    final counts = <String, int>{};
    for (final entry in _entries) {
      for (final tag in entry.tags) {
        counts[tag] = (counts[tag] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return null;
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  /// Rough size of the persisted journal, in bytes (localStorage is ~5 MB).
  int get approxStorageBytes =>
      utf8.encode(jsonEncode(_entries.map((e) => e.toJson()).toList())).length;

  // ---- Commands ------------------------------------------------------------

  /// Adds or replaces [entry]. Returns false (and rolls back) when the browser
  /// refuses to store it, e.g. because localStorage is full.
  Future<bool> save(JournalEntry entry) async {
    final previous = _entries;
    final exists = _entries.any((e) => e.id == entry.id);
    final next = exists
        ? _entries.map((e) => e.id == entry.id ? entry : e).toList()
        : [..._entries, entry];
    _entries = _sorted(next);
    notifyListeners();

    final ok = await _repo.saveAll(_entries);
    if (!ok) {
      _entries = previous;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> delete(String id) async {
    final previous = _entries;
    _entries = _entries.where((e) => e.id != id).toList();
    notifyListeners();

    final ok = await _repo.saveAll(_entries);
    if (!ok) {
      _entries = previous;
      notifyListeners();
    }
    return ok;
  }

  Future<void> clearAll() async {
    _entries = [];
    notifyListeners();
    await _repo.clear();
  }
}
