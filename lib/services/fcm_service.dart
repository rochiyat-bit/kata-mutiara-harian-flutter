import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../core/constants/storage_keys.dart';
import '../data/datasources/local/shared_prefs_service.dart';
import '../domain/repositories/quote_repository.dart';
import '../domain/usecases/register_fcm_token.dart';
import 'navigation_service.dart';
import 'notification_service.dart';

// Top-level function for background message handler
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handle background messages
  debugPrint('Handling background message: ${message.messageId}');
}

@lazySingleton
class FCMService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final NotificationService notificationService;
  final NavigationService navigationService;
  final SharedPrefsService sharedPrefsService;
  final RegisterFCMToken registerFCMToken;

  FCMService({
    required this.notificationService,
    required this.navigationService,
    required this.sharedPrefsService,
    required this.registerFCMToken,
  });

  Future<void> initialize() async {
    // Request permission
    await requestPermission();

    // Get FCM token
    final token = await getToken();

    if (token != null) {
      await _saveToken(token);
      await _registerTokenToBackend(token);
    }

    // Listen to token refresh
    _firebaseMessaging.onTokenRefresh.listen((newToken) async {
      await _saveToken(newToken);
      await _registerTokenToBackend(newToken);
    });

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification tap when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Check if app was opened from a notification
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  Future<void> requestPermission() async {
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint('FCM Permission Status: ${settings.authorizationStatus}');
  }

  Future<String?> getToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }

  Future<void> _saveToken(String token) async {
    await sharedPrefsService.setString(StorageKeys.fcmToken, token);
    debugPrint('FCM Token saved: $token');
  }

  Future<void> _registerTokenToBackend(String token) async {
    try {
      final deviceId = await _getDeviceId();
      await registerFCMToken(
        FCMParams(token: token, deviceId: deviceId),
      );
      debugPrint('FCM Token registered to backend');
    } catch (e) {
      debugPrint('Error registering FCM token: $e');
    }
  }

  Future<String> _getDeviceId() async {
    String? deviceId =
        await sharedPrefsService.getString(StorageKeys.deviceId);

    if (deviceId == null) {
      final deviceInfo = DeviceInfoPlugin();

      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceId = androidInfo.id;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceId = iosInfo.identifierForVendor ?? 'unknown-ios';
      } else {
        deviceId = 'unknown-device';
      }

      await sharedPrefsService.setString(StorageKeys.deviceId, deviceId);
    }

    return deviceId;
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint('Foreground message: ${message.messageId}');

    final notification = message.notification;
    final data = message.data;

    if (notification != null) {
      // Show local notification
      await notificationService.showNotification(
        id: notification.hashCode,
        title: notification.title ?? 'Kata Mutiara',
        body: notification.body ?? '',
        payload: data['quote_id'],
      );
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    debugPrint('Notification tapped: ${message.messageId}');

    final data = message.data;
    final quoteId = data['quote_id'];
    final action = data['action'];

    if (action == 'open_quote' && quoteId != null) {
      // Navigate to quote detail
      navigationService.navigateTo('/quote_detail', arguments: quoteId);
    } else {
      // Navigate to home
      navigationService.navigateToAndRemoveUntil('/home');
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      debugPrint('Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Error subscribing to topic: $e');
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      debugPrint('Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('Error unsubscribing from topic: $e');
    }
  }

  Future<void> deleteToken() async {
    try {
      await _firebaseMessaging.deleteToken();
      await sharedPrefsService.remove(StorageKeys.fcmToken);
      debugPrint('FCM Token deleted');
    } catch (e) {
      debugPrint('Error deleting FCM token: $e');
    }
  }
}
