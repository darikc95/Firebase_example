import 'dart:developer';

void logNotificationReceived(Map<String, dynamic> payload) {
  log('Notification received: $payload');
}

void logNotificationOpened(Map<String, dynamic> payload) {
  log('Notification opened: $payload');
}
