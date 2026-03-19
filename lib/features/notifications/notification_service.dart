import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'notification_logger.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  bool get _supportsPushNotifications =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    if (_isInitialized) {
      return;
    }
    if (!_supportsPushNotifications) {
      _isInitialized = true;
      return;
    }
    // Запрос разрешения на уведомления
    await _firebaseMessaging.requestPermission();
    // Инициализация локальных уведомлений
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
    );
    await _flutterLocalNotificationsPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (response) async {
        final payload = response.payload;
        if (payload != null) {
          navigatorKey.currentState?.pushNamed(
            '/notification_details',
            arguments: {'payload': payload},
          );
        }
      },
    );
    // Обработка foreground
    FirebaseMessaging.onMessage.listen(_onMessageHandler);
    // Обработка нажатия на уведомление
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedAppHandler);
    _isInitialized = true;
  }

  Future<void> _onMessageHandler(RemoteMessage message) async {
    // Локальный показ уведомления
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;
    if (notification != null && android != null) {
      await _flutterLocalNotificationsPlugin.show(
        id: notification.hashCode,
        title: notification.title,
        body: notification.body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'default_channel',
            'Основной канал',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        payload: message.data['payload'],
      );
    }
    logNotificationReceived(message.data);
  }

  Future<void> _onMessageOpenedAppHandler(RemoteMessage message) async {
    final payload = message.data;
    navigatorKey.currentState?.pushNamed(
      '/notification_details',
      arguments: payload,
    );
    logNotificationOpened(payload);
  }

  Future<String?> getDeviceToken() async {
    if (!_supportsPushNotifications) {
      return null;
    }
    return await _firebaseMessaging.getToken();
  }

  Future<void> sendTestNotification() async {
    await _flutterLocalNotificationsPlugin.show(
      id: 0,
      title: 'Тестовое уведомление',
      body: 'Это тестовое уведомление',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'default_channel',
          'Основной канал',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      payload: '{"id": "test123", "message": "Hello from test!"}',
    );
  }

  // Глобальный navigatorKey для навигации из NotificationService
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
}
