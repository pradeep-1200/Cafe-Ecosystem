// lib/main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/dashboard/dashboard_controller.dart';
import 'providers/cafe_provider.dart';
import 'providers/order_provider.dart';
import 'providers/notification_provider.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const CafeAdminApp());
}

class CafeAdminApp extends StatelessWidget {
  const CafeAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DashboardController()),
        // Call loadItems and loadOffers in constructor
        ChangeNotifierProvider(create: (_) {
          final provider = CafeProvider();
          provider.loadItems();
          provider.loadOffers();
          return provider;
        }),
        ChangeNotifierProvider(create: (_) {
          final provider = OrderProvider();
          provider.loadOrders();
          provider.loadDashboardStats();
          return provider;
        }),
        ChangeNotifierProvider(create: (_) => NotificationProvider()..startListening()),
      ],
      child: MaterialApp(
        title: 'Cafe Admin Dashboard',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: const SplashScreen(), // Changed to SplashScreen
      ),
    );
  }
}
