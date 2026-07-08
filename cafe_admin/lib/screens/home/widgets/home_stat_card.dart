import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';

/// Individual statistic card widget.
/// 
/// Features:
/// - Compact design optimized for mobile
/// - Color-coded icons and values
/// - Shadow effect for depth
/// - Consistent styling across all stat cards
/// 
/// Used in HomeStatsGrid to display individual metrics
/// like orders count, revenue, pending items, etc.
class HomeStatCard extends StatelessWidget {
  /// The title/label for this statistic
  final String title;
  
  /// The value to display (formatted string)
  final String value;
  
  /// The icon to display for this statistic
  final IconData icon;
  
  /// The color theme for this card
  final Color color;

  const HomeStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _buildCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon and value row
          _buildIconValueRow(),
          const SizedBox(height: 8),
          
          // Title text
          _buildTitleText(),
        ],
      ),
    );
  }

  /// Creates the card decoration with shadow
  BoxDecoration _buildCardDecoration() {
    return BoxDecoration(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: AppColors.shadowColor,
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  /// Builds the row containing icon and value
  Widget _buildIconValueRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Colored icon
        Icon(
          icon,
          size: 20,
          color: color,
        ),
        
        // Large value text
        Text(
          value,
          style: TextStyles.heading3.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }

  /// Builds the title text
  Widget _buildTitleText() {
    return Text(
      title,
      style: TextStyles.bodySmall.copyWith(
        fontWeight: FontWeight.w500,
        color: AppColors.secondaryText,
      ),
    );
  }
}
