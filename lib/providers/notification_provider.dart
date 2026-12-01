import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/browser_notifications.dart';
import '../repositories/settings_repository.dart';
import 'journal_provider.dart';

/// Daily "log your coffee" reminder shown as a real browser notification.
///
/// Honest limitation: a web page can only show it while BREWLOG is open in a
/// browser tab (there is no push server). If the app is opened after the
/// reminder time, the reminder appears once at that moment.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider(this._repo, this._journal)
    : _enabled = _repo.loadNotificationsEnabled(),
      _minutes = _repo.loadReminderMinutes();

  final SettingsRepository _repo;
  final JournalProvider _journal;

  bool _enabled;
  int _minutes;
  Timer? _timer;

  bool get supported => BrowserNotifications.isSupported;
  bool get enabled => _enabled && supported;

  /// Minutes after midnight.
  int get reminderMinutes => _minutes;

  static String formatMinutes(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get reminderLabel => formatMinutes(_minutes);

  /// Call once at startup.
  void start() {
    // The user may have blocked notifications since last time.
    if (_enabled && BrowserNotifications.permission != 'granted') {
      _enabled = false;
      _repo.saveNotificationsEnabled(false);
    }
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    _timer = null;
    if (!_enabled) return;
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _tick());
    _tick();
  }

  /// Returns an error message to show the user, or null on success.
  Future<String?> setEnabled(bool value) async {
    if (!value) {
      _enabled = false;
      _timer?.cancel();
      _timer = null;
      notifyListeners();
      await _repo.saveNotificationsEnabled(false);
      return null;
    }

    if (!supported) return 'This browser does not support notifications.';
    final permission = await BrowserNotifications.requestPermission();
    if (permission != 'granted') {
      return 'Notifications are blocked. Allow them for this site in your '
          'browser settings, then try again.';
    }

    _enabled = true;
    await _repo.saveNotificationsEnabled(true);
    await _repo.saveLastReminderDate('');
    notifyListeners();
    _restartTimer();
    BrowserNotifications.show(
      'Notifications are on',
      'We will remind you at $reminderLabel to log your coffee while BREWLOG is open.',
    );
    return null;
  }

  Future<void> setReminderMinutes(int minutes) async {
    if (minutes == _minutes) return;
    _minutes = minutes;
    notifyListeners();
    await _repo.saveReminderMinutes(minutes);
    await _repo.saveLastReminderDate(''); // allow it to fire again today
    _tick();
  }

  void _tick() {
    if (!_enabled) return;
    final now = DateTime.now();
    if (now.hour * 60 + now.minute < _minutes) return;

    final today = '${now.year}-${now.month}-${now.day}';
    if (_repo.loadLastReminderDate() == today) return;
    // Remember first, so the reminder can never fire twice on the same day.
    _repo.saveLastReminderDate(today);

    final loggedToday = _journal.entries.any(
      (e) =>
          e.date.year == now.year &&
          e.date.month == now.month &&
          e.date.day == now.day,
    );
    if (loggedToday) return;

    BrowserNotifications.show(
      'Your coffee journal is waiting',
      "Log today's cup before the day ends.",
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
