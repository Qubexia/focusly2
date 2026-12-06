import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app/app.dart';
import 'core/config/platform_config.dart';
import 'core/config/platform_config_service.dart';
import 'core/constants/api_endpoints.dart';
import 'core/network/api_connectivity.dart';
import 'core/services/notification_service.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint('API_BASE_URL resolved to: ${ApiEndpoints.baseUrl}');

  // Everything here runs while the native launch screen is up, so keep it
  // short: network calls run in parallel with Firebase and are capped, and
  // the notification prompt waits until the app is on screen.
  await Future.wait([
    _loadPlatformConfig(),
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
  ]);

  // Initialize Notifications
  final notificationService = NotificationService();
  await notificationService.init();
  notificationService.onTokenRefresh().listen((token) async {
    try {
      await AuthRemoteDataSource().updateFcmToken(fcmToken: token);
    } catch (_) {
      // Ignore until the user is authenticated
    }
  });

  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // System UI overlay
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  runApp(const ZakerlyApp());

  // Ask after the first frame, over the app's own splash.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    notificationService.requestPermissions();
  });
}

Future<void> _loadPlatformConfig() async {
  try {
    await Future.wait([
      ApiConnectivity.pingBackend(timeout: const Duration(seconds: 3)),
      PlatformConfigService().fetch(),
    ]).timeout(const Duration(seconds: 4));
    debugPrint('Platform config loaded (maintenance=${PlatformConfig.current.maintenanceMode})');
  } catch (e) {
    debugPrint('Platform config fetch failed, using defaults: $e');
  }
}
