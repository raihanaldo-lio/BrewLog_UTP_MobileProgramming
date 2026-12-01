/// No-op implementation for platforms without the browser Notification API.
class BrowserNotifications {
  const BrowserNotifications._();

  static bool get isSupported => false;

  /// 'granted' | 'denied' | 'default' | 'unsupported'
  static String get permission => 'unsupported';

  static Future<String> requestPermission() async => 'unsupported';

  static void show(String title, String body) {}
}
