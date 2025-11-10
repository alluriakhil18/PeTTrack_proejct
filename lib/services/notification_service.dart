import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Top-level function to handle background messages
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    print('🔔 Background message received: ${message.messageId}');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
    print('Data: ${message.data}');
  }
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  String? _fcmToken;

  String? get fcmToken => _fcmToken;

  /// Initialize Firebase Cloud Messaging
  Future<void> initialize() async {
    try {
      // Request notification permissions
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ User granted notification permission');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        print('⚠️ User granted provisional notification permission');
      } else {
        print('❌ User declined or has not accepted notification permission');
        return;
      }

      // Get the FCM token
      _fcmToken = await _messaging.getToken();
      if (_fcmToken != null) {
        print('✅ FCM Token obtained: ${_fcmToken!.substring(0, 20)}...');
        await _saveFCMTokenLocally(_fcmToken!);
      } else {
        print('❌ Failed to get FCM token');
      }

      // Listen for token refresh
      _messaging.onTokenRefresh.listen((newToken) {
        print('🔄 FCM Token refreshed');
        _fcmToken = newToken;
        _saveFCMTokenLocally(newToken);
        _updateFCMTokenOnServer(newToken);
      });

      // Set up foreground message handler
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Set up background message handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      // Handle notification when app is opened from terminated state
      FirebaseMessaging.instance.getInitialMessage().then((message) {
        if (message != null) {
          _handleNotificationTap(message);
        }
      });

      // Handle notification when app is in background and user taps on it
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      print('✅ Notification service initialized successfully');
    } catch (e) {
      print('❌ Error initializing notification service: $e');
    }
  }

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    if (kDebugMode) {
      print('🔔 Foreground message received');
      print('Title: ${message.notification?.title}');
      print('Body: ${message.notification?.body}');
      print('Data: ${message.data}');
    }

    // Save notification data locally
    _saveNotificationLocally(message);

    // You can show a local notification here or update UI
    // For now, we'll just log it
  }

  /// Handle notification tap
  void _handleNotificationTap(RemoteMessage message) {
    if (kDebugMode) {
      print('👆 Notification tapped');
      print('Data: ${message.data}');
    }

    // Navigate to appropriate screen based on notification type
    final String? notificationType = message.data['type'];

    switch (notificationType) {
      case 'pet_found':
        final String? reportId = message.data['reportId'];
        final String? petId = message.data['petId'];
        if (kDebugMode) {
          print('Navigate to found pet report: $reportId for pet: $petId');
        }
        // TODO: Navigate to report details screen
        break;
      case 'report_received':
        if (kDebugMode) {
          print('Report received confirmation');
        }
        // TODO: Show success message or navigate to reports screen
        break;
      case 'report_status_update':
        if (kDebugMode) {
          print('Report status updated');
        }
        // TODO: Navigate to report details
        break;
      default:
        if (kDebugMode) {
          print('Unknown notification type: $notificationType');
        }
    }
  }

  /// Save FCM token locally
  Future<void> _saveFCMTokenLocally(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcm_token', token);
      if (kDebugMode) {
        print('💾 FCM token saved locally');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error saving FCM token locally: $e');
      }
    }
  }

  /// Get locally saved FCM token
  Future<String?> getLocalFCMToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('fcm_token');
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting local FCM token: $e');
      }
      return null;
    }
  }

  /// Update FCM token on server
  Future<bool> _updateFCMTokenOnServer(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');

      if (userId == null) {
        if (kDebugMode) {
          print('⚠️ User ID not found, cannot update FCM token on server');
        }
        return false;
      }

      return await updateFCMTokenForUser(userId, token);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error updating FCM token on server: $e');
      }
      return false;
    }
  }

  /// Update FCM token for a specific user
  Future<bool> updateFCMTokenForUser(String userId, String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('base_url') ?? 'http://10.0.2.2:3000';

      final url = Uri.parse('$baseUrl/api/users/$userId/update-fcm-token');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'fcmToken': token,
        }),
      );

      if (response.statusCode == 200) {
        if (kDebugMode) {
          print('✅ FCM token updated on server for user: $userId');
        }
        return true;
      } else {
        if (kDebugMode) {
          print(
              '❌ Failed to update FCM token on server: ${response.statusCode}');
          print('Response: ${response.body}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error updating FCM token on server: $e');
      }
      return false;
    }
  }

  /// Subscribe to a topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      if (kDebugMode) {
        print('✅ Subscribed to topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error subscribing to topic: $e');
      }
    }
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      if (kDebugMode) {
        print('✅ Unsubscribed from topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error unsubscribing from topic: $e');
      }
    }
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    final settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  /// Save notification data locally for history
  Future<void> _saveNotificationLocally(RemoteMessage message) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Get existing notifications
      final String? notificationsJson = prefs.getString('local_notifications');
      List<Map<String, dynamic>> notifications = [];

      if (notificationsJson != null) {
        notifications =
            List<Map<String, dynamic>>.from(json.decode(notificationsJson));
      }

      // Add new notification
      notifications.insert(0, {
        'id': message.messageId,
        'title': message.notification?.title ?? '',
        'body': message.notification?.body ?? '',
        'data': message.data,
        'timestamp': DateTime.now().toIso8601String(),
        'isRead': false,
      });

      // Keep only last 100 notifications
      if (notifications.length > 100) {
        notifications = notifications.sublist(0, 100);
      }

      // Save back to prefs
      await prefs.setString('local_notifications', json.encode(notifications));

      if (kDebugMode) {
        print('💾 Notification saved locally');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error saving notification locally: $e');
      }
    }
  }
}
