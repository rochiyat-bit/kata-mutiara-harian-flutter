import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'app.dart';
import 'data/datasources/local/hive_service.dart';
import 'data/datasources/local/shared_prefs_service.dart';
import 'injection.dart';
import 'services/fcm_service.dart';
import 'services/notification_service.dart';

// Background message handler must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('Handling background message: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize timezone for notifications
  tz.initializeTimeZones();

  // Initialize Firebase
  try {
    await Firebase.initializeApp();
    debugPrint('Firebase initialized successfully');

    // Set background message handler
    FirebaseMessaging.onBackgroundMessage(
      _firebaseMessagingBackgroundHandler,
    );
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  // Initialize dependency injection
  await configureDependencies();

  // Initialize local storage
  try {
    await getIt<HiveService>().initialize();
    await getIt<SharedPrefsService>().initialize();
    debugPrint('Local storage initialized');
  } catch (e) {
    debugPrint('Local storage initialization error: $e');
  }

  // Initialize notifications
  try {
    await getIt<NotificationService>().initialize(
      onNotificationTap: (payload) {
        debugPrint('Notification tapped with payload: $payload');
        // Handle notification tap
      },
    );

    await getIt<NotificationService>().requestPermissions();
    debugPrint('Notification service initialized');
  } catch (e) {
    debugPrint('Notification service error: $e');
  }

  // Initialize FCM
  try {
    await getIt<FCMService>().initialize();
    debugPrint('FCM service initialized');
  } catch (e) {
    debugPrint('FCM service error: $e');
  }

  // Set up error handling
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter Error: ${details.exception}');
    debugPrint('Stack trace: ${details.stack}');
  };

  // Run app
  runApp(const MyApp());
}
