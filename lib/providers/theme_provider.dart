import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../repositories/settings_repository.dart';

/// Holds the selected ThemeMode plus the profile (display name and photo), and
/// persists them to local storage.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._repo)
    : _mode = _repo.loadThemeMode(),
      _profileName = _repo.loadProfileName();

  final SettingsRepository _repo;

  ThemeMode _mode;
  String _profileName;
  Uint8List? _avatar;

  ThemeMode get mode => _mode;
  String get profileName => _profileName;

  /// Profile photo, or null (the UI then shows the name's initial).
  Uint8List? get avatar => _avatar;

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await _repo.saveThemeMode(mode);
  }

  Future<void> setProfileName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed == _profileName) return;
    _profileName = trimmed;
    notifyListeners();
    await _repo.saveProfileName(trimmed);
  }

  Future<bool> setAvatar(Uint8List? bytes) async {
    final previous = _avatar;
    _avatar = bytes;
    notifyListeners();
    final ok = await _repo.saveAvatar(bytes);
    if (!ok) {
      _avatar = previous;
      notifyListeners();
    }
    return ok;
  }
}
