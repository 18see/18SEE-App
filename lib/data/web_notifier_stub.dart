bool get webNotificationsSupported => false;

String get webNotificationPermission => 'unsupported';

Future<String> requestWebNotificationPermission() async => 'unsupported';

void showWebNotification({required String title, required String body}) {}
