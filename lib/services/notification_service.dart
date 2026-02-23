import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  // Android channel constants
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'weather_updates', // id
    'Weather Updates', // name
    description: 'Notifications for current weather changes',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      // If you want to handle taps:
      onDidReceiveNotificationResponse: (resp) {
        // Handle when user taps the notification
        if (kDebugMode) {
          print('Notification tapped: ${resp.payload}');
        }
      },
    );

    // 2) Create Android channel
    if (Platform.isAndroid) {
      final androidPlugin = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(_channel);

      // Android 13+ (Tiramisu) requires runtime permission for notifications
      // Request if not granted
      final granted = await androidPlugin?.areNotificationsEnabled() ?? false;
      if (!granted) {
        await androidPlugin?.requestNotificationsPermission();
      }
    }

    // 3) Request iOS permissions at runtime
    if (Platform.isIOS || Platform.isMacOS) {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }

    _initialized = true;
  }

  Future<void> show({
    required String title,
    required String body,
    String? payload,
  }) async {
    // Ensure init
    await init();

    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: const DefaultStyleInformation(true, true),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _flutterLocalNotificationsPlugin.show(
      // Use a random-ish id or a fixed id to overwrite; here we timestamp for multiple notifications
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: payload,
    );
  }
}
