import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Thin wrapper around the browser's Notification API (no extra package).
@JS('Notification')
extension type _BrowserNotification._(JSObject _) implements JSObject {
  external factory _BrowserNotification(
    String title, [
    _NotificationOptions options,
  ]);

  external static String get permission;

  external static JSPromise<JSString> requestPermission();
}

@JS()
@anonymous
extension type _NotificationOptions._(JSObject _) implements JSObject {
  external factory _NotificationOptions({String? body, String? tag});
}

class BrowserNotifications {
  const BrowserNotifications._();

  static bool get isSupported => globalContext.has('Notification');

  /// 'granted' | 'denied' | 'default' | 'unsupported'
  static String get permission {
    if (!isSupported) return 'unsupported';
    try {
      return _BrowserNotification.permission;
    } catch (_) {
      return 'unsupported';
    }
  }

  /// Shows the browser's permission prompt (if still undecided).
  static Future<String> requestPermission() async {
    if (!isSupported) return 'unsupported';
    try {
      final result = await _BrowserNotification.requestPermission().toDart;
      return result.toDart;
    } catch (_) {
      return 'denied';
    }
  }

  static void show(String title, String body) {
    if (permission != 'granted') return;
    try {
      _BrowserNotification(
        title,
        _NotificationOptions(body: body, tag: 'brewlog'),
      );
    } catch (_) {
      // Some mobile browsers only allow notifications through a service worker.
    }
  }
}
