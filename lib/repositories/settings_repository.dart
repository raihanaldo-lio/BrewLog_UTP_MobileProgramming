import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart' show ThemeMode;

import '../core/constants.dart';
import '../services/local_storage_service.dart';

class SettingsRepository {
  SettingsRepository(this._storage);

  final LocalStorageService _storage;

  ThemeMode loadThemeMode() {
    switch (_storage.readString(StorageKeys.themeMode)) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      case 'light':
      default:
        return ThemeMode.light; // Light is the default.
    }
  }

  Future<bool> saveThemeMode(ThemeMode mode) =>
      _storage.writeString(StorageKeys.themeMode, mode.name);

  String loadProfileName() {
    final name = _storage.readString(StorageKeys.profileName)?.trim();
    return (name == null || name.isEmpty) ? AppInfo.defaultProfileName : name;
  }

  Future<bool> saveProfileName(String name) =>
      _storage.writeString(StorageKeys.profileName, name);

  /// Profile photo (small JPEG). Null when none was set.
  Uint8List? loadAvatar() {
    final raw = _storage.readString(StorageKeys.profileAvatar);
    if (raw == null || raw.isEmpty) return null;
    try {
      return base64Decode(raw);
    } on FormatException {
      return null;
    }
  }

  Future<bool> saveAvatar(Uint8List? bytes) {
    if (bytes == null) return _storage.remove(StorageKeys.profileAvatar);
    return _storage.writeString(StorageKeys.profileAvatar, base64Encode(bytes));
  }

  // ---- Notifications (daily journal reminder) --------------------------------

  bool loadNotificationsEnabled() =>
      _storage.readString(StorageKeys.notificationsEnabled) == 'true';

  Future<bool> saveNotificationsEnabled(bool value) => _storage.writeString(
    StorageKeys.notificationsEnabled,
    value ? 'true' : 'false',
  );

  /// Minutes after midnight. Default 19:00.
  int loadReminderMinutes() {
    final value = int.tryParse(
      _storage.readString(StorageKeys.reminderMinutes) ?? '',
    );
    return (value != null && value >= 0 && value < 1440) ? value : 19 * 60;
  }

  Future<bool> saveReminderMinutes(int minutes) =>
      _storage.writeString(StorageKeys.reminderMinutes, '$minutes');

  String? loadLastReminderDate() =>
      _storage.readString(StorageKeys.lastReminderDate);

  Future<bool> saveLastReminderDate(String date) =>
      _storage.writeString(StorageKeys.lastReminderDate, date);
}
