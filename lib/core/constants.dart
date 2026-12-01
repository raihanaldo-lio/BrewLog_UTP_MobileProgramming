/// Layout breakpoints (logical pixels).
class Breakpoints {
  const Breakpoints._();

  static const double mobile = 600;
  static const double tablet = 1024;
  static const double maxContent = 1180;
}

/// Keys used for local persistence (browser localStorage on Flutter Web).
/// SharedPreferences prefixes them with `flutter.` automatically.
class StorageKeys {
  const StorageKeys._();

  static const String journal = 'brewlog.journal.v1';
  static const String favorites = 'brewlog.favorites.v1';
  static const String themeMode = 'brewlog.theme_mode.v1';
  static const String profileName = 'brewlog.profile_name.v1';
  static const String profileAvatar = 'brewlog.profile_avatar.v1';
  static const String account = 'brewlog.account.v1';
  static const String session = 'brewlog.session.v1';
  static const String notificationsEnabled = 'brewlog.notifications.v1';
  static const String reminderMinutes = 'brewlog.reminder_minutes.v1';
  static const String lastReminderDate = 'brewlog.last_reminder.v1';
}

/// Where the coffee data comes from.
///
/// 1. BREWLOG dataset: a hand-curated `coffee.json` in the author's GitHub
///    repository (`{ "hot": [...], "iced": [...] }`). raw.githubusercontent.com
///    sends `access-control-allow-origin: *`, so browsers may read it.
/// 2. Public API: https://api.sampleapis.com/coffee (`/hot`, `/iced`), used
///    only when the dataset cannot be loaded.
/// 3. Bundled sample data, used only when both are unreachable.
///
/// Override at run time without touching the code:
///   flutter run -d chrome --dart-define=COFFEE_DATASET_URL=https://host/coffee.json
class ApiConfig {
  const ApiConfig._();

  static const String datasetUrl = String.fromEnvironment(
    'COFFEE_DATASET_URL',
    defaultValue: 'https://raw.githubusercontent.com/raihanaldo-lio/brewlog-data/main/coffee.json',
  );

  static const String baseUrl = String.fromEnvironment(
    'COFFEE_API_BASE',
    defaultValue: 'https://api.sampleapis.com/coffee',
  );

  static const Duration timeout = Duration(seconds: 12);
}

class AppInfo {
  const AppInfo._();

  static const String name = 'BREWLOG';
  static const String version = '1.0.0';
  static const String defaultProfileName = 'Coffee Lover';
}
