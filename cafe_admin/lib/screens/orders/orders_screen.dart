// lib/screens/orders/orders_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../providers/order_provider.dart';
import '../../models/order.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../dashboard/dashboard_controller.dart';
import 'widgets/orders_app_bar.dart';
import 'widgets/order_card.dart';
import 'dialogs/order_details_dialog.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  bool _showDateFilterOnly = true;
  DateTime _selectedDate = DateTime.now();
  
  final List<OrderStatus> _statusTabs = [
    OrderStatus.pending,
    OrderStatus.served,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statusTabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          final controller = context.read<DashboardController>();
          if (controller.canGoBack) {
            controller.goBack();
          } else {
            controller.changeTab(0); // Fallback to home
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: Column(
            children: [
              OrdersAppBar(
                onShowStats: () => _showOrderStats(context),
                onSearchChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                searchQuery: _searchQuery,
              ),
              _buildStatusTabs(),
              _buildFilters(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: _statusTabs.map((status) => _buildOrdersTab(status)).toList(),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: _buildFloatingRefresh(),
      ),
    );
  }

  Widget _buildStatusTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.lightGray,
        borderRadius: BorderRadius.circular(25),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.primaryOrange,
          borderRadius: BorderRadius.circular(25),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.secondaryText,
        labelStyle: TextStyles.bodyMedium.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        unselectedLabelStyle: TextStyles.bodyMedium.copyWith(
          fontSize: 13,
        ),
        dividerColor: Colors.transparent,
        tabs: _statusTabs.map((status) => Tab(
          height: 40,
          child: Consumer<OrderProvider>(
            builder: (context, provider, child) {
              final orders = _getFilteredOrders(provider.orders, status);
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _getStatusDisplayName(status),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    orders.length > 999 ? '999+' : '${orders.length}',
                    style: const TextStyle(fontSize: 10),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            },
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Flexible(
            flex: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: _showDateFilterOnly
                    ? AppColors.primaryOrange.withOpacity(0.1)
                    : AppColors.lightGray,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _showDateFilterOnly
                      ? AppColors.primaryOrange
                      : Colors.transparent,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.filter_list,
                    size: 14,
                    color: _showDateFilterOnly
                        ? AppColors.primaryOrange
                        : AppColors.secondaryText,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Filter',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _showDateFilterOnly
                          ? AppColors.primaryOrange
                          : AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Transform.scale(
                    scale: 0.7,
                    child: Switch.adaptive(
                      value: _showDateFilterOnly,
                      onChanged: (value) {
                        setState(() {
                          _showDateFilterOnly = value;
                        });
                      },
                      activeColor: AppColors.primaryOrange,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primaryOrange,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: AppColors.primaryOrange,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        DateFormat('MMM dd, yyyy').format(_selectedDate),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryOrange,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_drop_down,
                      size: 16,
                      color: AppColors.primaryOrange,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryOrange,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.primaryText,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryOrange,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        if (!_showDateFilterOnly) {
          _showDateFilterOnly = true;
        }
      });
    }
  }

  Widget _buildOrdersTab(OrderStatus status) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<OrderProvider>().loadOrders();
      },
      color: AppColors.primaryOrange,
      child: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          if (orderProvider.isLoading) {
            return _buildLoadingState();
          }

          if (orderProvider.error != null) {
            return _buildErrorState(orderProvider);
          }

          final orders = _getFilteredOrders(orderProvider.orders, status);
          return orders.isEmpty
              ? _buildEmptyState(status)
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 80),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    return OrderCard(
                      order: orders[index],
                      onViewDetails: () => _showOrderDetails(context, orders[index]),
                    );
                  },
                );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppColors.primaryOrange,
            strokeWidth: 3,
          ),
          const SizedBox(height: 16),
          Text(
            'Loading orders...',
            style: TextStyles.bodyMedium.copyWith(
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(OrderProvider orderProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Something went wrong',
              style: TextStyles.heading3.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                orderProvider.error ?? 'Unknown error occurred',
                style: TextStyles.bodyMedium.copyWith(
                  color: AppColors.secondaryText,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 3,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => orderProvider.loadOrders(),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(OrderStatus status) {
    final dateText = _showDateFilterOnly
        ? 'on ${DateFormat('MMM dd, yyyy').format(_selectedDate)}'
        : '';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.lightGray,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                _getStatusIcon(status),
                size: 48,
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No ${_getStatusDisplayName(status).toLowerCase()} orders $dateText',
              style: TextStyles.heading3.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
            const SizedBox(height: 8),
            Text(
              _getEmptyStateMessage(status, dateText.isNotEmpty),
              style: TextStyles.bodyMedium.copyWith(
                color: AppColors.secondaryText,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingRefresh() {
    return FloatingActionButton(
      onPressed: () => context.read<OrderProvider>().loadOrders(),
      backgroundColor: AppColors.primaryOrange,
      child: const Icon(Icons.refresh, color: Colors.white),
    );
  }

  List<Order> _getFilteredOrders(List<Order> orders, OrderStatus status) {
    var filtered = orders.where((order) => order.status == status).toList();
    
    if (_showDateFilterOnly) {
      filtered = _getOrdersByDate(filtered, _selectedDate);
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((order) =>
          order.orderId.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          order.username.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    return filtered..sort((a, b) => b.orderTime.compareTo(a.orderTime));
  }

  List<Order> _getOrdersByDate(List<Order> orders, DateTime targetDate) {
    final targetDateOnly = DateTime(targetDate.year, targetDate.month, targetDate.day);
    return orders.where((order) {
      final orderDateOnly = DateTime(order.orderTime.year, order.orderTime.month, order.orderTime.day);
      return orderDateOnly.isAtSameMomentAs(targetDateOnly);
    }).toList();
  }

  String _getStatusDisplayName(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.served:
        return 'Served';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.schedule;
      case OrderStatus.served:
        return Icons.check;
      case OrderStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }

  String _getEmptyStateMessage(OrderStatus status, bool isDateFiltered) {
    if (isDateFiltered) {
      switch (status) {
        case OrderStatus.pending:
          return 'No pending orders found for the selected date';
        case OrderStatus.served:
          return 'No served orders found for the selected date';
        case OrderStatus.cancelled:
          return 'No cancelled orders found for the selected date';
      }
    } else {
      switch (status) {
        case OrderStatus.pending:
          return 'No pending orders at the moment';
        case OrderStatus.served:
          return 'No served orders to display';
        case OrderStatus.cancelled:
          return 'No cancelled orders';
      }
    }
  }

  void _showOrderDetails(BuildContext context, Order order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => OrderDetailsDialog(order: order),
    );
  }

  void _showOrderStats(BuildContext context) {
    // Add your stats dialog logic here
  }
}
