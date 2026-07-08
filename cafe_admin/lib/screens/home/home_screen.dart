// lib/screens/home/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_colors.dart';
import 'widgets/home_app_bar.dart';
import 'widgets/home_welcome_card.dart';
import 'widgets/home_stats_grid.dart';
import 'widgets/home_orders.dart';
import '../../services/firebase_service.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // NEW: Stream subscription for real-time stats updates
  StreamSubscription<Map<String, dynamic>>? _statsSubscription;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeRealTimeStats();
    
    // Load dashboard stats when home screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().loadDashboardStats();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _statsSubscription?.cancel(); // Cancel the stream subscription
    super.dispose();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
    _fadeController.forward();
  }

  /// NEW: Initialize real-time stats updates
  void _initializeRealTimeStats() {
    print('🔄 Setting up real-time stats updates...');
    _statsSubscription = FirebaseService.getDashboardStatsStream().listen(
      (stats) {
        print('📊 Real-time stats update received: $stats');
        if (mounted) {
          context.read<OrderProvider>().updateDashboardStats(stats);
        }
      },
      onError: (error) {
        print('❌ Error in stats stream: $error');
      },
    );
  }

  Future<void> _handleRefresh() async {
    await context.read<OrderProvider>().loadDashboardStats();
    context.read<OrderProvider>().loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: AppColors.primaryOrange,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  // App Bar is now inside the scroll view - scrollable!
                  HomeAppBar(),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 16),
                        HomeWelcomeCard(),
                        SizedBox(height: 20),
                        HomeStatsGrid(),
                        SizedBox(height: 20),
                        HomeOrders(),
                        SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
