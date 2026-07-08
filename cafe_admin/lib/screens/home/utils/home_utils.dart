import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/order.dart';
import '../../../theme/app_colors.dart';

/// Utility functions specific to the home screen functionality.
class HomeUtils {
  /// Private constructor to prevent instantiation
  HomeUtils._();

  // ==========================
  // Greeting Utilities
  // ==========================
  /// Gets an appropriate greeting based on the current time of day.
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  // ==========================
  // Order Status Utilities
  // ==========================
  /// Gets the appropriate color for an order status.
  static Color getOrderStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppColors.warning;
      case OrderStatus.served:
        return AppColors.success;
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  /// Gets the appropriate icon for an order status.
  static IconData getOrderStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.schedule;
      case OrderStatus.served:
        return Icons.check;
      case OrderStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }

  // ==========================
  // Date and Time Utilities
  // ==========================
  /// Formats a DateTime to display time in 12-hour format (hh:mm a).
  static String formatOrderTime(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }

  /// Formats a DateTime to display date in a readable format.
  static String formatOrderDate(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy').format(dateTime);
  }

  /// Checks if an order was placed today.
  static bool isOrderToday(DateTime orderTime) {
    final now = DateTime.now();
    return orderTime.year == now.year &&
        orderTime.month == now.month &&
        orderTime.day == now.day;
  }

  // ==========================
  // String Utilities
  // ==========================
  /// Generates a short order ID for display.
  static String getShortOrderId(String orderId) {
    return orderId.length > 6 ? orderId.substring(0, 6) : orderId;
  }

  /// Formats a price value as currency string.
  static String formatPrice(double price) {
    return '₹${price.toStringAsFixed(2)}';
  }

  /// Creates a readable items count string.
  static String formatItemsCount(int count) {
    return '$count ${count == 1 ? 'item' : 'items'}';
  }

  // ==========================
  // Validation Utilities
  // ==========================
  /// Checks if an order is in a actionable state.
  static bool isOrderActionable(OrderStatus status) {
    return status == OrderStatus.pending;
  }

  /// Checks if an order can be marked as served.
  static bool canMarkAsServed(OrderStatus status) {
    return status == OrderStatus.pending;
  }

  // ==========================
  // UI Helper Utilities
  // ==========================
  /// Shows a success message with consistent styling.
  static void showSuccessMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  /// Shows an error message with consistent styling.
  static void showErrorMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// Shows an info message with consistent styling.
  static void showInfoMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.info,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}