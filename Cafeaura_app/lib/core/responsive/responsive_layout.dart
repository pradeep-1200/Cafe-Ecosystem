import 'package:flutter/material.dart';
import 'responsive_helper.dart';
import '../constants/app_colors.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget child;
  final Widget? sidebar;
  final bool showSidebar;

  const ResponsiveLayout({
    super.key,
    required this.child,
    this.sidebar,
    this.showSidebar = false,
  });

  @override
  Widget build(BuildContext context) {
    ResponsiveHelper.init(context);
    
    // For mobile - just return the child (your existing design)
    if (ResponsiveHelper.isMobile) {
      return child;
    }
    
    // For tablet and desktop - add proper layout constraints
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Container(
          width: ResponsiveHelper.getMaxContentWidth(),
          child: ResponsiveHelper.shouldShowSidebar() && showSidebar && sidebar != null
              ? Row(
                  children: [
                    // Sidebar
                    Container(
                      width: ResponsiveHelper.getSidebarWidth(),
                      child: sidebar!,
                    ),
                    // Main content
                    Expanded(child: child),
                  ],
                )
              : child,
        ),
      ),
    );
  }
}
