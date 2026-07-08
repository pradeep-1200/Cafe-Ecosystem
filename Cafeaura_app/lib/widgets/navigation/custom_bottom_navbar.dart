import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/responsive/responsive_helper.dart';
import '../../features/navigation/controllers/navigation_controller.dart';

class CustomBottomNavbar extends StatefulWidget {
  final Function(int) onTap;

  const CustomBottomNavbar({
    super.key,
    required this.onTap,
  });

  @override
  State<CustomBottomNavbar> createState() => _CustomBottomNavbarState();
}

class _CustomBottomNavbarState extends State<CustomBottomNavbar>
    with TickerProviderStateMixin {
  late AnimationController _rippleController;
  late AnimationController _scaleController;
  late Animation<double> _rippleAnimation;
  late Animation<double> _scaleAnimation;
  
  int _lastTappedIndex = -1;

  @override
  void initState() {
    super.initState();
    
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _rippleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rippleController,
      curve: Curves.easeOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveHelper.init(context);
    
    return Consumer<NavigationController>(
      builder: (context, navController, child) {
        return Container(
          // ✅ FIXED: Constrained height prevents overflow
          height: _getSafeNavbarHeight(),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(_getSafeBorderRadius()),
              topRight: Radius.circular(_getSafeBorderRadius()),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowDark.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, -8),
                spreadRadius: 1,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(_getSafeBorderRadius()),
              topRight: Radius.circular(_getSafeBorderRadius()),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: _getSafeHorizontalPadding(),
                  vertical: _getSafeVerticalPadding(),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // ✅ FIXED: Each item takes equal flex space
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.home_rounded,
                        label: 'Home',
                        index: 0,
                        isActive: navController.currentIndex == 0,
                        onTap: () => _handleTap(0, navController),
                      ),
                    ),
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.receipt_long_rounded,
                        label: 'Orders',
                        index: 1,
                        isActive: navController.currentIndex == 1,
                        onTap: () => _handleTap(1, navController),
                      ),
                    ),
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.payment_rounded,
                        label: 'Payment',
                        index: 2,
                        isActive: navController.currentIndex == 2,
                        onTap: () => _handleTap(2, navController),
                      ),
                    ),
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.person_rounded,
                        label: 'Profile',
                        index: 3,
                        isActive: navController.currentIndex == 3,
                        onTap: () => _handleTap(3, navController),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTapDown: (_) => _scaleController.forward(),
      onTapUp: (_) => _scaleController.reverse(),
      onTapCancel: () => _scaleController.reverse(),
      onTap: onTap,
      child: Container(
        // ✅ FIXED: Constrained container prevents overflow
        constraints: BoxConstraints(
          maxWidth: _getMaxItemWidth(),
          minHeight: _getMinItemHeight(),
        ),
        padding: EdgeInsets.symmetric(
          vertical: _getSafeVerticalItemPadding(),
          horizontal: _getSafeHorizontalItemPadding(),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ✅ PERFECT CIRCLE with safe sizing
            Stack(
              alignment: Alignment.center,
              children: [
                // Ripple effect (only shows when tapping)
                if (_lastTappedIndex == index)
                  AnimatedBuilder(
                    animation: _rippleAnimation,
                    builder: (context, child) {
                      return Container(
                        width: _getSafeCircleSize() * (1 + _rippleAnimation.value * 0.5),
                        height: _getSafeCircleSize() * (1 + _rippleAnimation.value * 0.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withOpacity(
                            0.2 * (1 - _rippleAnimation.value),
                          ),
                        ),
                      );
                    },
                  ),
                
                // Main circle container
                ScaleTransition(
                  scale: index == _lastTappedIndex ? _scaleAnimation : 
                         const AlwaysStoppedAnimation(1.0),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                    width: _getSafeCircleSize(),
                    height: _getSafeCircleSize(),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: isActive 
                          ? AppColors.primaryGradient
                          : LinearGradient(
                              colors: [
                                AppColors.grey100,
                                AppColors.grey50,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                                spreadRadius: 1,
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: AppColors.shadowLight,
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                      border: isActive
                          ? Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1.5,
                            )
                          : null,
                    ),
                    child: Center(
                      child: AnimatedScale(
                        scale: isActive ? 1.1 : 1.0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOutBack,
                        child: Icon(
                          icon,
                          size: _getSafeIconSize(),
                          color: isActive 
                              ? Colors.white 
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            // ✅ FIXED: Safe spacing
            SizedBox(height: _getSafeLabelSpacing()),
            
            // ✅ FIXED: Label with proper overflow handling
            Flexible(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: isActive ? 1.0 : 0.7,
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: _getSafeLabelFontSize(),
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive ? AppColors.primary : AppColors.textSecondary,
                    letterSpacing: 0.3,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleTap(int index, NavigationController navController) {
    setState(() {
      _lastTappedIndex = index;
    });

    // Start ripple animation
    _rippleController.forward().then((_) {
      _rippleController.reset();
    });

    // Haptic feedback (optional)
    try {
      HapticFeedback.lightImpact();
    } catch (e) {
      // Ignore if platform doesn't support haptic feedback
    }

    // Update navigation
    navController.setCurrentIndex(index);
    widget.onTap(index);
  }

  // ✅ SAFE RESPONSIVE MEASUREMENTS - Prevents overflow
  double _getSafeNavbarHeight() {
    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.12; // Max 12% of screen height
    final minHeight = 70.0; // Minimum usable height
    
    if (ResponsiveHelper.isMobile) {
      return (ResponsiveHelper.height(10)).clamp(minHeight, maxHeight);
    } else if (ResponsiveHelper.isTablet) {
      return (ResponsiveHelper.height(11)).clamp(minHeight, maxHeight + 10);
    } else {
      return (ResponsiveHelper.height(12)).clamp(minHeight, maxHeight + 20);
    }
  }

  double _getSafeCircleSize() {
    final screenWidth = MediaQuery.of(context).size.width;
    final maxCircleSize = (screenWidth / 4) * 0.6; // Max 60% of available width per item
    
    if (ResponsiveHelper.isMobile) {
      return (ResponsiveHelper.width(12)).clamp(35.0, maxCircleSize);
    } else if (ResponsiveHelper.isTablet) {
      return (ResponsiveHelper.width(10)).clamp(40.0, maxCircleSize);
    } else {
      return (ResponsiveHelper.width(8)).clamp(45.0, maxCircleSize);
    }
  }

  double _getSafeIconSize() {
    if (ResponsiveHelper.isMobile) {
      return ResponsiveHelper.iconSize(22).clamp(18.0, 28.0);
    } else if (ResponsiveHelper.isTablet) {
      return ResponsiveHelper.iconSize(24).clamp(20.0, 30.0);
    } else {
      return ResponsiveHelper.iconSize(26).clamp(22.0, 32.0);
    }
  }

  double _getSafeLabelFontSize() {
    if (ResponsiveHelper.isMobile) {
      return ResponsiveHelper.fontSize(9).clamp(8.0, 12.0);
    } else if (ResponsiveHelper.isTablet) {
      return ResponsiveHelper.fontSize(10).clamp(9.0, 13.0);
    } else {
      return ResponsiveHelper.fontSize(11).clamp(10.0, 14.0);
    }
  }

  double _getSafeBorderRadius() {
    return ResponsiveHelper.borderRadius(24).clamp(16.0, 32.0);
  }

  double _getSafeHorizontalPadding() {
    return ResponsiveHelper.spacing(12).clamp(8.0, 20.0);
  }

  double _getSafeVerticalPadding() {
    return ResponsiveHelper.spacing(8).clamp(6.0, 12.0);
  }

  double _getSafeVerticalItemPadding() {
    return ResponsiveHelper.spacing(4).clamp(2.0, 8.0);
  }

  double _getSafeHorizontalItemPadding() {
    return ResponsiveHelper.spacing(2).clamp(1.0, 6.0);
  }

  double _getSafeLabelSpacing() {
    return ResponsiveHelper.spacing(4).clamp(2.0, 8.0);
  }

  double _getMaxItemWidth() {
    final screenWidth = MediaQuery.of(context).size.width;
    return screenWidth / 4; // Each item gets 25% of screen width
  }

  double _getMinItemHeight() {
    return 60.0; // Minimum touchable height
  }

  @override
  void dispose() {
    _rippleController.dispose();
    _scaleController.dispose();
    super.dispose();
  }
}
