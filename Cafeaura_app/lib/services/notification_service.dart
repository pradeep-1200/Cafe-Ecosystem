import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();

  /// Initialize notification service
  static Future<void> initialize() async {
    // Request permissions
    await _requestPermissions();
    
    // Setup local notifications
    await _setupLocalNotifications();
    
    // Setup FCM
    await _setupFCM();
  }

  static Future<void> _requestPermissions() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
  }

  static Future<void> _setupLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: DarwinInitializationSettings(),
    );

    await _localNotifications.initialize(settings);

    // Create notification channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'cafe_notifications',
      'Cafe Notifications',
      description: 'Notifications from your cafe',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static Future<void> _setupFCM() async {
    // Get token and store
    String? token = await _messaging.getToken();
    if (token != null) {
      await _storeToken(token);
    }

    // Listen for token updates
    _messaging.onTokenRefresh.listen(_storeToken);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showNotification(message);
    });

    // Handle background/terminated app messages
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationTap(message);
    });

    // Handle app opened from terminated state
    RemoteMessage? initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  static Future<void> _storeToken(String token) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('user_id');
      
      if (userId == null) {
        userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
        await prefs.setString('user_id', userId);
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .set({
        'fcm_token': token,
        'user_id': userId,
        'last_updated': FieldValue.serverTimestamp(),
        'is_active': true,
      }, SetOptions(merge: true));

      print('✅ Token stored for user: $userId');
    } catch (e) {
      print('❌ Error storing token: $e');
    }
  }

  static Future<void> _showNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'cafe_notifications',
      'Cafe Notifications',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      message.messageId.hashCode,
      message.notification?.title ?? 'Cafe Update',
      message.notification?.body ?? 'New message from the cafe',
      details,
      payload: message.data['type'],
    );
  }

  static void _handleNotificationTap(RemoteMessage message) {
    print('Notification tapped: ${message.data}');
    // Add your navigation logic here
  }
}
