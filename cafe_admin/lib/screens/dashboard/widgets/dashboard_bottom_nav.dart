// lib/screens/dashboard/widgets/dashboard_bottom_nav.dart
import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class DashboardBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabSelected;

  const DashboardBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            
            // Responsive sizing
            double navHeight = screenWidth > 600 ? 70 : 60;
            double iconSize = screenWidth > 600 ? 24 : 20;
            double selectedIconSize = screenWidth > 600 ? 26 : 22;
            double fontSize = screenWidth > 600 ? 11 : 9;
            double selectedFontSize = screenWidth > 600 ? 12 : 10;
            
            return Container(
              height: navHeight,
              child: Row(
                children: [
                  _buildNavItem(
                    Icons.home_outlined,
                    Icons.home,
                    'Dashboard',
                    0,
                    screenWidth,
                    iconSize,
                    selectedIconSize,
                    fontSize,
                    selectedFontSize,
                  ),
                  _buildNavItem(
                    Icons.restaurant_menu_outlined,
                    Icons.restaurant_menu,
                    'Menu',
                    1,
                    screenWidth,
                    iconSize,
                    selectedIconSize,
                    fontSize,
                    selectedFontSize,
                  ),
                  _buildNavItem(
                    Icons.receipt_long_outlined,
                    Icons.receipt_long,
                    'Orders',
                    2,
                    screenWidth,
                    iconSize,
                    selectedIconSize,
                    fontSize,
                    selectedFontSize,
                  ),
                  _buildNavItem(
                    Icons.qr_code_scanner_outlined,
                    Icons.qr_code_scanner,
                    'QR Scanner',
                    3,
                    screenWidth,
                    iconSize,
                    selectedIconSize,
                    fontSize,
                    selectedFontSize,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData outlinedIcon,
    IconData filledIcon,
    String label,
    int index,
    double screenWidth,
    double iconSize,
    double selectedIconSize,
    double fontSize,
    double selectedFontSize,
  ) {
    final isSelected = currentIndex == index;
    
    return Expanded(
      child: GestureDetector(
        onTap: () => onTabSelected(index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 6),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 1),
          decoration: BoxDecoration(
            color: isSelected 
                ? AppColors.primaryOrange.withOpacity(0.12) 
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? filledIcon : outlinedIcon,
                size: isSelected ? selectedIconSize : iconSize,
                color: isSelected 
                    ? AppColors.primaryOrange 
                    : AppColors.secondaryText,
              ),
              
              SizedBox(height: screenWidth > 600 ? 4 : 2),
              
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isSelected ? selectedFontSize : fontSize,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected 
                        ? AppColors.primaryOrange 
                        : AppColors.secondaryText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}