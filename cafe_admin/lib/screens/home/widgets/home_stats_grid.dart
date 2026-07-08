// lib/screens/home/widgets/home_stats_grid.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/order_provider.dart';
import '../../../providers/cafe_provider.dart';
import '../../../models/cafe_item.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import 'home_stat_card.dart';
import '../../instant_billing/instant_billing_screen.dart';
import '../../revenue/revenue_analysis_screen.dart';
import 'dart:async';
import '../../low_stock/low_stock_screen.dart';
import '../../dashboard/dashboard_controller.dart'; // Add this import

class HomeStatsGrid extends StatefulWidget {
  const HomeStatsGrid({super.key});

  @override
  State<HomeStatsGrid> createState() => _HomeStatsGridState();
}

class _HomeStatsGridState extends State<HomeStatsGrid>
    with SingleTickerProviderStateMixin {
  DateTime? _lastRefresh;
  static const Duration _refreshCooldown = Duration(seconds: 15);
  late AnimationController _refreshAnimationController;
  Timer? _cooldownTimer;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();
    _refreshAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _refreshAnimationController.dispose();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  bool _canRefresh() {
    if (_lastRefresh == null) return true;
    return DateTime.now().difference(_lastRefresh!) >= _refreshCooldown;
  }

  void _startCooldownTimer() {
    if (_lastRefresh == null) return;
    final elapsed = DateTime.now().difference(_lastRefresh!);
    _remainingSeconds = (_refreshCooldown.inSeconds - elapsed.inSeconds).clamp(
      0,
      _refreshCooldown.inSeconds,
    );

    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _remainingSeconds--;
          if (_remainingSeconds <= 0) {
            timer.cancel();
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  // NEW: Method to get refresh state - will be used by Revenue Analysis
  static DateTime? getLastRefreshTime() {
    return _StaticRefreshData._lastRefresh;
  }

  static bool canRefreshNow() {
    if (_StaticRefreshData._lastRefresh == null) return true;
    return DateTime.now().difference(_StaticRefreshData._lastRefresh!) >=
        _refreshCooldown;
  }

  Future<void> _handleRefresh(OrderProvider orderProvider) async {
    if (!_canRefresh()) {
      // Show cooldown message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.timer_outlined, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text('Wait ${_remainingSeconds}s before refreshing again'),
            ],
          ),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    // Start animation
    _refreshAnimationController.repeat();

    try {
      await orderProvider.loadDashboardStats();
      _lastRefresh = DateTime.now();
      _StaticRefreshData._lastRefresh = _lastRefresh; // Update static data
      _startCooldownTimer();

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(
                  Icons.check_circle_outline,
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text('Stats refreshed successfully'),
              ],
            ),
            backgroundColor: AppColors.primaryOrange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      // Stop animation
      _refreshAnimationController.stop();
      _refreshAnimationController.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<OrderProvider, CafeProvider>(
      builder: (context, orderProvider, cafeProvider, child) {
        final stats = orderProvider.dashboardStats;
        final isLoading = orderProvider.isLoading || cafeProvider.isLoading;
        final items = cafeProvider.items;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(context, orderProvider, isLoading),
            const SizedBox(height: 12),
            // First row - Orders and Revenue
            Row(
              children: [
                // TODAY'S ORDERS - NOW CLICKABLE
                Expanded(
                  child: GestureDetector(
                    onTap: () => _navigateToOrdersTab(context),
                    child: HomeStatCard(
                      title: "Today's Orders",
                      value: '${stats['todayOrders'] ?? 0}',
                      icon: Icons.receipt_long_outlined,
                      color: AppColors.info,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _navigateToRevenueAnalysis(context, stats),
                    child: HomeStatCard(
                      title: "Today's Revenue",
                      value: '₹${(stats['todayRevenue'] ?? 0.0).toStringAsFixed(0)}',
                      icon: Icons.monetization_on_outlined,
                      color: AppColors.primaryOrange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Second row - Low Stock and Instant Billing
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      // Navigate to LowStockScreen
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) =>
                              const LowStockScreen(),
                          transitionsBuilder:
                              (context, animation, secondaryAnimation, child) {
                            return SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(1.0, 0.0),
                                end: Offset.zero,
                              ).animate(CurvedAnimation(
                                parent: animation,
                                curve: Curves.easeInOutCubic,
                              )),
                              child: child,
                            );
                          },
                          transitionDuration: const Duration(milliseconds: 300),
                        ),
                      );
                    },
                    child: HomeStatCard(
                      title: "Low Stock",
                      value: '${items.where((item) => item.quantity <= 5).length}',
                      icon: Icons.error_outline,
                      color: AppColors.warning,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _navigateToInstantBilling(context, items),
                    child: HomeStatCard(
                      title: "Instant Billing",
                      value: 'Start',
                      icon: Icons.flash_on_outlined,
                      color: AppColors.success,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// NEW: Navigate to Orders tab in bottom navigation
  void _navigateToOrdersTab(BuildContext context) {
    final dashboardController = context.read<DashboardController>();
    dashboardController.changeTab(2); // Index 2 is Orders tab
  }

  /// Navigate to Instant Billing screen
  void _navigateToInstantBilling(BuildContext context, List items) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            InstantBillingScreen(items: items.cast<CafeItem>()),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  /// Navigate to Revenue Analysis full screen
  void _navigateToRevenueAnalysis(
    BuildContext context,
    Map<String, dynamic> stats,
  ) {
    if (stats.isNotEmpty) {
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              RevenueAnalysisScreen(
            revenueData: stats,
            onRefreshFromHomeStats: () => _canRefresh(),
            lastRefreshTime: _lastRefresh,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOutCubic;

            var tween = Tween(
              begin: begin,
              end: end,
            ).chain(CurveTween(curve: curve));

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.info_outline, color: Colors.white),
              SizedBox(width: 8),
              Text('Revenue data is loading...'),
            ],
          ),
          backgroundColor: AppColors.info,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  Widget _buildSectionTitle(
    BuildContext context,
    OrderProvider orderProvider,
    bool isLoading,
  ) {
    final canRefresh = _canRefresh();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Today's Stats",
          style: TextStyles.heading3.copyWith(fontWeight: FontWeight.w700),
        ),
        if (isLoading)
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primaryOrange,
            ),
          )
        else
          AnimatedBuilder(
            animation: _refreshAnimationController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  color: canRefresh
                      ? AppColors.primaryOrange.withOpacity(0.1)
                      : AppColors.mediumGray.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  onPressed: canRefresh ? () => _handleRefresh(orderProvider) : null,
                  icon: Transform.rotate(
                    angle: _refreshAnimationController.value * 2.0 * 3.141592653589793,
                    child: Icon(
                      Icons.refresh,
                      size: 18,
                      color: canRefresh
                          ? AppColors.primaryOrange
                          : AppColors.mediumGray,
                    ),
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    minimumSize: const Size(32, 32),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

// Static class to share refresh state between Home Stats and Revenue Analysis
class _StaticRefreshData {
  static DateTime? _lastRefresh;
}
