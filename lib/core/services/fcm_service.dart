import 'package:flutter/foundation.dart';
import '../router/app_router.dart';

// Firebase imports — only used when Firebase is available
// ignore: depend_on_referenced_packages
import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_messaging/firebase_messaging.dart';

@pragma('vm:entry-point')
Future<void> _bgHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class FcmService {
  static bool _initialized = false;

  static Future<void> init() async {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(_bgHandler);
      _initialized = true;
    } catch (e) {
      // Firebase not configured yet (missing google-services.json)
      // App continues to work normally without push notifications
      debugPrint('FCM not available: $e');
    }
  }

  static void setupListeners() {
    if (!_initialized) return;
    FirebaseMessaging.onMessage.listen((m) => _navigate(m.data));
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _navigate(m.data));
    FirebaseMessaging.instance.getInitialMessage().then((m) {
      if (m != null) _navigate(m.data);
    });
  }

  static void _navigate(Map<String, dynamic> data) {
    final screen = data['screen'] as String?;
    switch (screen) {
      case 'checkin': appRouter.go('/checkin');
      case 'premium': appRouter.go('/premium');
    }
  }
}
