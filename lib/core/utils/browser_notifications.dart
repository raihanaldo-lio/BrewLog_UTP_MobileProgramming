// Browser notifications are only available on the web build. On other
// platforms (e.g. unit tests on the Dart VM) a no-op stub is used.
export 'browser_notifications_stub.dart'
    if (dart.library.js_interop) 'browser_notifications_web.dart';
