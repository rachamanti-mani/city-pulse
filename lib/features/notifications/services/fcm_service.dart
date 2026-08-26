import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:city_pulse/services/user_service.dart';
class FCMService {
  FCMService._();

  static final FCMService instance = FCMService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // Request notification permission
    NotificationSettings settings =
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint(
      "Notification Permission: ${settings.authorizationStatus}",
    );

    // Get FCM Token
    final token = await _messaging.getToken();

    if (token != null) {
      debugPrint("=================================");
      debugPrint("FCM TOKEN:");
      debugPrint(token);
      debugPrint("=================================");

      await UserService.instance.updateFCMToken(token);
    }

    // Listen when app is open
    FirebaseMessaging.onMessage.listen((message) {
      debugPrint("Foreground Notification");
      debugPrint(message.notification?.title);
      debugPrint(message.notification?.body);
    });

    // User tapped notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint("Notification Opened");
    });
    // Token refresh
    _messaging.onTokenRefresh.listen((newToken) async {
      debugPrint("=================================");
      debugPrint("NEW FCM TOKEN:");
      debugPrint(newToken);
      debugPrint("=================================");

      await UserService.instance.updateFCMToken(newToken);
    });
  }
}