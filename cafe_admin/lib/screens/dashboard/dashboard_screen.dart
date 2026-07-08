// lib/screens/dashboard/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/order_provider.dart';
import 'dashboard_controller.dart';
import '../home/home_screen.dart';
import '../menu/menu_management_screen.dart';
import '../orders/orders_screen.dart';
import '../qr_scanner/qr_scanner_screen.dart';
import 'widgets/dashboard_bottom_nav.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  late final List<Widget> _screens;
  final Map<int, GlobalKey<NavigatorState>> _navigatorKeys = {
    0: GlobalKey<NavigatorState>(),
    1: GlobalKey<NavigatorState>(),
    2: GlobalKey<NavigatorState>(),
    3: GlobalKey<NavigatorState>(),
  };

  // Keep track of QR scanner screen instance
  QRScannerScreen? _qrScannerScreen;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _screens = [
      Navigator(
        key: _navigatorKeys[0],
        onGenerateRoute: (settings) => MaterialPageRoute(
          builder: (context) => const HomeScreen(),
          settings: settings,
        ),
      ),
      Navigator(
        key: _navigatorKeys[1],
        onGenerateRoute: (settings) => MaterialPageRoute(
          builder: (context) => const MenuManagementScreen(),
          settings: settings,
        ),
      ),
      Navigator(
        key: _navigatorKeys[2],
        onGenerateRoute: (settings) => MaterialPageRoute(
          builder: (context) => const OrdersScreen(),
          settings: settings,
        ),
      ),
      Navigator(
        key: _navigatorKeys[3],
        onGenerateRoute: (settings) => MaterialPageRoute(
          builder: (context) => _getQRScannerScreen(),
          settings: settings,
        ),
      ),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CafeProvider>().loadItems();
      context.read<OrderProvider>().loadOrders();
      context.read<OrderProvider>().loadDashboardStats();
    });
  }

  // Create or reuse QR scanner screen instance
  Widget _getQRScannerScreen() {
    _qrScannerScreen ??= QRScannerScreen(key: const ValueKey('qr_scanner'));
    return _qrScannerScreen!;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Handle app lifecycle for camera cleanup
    if (state == AppLifecycleState.paused) {
      final controller = context.read<DashboardController>();
      if (controller.currentIndex == 3) {
        debugPrint('App paused on scanner tab - ensuring cleanup');
      }
    }
  }

  Future<bool> _onWillPop() async {
    final controller = context.read<DashboardController>();
    final currentTab = controller.currentIndex;

    // First check if current tab's navigator can pop
    if (_navigatorKeys[currentTab]?.currentState?.canPop() ?? false) {
      _navigatorKeys[currentTab]!.currentState!.pop();
      return false;
    }

    // Then check navigation history
    if (controller.canGoBack) {
      controller.goBack();
      return false;
    }

    // Finally, show exit confirmation
    return await _showExitConfirmation();
  }

  Future<bool> _showExitConfirmation() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit App'),
        content: const Text('Are you sure you want to exit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          final shouldExit = await _onWillPop();
          if (shouldExit && mounted) {
            SystemNavigator.pop();
          }
        }
      },
      child: Consumer<DashboardController>(
        builder: (context, controller, child) {
          // Notify QR scanner about tab visibility changes
          if (_qrScannerScreen != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final qrScannerState = (_qrScannerScreen as QRScannerScreen)
                  .createState() as QRScannerScreenState?;
              qrScannerState?.updateTabVisibility(controller.currentIndex == 3);
            });
          }

          return Scaffold(
            body: IndexedStack(
              index: controller.currentIndex,
              children: _screens,
            ),
            bottomNavigationBar: DashboardBottomNav(
              currentIndex: controller.currentIndex,
              onTabSelected: (index) {
                // NEW: Pop to root when clicking home button if already on home tab
                if (index == 0 && controller.currentIndex == 0) {
                  // Pop all routes in home navigator to go back to root
                  _navigatorKeys[0]?.currentState?.popUntil((route) => route.isFirst);
                }
                // NEW: Pop all routes in other navigators when switching tabs
                else if (controller.currentIndex != index) {
                  // Pop to root of the current tab before switching
                  final currentNavigator = _navigatorKeys[controller.currentIndex];
                  if (currentNavigator?.currentState?.canPop() ?? false) {
                    currentNavigator?.currentState?.popUntil((route) => route.isFirst);
                  }
                }

                // Dispose QR scanner when navigating away from it
                if (controller.currentIndex == 3 && index != 3) {
                  _qrScannerScreen = null;
                  // Rebuild the navigator for QR scanner tab
                  _screens[3] = Navigator(
                    key: _navigatorKeys[3],
                    onGenerateRoute: (settings) => MaterialPageRoute(
                      builder: (context) => _getQRScannerScreen(),
                      settings: settings,
                    ),
                  );
                }

                controller.changeTab(index);
              },
            ),
          );
        },
      ),
    );
  }
}
