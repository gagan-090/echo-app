import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'api_client.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final ApiClient _api = ApiClient();

  Future<void> init({void Function(String convId)? onNotificationTap}) async {
    // Request permission
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('✅ User granted notification permission');
      
      // Get the token
      String? token = await _fcm.getToken();
      if (token != null) {
        debugPrint('📱 FCM Token: $token');
        await _registerTokenWithBackend(token);
      }

      // Listen to token refresh
      _fcm.onTokenRefresh.listen(_registerTokenWithBackend);

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('🔔 Received foreground message: ${message.notification?.title}');
        debugPrint('📨 Message data: ${message.data}');
        // The notification will be displayed automatically by FCM
      });

      // Handle background/terminated interactions
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('🔔 Notification tapped (background): ${message.data}');
        _handleMessage(message, onNotificationTap);
      });
      
      // Handle notification that opened the app from terminated state
      RemoteMessage? initialMessage = await _fcm.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('🔔 Notification tapped (terminated): ${initialMessage.data}');
        _handleMessage(initialMessage, onNotificationTap);
      }
    } else if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('❌ User denied notification permission');
    } else {
      debugPrint('⚠️ Notification permission not determined');
    }
  }

  void _handleMessage(RemoteMessage message, void Function(String convId)? onNotificationTap) {
    if (message.data.containsKey('conversation_id') && onNotificationTap != null) {
      onNotificationTap(message.data['conversation_id']);
    }
  }

  Future<void> _registerTokenWithBackend(String token) async {
    try {
      await _api.post('/users/me/device-token', body: {'fcmToken': token});
      debugPrint('✅ Registered FCM token with backend');
    } catch (e) {
      debugPrint('❌ Failed to register FCM token: $e');
    }
  }
}
