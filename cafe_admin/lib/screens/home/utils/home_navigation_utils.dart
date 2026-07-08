import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../dashboard/dashboard_controller.dart';
import 'package:provider/provider.dart';

/// Navigation utilities specific to home screen actions.
/// 
/// This class provides helper methods for navigating to different
/// sections of the app from the home screen.
class HomeNavigationUtils {
  /// Private constructor to prevent instantiation
  HomeNavigationUtils._();

  /// Navigates to the QR scanner screen.
  /// 
  /// Currently shows a placeholder message since QR scanner
  /// is not fully implemented for Windows platform.
  static void navigateToQRScanner(BuildContext context) {
    Provider.of<DashboardController>(context, listen: false).changeTab(3);
  }

  /// Navigates to the orders management screen.
  /// 
  /// Currently shows a placeholder message.
  /// In a complete implementation, this would navigate to the orders tab.
  static void navigateToOrders(BuildContext context) {
    Provider.of<DashboardController>(context, listen: false).changeTab(2);
  }

  /// Navigates to the menu management screen.
  /// 
  /// Currently shows a placeholder message.
  /// In a complete implementation, this would navigate to the menu tab.
  static void navigateToMenu(BuildContext context) {
    Provider.of<DashboardController>(context, listen: false).changeTab(1);
  }

  /// Shows a success message with navigation context.
  static void showNavigationSuccess(BuildContext context, String message) {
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

  /// Shows an error message with navigation context.
  static void showNavigationError(BuildContext context, String message) {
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
}
