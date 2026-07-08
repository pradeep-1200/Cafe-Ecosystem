// lib/providers/order_provider.dart

import 'package:flutter/material.dart';
import '../models/order.dart';
import '../services/firebase_service.dart';

class OrderProvider extends ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic> _dashboardStats = {};

  // Getters
  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic> get dashboardStats => _dashboardStats;

  // Get orders by status
  List<Order> getOrdersByStatus(OrderStatus status) {
    return _orders.where((order) => order.status == status).toList();
  }

  // Convenience getters for different order statuses
  List<Order> get pendingOrders => getOrdersByStatus(OrderStatus.pending);
  List<Order> get servedOrders => getOrdersByStatus(OrderStatus.served);
  List<Order> get cancelledOrders => getOrdersByStatus(OrderStatus.cancelled);

  // Private state management methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  // Load all orders
  void loadOrders() {
    FirebaseService.getOrders().listen(
      (orders) {
        _orders = orders;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _setError('Failed to load orders: $error');
      },
    );
  }

  // Load dashboard statistics
  Future<void> loadDashboardStats() async {
    try {
      _setLoading(true);
      _dashboardStats = await FirebaseService.getDashboardStats();
      // Add timestamp to track when data was last updated
      _dashboardStats['lastUpdated'] = DateTime.now().toIso8601String();
      _setLoading(false);
      debugPrint('📊 Dashboard stats loaded with timestamp: ${_dashboardStats['lastUpdated']}');
    } catch (e) {
      _setError('Failed to load dashboard stats: $e');
      _setLoading(false);
    }
  }

  // Update dashboard stats from real-time stream
  void updateDashboardStats(Map<String, dynamic> stats) {
    _dashboardStats = stats;
    // Add timestamp when updated via stream
    _dashboardStats['lastUpdated'] = DateTime.now().toIso8601String();
    debugPrint('📊 Dashboard stats updated from stream: ${_dashboardStats['lastUpdated']}');
    notifyListeners();
  }

  // Update order status using document ID with inventory management
  Future<bool> updateOrderStatus(String documentId, OrderStatus newStatus) async {
    try {
      _setLoading(true);
      
      // Get the order object to pass to the service for inventory management
      final order = _orders.firstWhere(
        (o) => o.id == documentId,
        orElse: () => throw Exception('Order not found'),
      );
      
      final success = await FirebaseService.updateOrderStatus(
        documentId,
        newStatus,
        order: order, // Pass the order for inventory management
      );
      
      _setLoading(false);
      
      if (success && newStatus == OrderStatus.served) {
        // Show inventory update message
        debugPrint('Order ${order.orderId} marked as served. Inventory updated for ${order.items.length} items.');
        // Refresh dashboard stats after order status change
        await loadDashboardStats();
      }
      
      return success;
    } catch (e) {
      _setError('Failed to update order status: $e');
      _setLoading(false);
      return false;
    }
  }

  // Mark order as served using document ID with inventory management
  Future<bool> markOrderAsServed(String documentId) async {
    try {
      final order = _orders.firstWhere(
        (o) => o.id == documentId,
        orElse: () => throw Exception('Order not found'),
      );
      
      debugPrint('Marking order ${order.orderId} as served. This will reduce inventory for:');
      for (final item in order.items) {
        debugPrint('- ${item.productName}: ${item.quantity} units');
      }
      
      return await updateOrderStatus(documentId, OrderStatus.served);
    } catch (e) {
      _setError('Failed to mark order as served: $e');
      return false;
    }
  }

  // Mark order as cancelled using document ID
  Future<bool> markOrderAsCancelled(String documentId) async {
    return await updateOrderStatus(documentId, OrderStatus.cancelled);
  }

  // Get order by document ID
  Future<Order?> getOrderById(String orderId) async {
    try {
      return await FirebaseService.getOrderById(orderId);
    } catch (e) {
      _setError('Failed to get order: $e');
      return null;
    }
  }

  // Get order by custom order_id field (like ORD_2)
  Future<Order?> getOrderByOrderId(String orderId) async {
    try {
      return await FirebaseService.getOrderByOrderId(orderId);
    } catch (e) {
      _setError('Failed to get order: $e');
      return null;
    }
  }

  // Add new order (for testing purposes)
  Future<bool> addOrder(Order order) async {
    try {
      _setLoading(true);
      await FirebaseService.addOrder(order);
      _setLoading(false);
      // Refresh dashboard stats after adding order
      await loadDashboardStats();
      return true;
    } catch (e) {
      _setError('Failed to add order: $e');
      _setLoading(false);
      return false;
    }
  }

  // Get orders count by status
  int getOrdersCountByStatus(OrderStatus status) {
    return getOrdersByStatus(status).length;
  }

  // Get today's orders
  List<Order> get todayOrders {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart.add(const Duration(days: 1));
    
    return _orders.where((order) {
      return order.orderTime.isAfter(todayStart) &&
          order.orderTime.isBefore(todayEnd);
    }).toList();
  }

  // Get today's revenue
  double get todayRevenue {
    return todayOrders
        .where((order) => order.status != OrderStatus.cancelled)
        .fold(0.0, (total, order) => total + order.totalAmount);
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Filter orders by date range
  List<Order> getOrdersByDateRange(DateTime startDate, DateTime endDate) {
    return _orders.where((order) {
      return order.orderTime.isAfter(startDate) &&
          order.orderTime.isBefore(endDate);
    }).toList();
  }

  // Get popular items
  Map<String, int> getPopularItems() {
    final itemCounts = <String, int>{};
    
    for (final order in _orders) {
      if (order.status == OrderStatus.served) {
        for (final item in order.items) {
          itemCounts[item.productName] = (itemCounts[item.productName] ?? 0) + item.quantity;
        }
      }
    }
    
    return itemCounts;
  }
}
