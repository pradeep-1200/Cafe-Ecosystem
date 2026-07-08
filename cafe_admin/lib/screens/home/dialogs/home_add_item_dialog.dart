import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../utils/home_navigation_utils.dart';

/// Dialog widget for adding a new menu item.
/// 
/// This dialog provides placeholder content and messages
/// until the full add item functionality is implemented.
class HomeAddItemDialog extends StatelessWidget {
  const HomeAddItemDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: _buildDialogContent(context),
    );
  }

  /// Builds the dialog content with title and buttons
  Widget _buildDialogContent(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Dialog handle
        _buildDialogHandle(),
        const SizedBox(height: 20),
        
        // Icon
        Icon(
          Icons.add_circle_outline,
          color: AppColors.success,
          size: 48,
        ),
        const SizedBox(height: 16),
        
        // Title
        Text(
          'Add Menu Item',
          style: TextStyles.heading3.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        
        // Placeholder message
        Text(
          'Navigate to the Menu tab to add new items to your cafe menu.',
          style: TextStyles.bodyMedium.copyWith(
            color: AppColors.secondaryText,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        
        // Go to Menu button
        _buildGoToMenuButton(context),
        const SizedBox(height: 8),
        
        // Cancel button
        _buildCancelButton(context),
      ],
    );
  }

  /// Builds the draggable handle for the dialog
  Widget _buildDialogHandle() {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.mediumGray,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  /// Builds the "Go to Menu" button
  Widget _buildGoToMenuButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
          HomeNavigationUtils.navigateToMenu(context);
        },
        child: const Text('Go to Menu'),
      ),
    );
  }

  /// Builds the "Cancel" button
  Widget _buildCancelButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
    );
  }
}
