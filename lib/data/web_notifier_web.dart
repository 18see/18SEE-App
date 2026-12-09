import 'dart:js_interop';

@JS('Notification')
extension type _JsNotification._(JSObject _) implements JSObject {
  external factory _JsNotification(String title, _JsNotificationOptions options);
  external static String get permission;
  external static JSPromise<JSString> requestPermission();
}

extension type _JsNotificationOptions._(JSObject _) implements JSObject {
  external factory _JsNotificationOptions({String body, String icon, String tag});
}

@JS('window')
external JSObject get _window;

@JS('Reflect.has')
external bool _reflectHas(JSObject target, String property);

bool get webNotificationsSupported {
  try {
    return _reflectHas(_window, 'Notification');
  } catch (_) {
    return false;
  }
}

String get webNotificationPermission {
  if (!webNotificationsSupported) return 'unsupported';
  try {
    return _JsNotification.permission;
  } catch (_) {
    return 'unsupported';
  }
}

Future<String> requestWebNotificationPermission() async {
  if (!webNotificationsSupported) return 'unsupported';
  try {
    final result = await _JsNotification.requestPermission().toDart;
    return result.toDart;
  } catch (_) {
    return webNotificationPermission;
  }
}

void showWebNotification({required String title, required String body}) {
  if (webNotificationPermission != 'granted') return;
  try {
    _JsNotification(
      title,
      _JsNotificationOptions(
        body: body,
        icon: 'icons/Icon-192.png',
        tag: 'see-${title.hashCode}',
      ),
    );
  } catch (_) {
    // Ignore browser notification errors (e.g., iOS non-standalone restrictions).
  }
}
