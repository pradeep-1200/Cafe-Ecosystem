// lib/screens/menu/widgets/menu_app_bar.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/cafe_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../dashboard/dashboard_controller.dart';

class MenuAppBar extends StatelessWidget {
  final String searchQuery;
  final Function(String) onSearchChanged;

  const MenuAppBar({
    super.key,
    required this.searchQuery,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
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
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Header row - back button, title, and menu icon
              Row(
                children: [
                  // Back button - matching orders management style
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        final controller = Provider.of<DashboardController>(context, listen: false);
                        controller.changeTab(0);
                      },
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
                  // Title - matching orders management font sizes
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Menu Management',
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
                          'Manage your cafe items',
                          style: TextStyles.bodySmall.copyWith(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 15),
                  // Menu icon - matching orders management green icon style
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        // You can add menu functionality here if needed
                        // For now, it's just visual to match orders management
                      },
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
                          Icons.restaurant_menu,
                          color: AppColors.success,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Search bar - REMOVED the three lines (filter icon)
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: searchQuery.isNotEmpty
                        ? AppColors.primaryOrange
                        : AppColors.lightGray,
                    width: searchQuery.isNotEmpty ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryOrange.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search menu items, categories...',
                    hintStyle: TextStyles.bodyMedium.copyWith(
                      color: AppColors.secondaryText,
                    ),
                    prefixIcon: Container(
                      padding: const EdgeInsets.all(14),
                      child: Icon(
                        Icons.search,
                        color: searchQuery.isNotEmpty
                            ? AppColors.primaryOrange
                            : AppColors.secondaryText,
                        size: 20,
                      ),
                    ),
                    // REMOVED the suffixIcon with filter_list icon
                    suffixIcon: searchQuery.isNotEmpty
                        ? Container(
                            margin: const EdgeInsets.only(right: 8),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => onSearchChanged(''),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryOrange.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.clear,
                                    color: AppColors.primaryOrange,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : null, // Completely removed the filter icon
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                  style: TextStyles.bodyMedium.copyWith(
                    color: AppColors.primaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
