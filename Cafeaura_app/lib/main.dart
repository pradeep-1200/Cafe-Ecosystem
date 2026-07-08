import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/auth/controllers/auth_controller.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/home/controllers/home_controller.dart';
import 'features/navigation/controllers/navigation_controller.dart';
import 'features/streak/controllers/streak_controller.dart';
import 'screens/main_screen.dart';
import 'core/constants/app_colors.dart';
import 'firebase_options.dart';

// Global notification plugin instance
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = 
    FlutterLocalNotificationsPlugin();

// Background message handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('📱 Background notification received: ${message.messageId}');
  print('📱 Title: ${message.notification?.title}');
  print('📱 Body: ${message.notification?.body}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Set background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize local notifications
  await _initializeLocalNotifications();

  // Initialize FCM
  await _initializeFCM();

  runApp(const MyApp());
}

Future<void> _initializeLocalNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: DarwinInitializationSettings(),
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      print('📱 Notification tapped: ${response.payload}');
      // Handle notification tap navigation here
      _handleNotificationTap(response.payload);
    },
  );

  // Create high importance notification channel for Android
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important cafe notifications.',
    importance: Importance.high,
    enableVibration: true,
    playSound: true,
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  print('✅ Local notifications initialized');
}

Future<void> _initializeFCM() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // Request notification permissions
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
    provisional: false,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    print('✅ User granted notification permission');

    // Get FCM token
    String? token = await messaging.getToken();
    if (token != null) {
      print('📱 FCM Token: $token');
      await _storeTokenInFirestore(token);
    }

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📱 Foreground notification received');
      print('📱 Title: ${message.notification?.title}');
      print('📱 Body: ${message.notification?.body}');
      print('📱 Data: ${message.data}');
      
      // Show local notification when app is in foreground
      _showLocalNotification(message);
    });

    // Handle notification when app is opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('📱 App opened from notification');
      print('📱 Message data: ${message.data}');
      _handleMessageOpened(message);
    });

    // Handle notification when app is completely closed and opened from notification
    RemoteMessage? initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      print('📱 App opened from terminated state via notification');
      _handleMessageOpened(initialMessage);
    }

    // Listen for token refresh
    messaging.onTokenRefresh.listen((String newToken) {
      print('📱 FCM Token refreshed: $newToken');
      _storeTokenInFirestore(newToken);
    });

  } else {
    print('❌ User declined notification permissions');
  }
}

Future<void> _storeTokenInFirestore(String token) async {
  try {
    // Get user ID from SharedPreferences or generate unique device ID
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');
    
    // If no user ID, create a unique device identifier
    if (userId == null) {
      userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
      await prefs.setString('user_id', userId);
    }

    // Store token in Firestore users collection
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .set({
      'fcm_token': token,
      'user_id': userId,
      'device_type': 'mobile',
      'platform': 'android', // or detect platform
      'app_name': 'cafeaura_user',
      'created_at': FieldValue.serverTimestamp(),
      'last_updated': FieldValue.serverTimestamp(),
      'app_version': '1.0.0',
      'is_active': true,
    }, SetOptions(merge: true));

    print('✅ FCM token stored in Firestore for user: $userId');
  } catch (e) {
    print('❌ Error storing FCM token: $e');
  }
}

Future<void> _showLocalNotification(RemoteMessage message) async {
  const AndroidNotificationDetails androidNotificationDetails =
      AndroidNotificationDetails(
    'high_importance_channel',
    'High Importance Notifications',
    channelDescription: 'Important notifications from the cafe',
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
    color: Color(0xFFFF6B35), // Use your app's primary color
    playSound: true,
    enableVibration: true,
    autoCancel: true,
  );

  const NotificationDetails notificationDetails = NotificationDetails(
    android: androidNotificationDetails,
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );

  await flutterLocalNotificationsPlugin.show(
    message.messageId.hashCode,
    message.notification?.title ?? 'Cafe Notification',
    message.notification?.body ?? 'You have a new message from CafeAura',
    notificationDetails,
    payload: message.data['type'] ?? 'broadcast',
  );

  print('📱 Local notification shown');
}

void _handleNotificationTap(String? payload) {
  print('📱 Handling notification tap with payload: $payload');
  
  if (payload == 'broadcast') {
    // Navigate to announcements or home screen
    // You can add navigation logic here
    print('🔔 Opening broadcast message');
  }
}

void _handleMessageOpened(RemoteMessage message) {
  print('📱 Handling opened message: ${message.data}');
  
  final messageType = message.data['type'] ?? 'broadcast';
  final title = message.data['title'] ?? message.notification?.title;
  final body = message.data['message'] ?? message.notification?.body;
  
  // You can navigate to specific screens based on message type
  if (messageType == 'broadcast') {
    print('🔔 Opening broadcast: $title');
    // Add your navigation logic here
    // Navigator.pushNamed(context, '/announcements');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthController()),
        ChangeNotifierProvider(create: (context) => HomeController()),
        ChangeNotifierProvider(create: (context) => NavigationController()),
        ChangeNotifierProvider(create: (context) => StreakController()),
      ],
      child: MaterialApp(
        title: 'CafeAura',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthController>(
      builder: (context, authController, child) {
        if (authController.isLoading) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Initializing notifications...'),
                ],
              ),
            ),
          );
        }

        if (authController.isLoggedIn) {
          return const MainScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
