// lib/screens/revenue/revenue_analysis_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../../providers/order_provider.dart';

class RevenueAnalysisScreen extends StatefulWidget {
  final Map<String, dynamic> revenueData;
  final bool Function()? onRefreshFromHomeStats;
  final DateTime? lastRefreshTime;

  const RevenueAnalysisScreen({
    super.key,
    required this.revenueData,
    this.onRefreshFromHomeStats,
    this.lastRefreshTime,
  });

  @override
  State<RevenueAnalysisScreen> createState() => _RevenueAnalysisScreenState();
}

class _RevenueAnalysisScreenState extends State<RevenueAnalysisScreen> {
  late Map<String, dynamic> _currentRevenueData;

  @override
  void initState() {
    super.initState();
    _currentRevenueData = widget.revenueData;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().addListener(_updateRevenueData);
    });
  }

  @override
  void dispose() {
    context.read<OrderProvider>().removeListener(_updateRevenueData);
    super.dispose();
  }

  void _updateRevenueData() {
    if (mounted) {
      final newData = context.read<OrderProvider>().dashboardStats;
      if (newData.isNotEmpty && newData != _currentRevenueData) {
        setState(() {
          _currentRevenueData = newData;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final breakdown = _currentRevenueData['revenueBreakdown'] ?? {};
    final totalRevenue = (breakdown['totalRevenue'] ?? 0.0).toDouble();
    final totalOrders = _currentRevenueData['todayOrders'] ?? 0;
    final avgOrderValue = totalOrders > 0 ? (totalRevenue / totalOrders) : 0.0;
    final cashRevenue = (breakdown['cashRevenue'] ?? 0.0).toDouble();
    final upiRevenue = (breakdown['upiRevenue'] ?? 0.0).toDouble();
    final cashPercentage = totalRevenue > 0 ? (cashRevenue / totalRevenue * 100) : 0.0;
    final upiPercentage = totalRevenue > 0 ? (upiRevenue / totalRevenue * 100) : 0.0;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Container(
        color: AppColors.lightCream,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBackground,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(0),
                      topRight: Radius.circular(0),
                    ),
                  ),
                  child: RefreshIndicator(
                    onRefresh: _handleRefresh,
                    color: AppColors.primaryOrange,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildMainRevenueCard(totalRevenue, totalOrders, avgOrderValue),
                          const SizedBox(height: 20),
                          _buildPaymentMethodsSection(cashRevenue, upiRevenue, cashPercentage, upiPercentage),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.cardBackground,
            AppColors.lightCream,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Back button
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primaryOrange.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    color: AppColors.primaryOrange,
                    size: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            // Title
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Revenue Analysis',
                    style: TextStyles.heading2.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryText,
                      fontSize: 20,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Today\'s Financial Overview',
                    style: TextStyles.bodySmall.copyWith(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 15),
            // Revenue icon
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.success.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.trending_up,
                    color: AppColors.success,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainRevenueCard(double totalRevenue, int totalOrders, double avgOrderValue) {
    final formatter = NumberFormat('#,##0.00');
    final dateFormatter = DateFormat('EEEE, MMM d, yyyy');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryOrange,
            AppColors.darkOrange,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryOrange.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.trending_up,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Revenue',
                      style: TextStyles.bodyLarge.copyWith(
                        color: Colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      dateFormatter.format(DateTime.now()),
                      style: TextStyles.bodySmall.copyWith(
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              _buildSyncIndicator(),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            '₹${formatter.format(totalRevenue)}',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Total Orders',
                  totalOrders.toString(),
                  Icons.receipt_long,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withOpacity(0.3),
              ),
              Expanded(
                child: _buildStatItem(
                  'Avg Order',
                  '₹${avgOrderValue.toStringAsFixed(0)}',
                  Icons.attach_money,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSyncIndicator() {
    final lastUpdate = _currentRevenueData['lastUpdated'];
    final timeAgo = lastUpdate != null
        ? _getTimeAgo(DateTime.parse(lastUpdate))
        : 'Just now';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            timeAgo,
            style: TextStyles.bodySmall.copyWith(
              color: Colors.white.withOpacity(0.8),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  Widget _buildStatItem(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white.withOpacity(0.8),
            size: 20,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyles.bodySmall.copyWith(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 11,
                ),
              ),
              Text(
                value,
                style: TextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodsSection(
    double cashRevenue,
    double upiRevenue,
    double cashPercentage,
    double upiPercentage
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Methods',
          style: TextStyles.heading3.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildPaymentMethodCard(
          title: 'Cash Payments',
          amount: cashRevenue,
          percentage: cashPercentage,
          color: AppColors.darkOrange,
          icon: Icons.account_balance_wallet_outlined,
        ),
        const SizedBox(height: 12),
        _buildPaymentMethodCard(
          title: 'UPI Payments',
          amount: upiRevenue,
          percentage: upiPercentage,
          color: AppColors.info,
          icon: Icons.qr_code_scanner_outlined,
        ),
      ],
    );
  }

  Widget _buildPaymentMethodCard({
    required String title,
    required double amount,
    required double percentage,
    required Color color,
    required IconData icon,
  }) {
    final formatter = NumberFormat('#,##0.00');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGray, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyles.cardTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${formatter.format(amount)} • ${percentage.toStringAsFixed(1)}%',
                  style: TextStyles.cardSubtitle,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${percentage.toStringAsFixed(0)}%',
              style: TextStyles.bodySmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRefresh() async {
    try {
      await context.read<OrderProvider>().loadDashboardStats();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.sync, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                const Text('Synced with home stats'),
              ],
            ),
            backgroundColor: AppColors.primaryOrange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                const Text('Failed to sync data'),
              ],
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
}
