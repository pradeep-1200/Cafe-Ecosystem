import 'package:flutter/material.dart';
import 'dart:math' as math;

class ResponsiveHelper {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double blockSizeHorizontal;
  static late double blockSizeVertical;
  static late double safeAreaHorizontal;
  static late double safeAreaVertical;
  static late double safeBlockHorizontal;
  static late double safeBlockVertical;
  
  // Device type detection
  static bool isMobile = false;
  static bool isTablet = false;
  static bool isDesktop = false;
  
  // Orientation
  static bool isPortrait = false;
  static bool isLandscape = false;

  static void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
    blockSizeHorizontal = screenWidth / 100;
    blockSizeVertical = screenHeight / 100;
    
    safeAreaHorizontal = _mediaQueryData.padding.left + _mediaQueryData.padding.right;
    safeAreaVertical = _mediaQueryData.padding.top + _mediaQueryData.padding.bottom;
    safeBlockHorizontal = (screenWidth - safeAreaHorizontal) / 100;
    safeBlockVertical = (screenHeight - safeAreaVertical) / 100;
    
    // ✅ FIXED: Enhanced device type detection with overflow prevention
    if (screenWidth < 600) {
      isMobile = true;
      isTablet = false;
      isDesktop = false;
    } else if (screenWidth >= 600 && screenWidth < 1200) {
      isMobile = false;
      isTablet = true;
      isDesktop = false;
    } else {
      isMobile = false;
      isTablet = false;
      isDesktop = true;
    }
    
    // Orientation
    isPortrait = _mediaQueryData.orientation == Orientation.portrait;
    isLandscape = _mediaQueryData.orientation == Orientation.landscape;
  }

  // ✅ FIXED: Safe responsive width with overflow prevention
  static double width(double percentage) {
    return math.min(
      blockSizeHorizontal * percentage, 
      screenWidth * 0.95 // ✅ FIXED: Never use more than 95% of screen width
    ).clamp(0.0, screenWidth);
  }

  // ✅ FIXED: Safe responsive height with overflow prevention
  static double height(double percentage) {
    return math.min(
      blockSizeVertical * percentage, 
      screenHeight * 0.9 // ✅ FIXED: Never use more than 90% of screen height
    ).clamp(0.0, screenHeight);
  }

  // ✅ FIXED: Enhanced responsive font size with accessibility support
  static double fontSize(double size) {
    final scaleFactor = math.min(_mediaQueryData.textScaleFactor, 1.3);
    if (isMobile) {
      return (size * scaleFactor).clamp(8.0, 24.0); // ✅ FIXED: Clamped range
    } else if (isTablet) {
      return (size * 1.2 * scaleFactor).clamp(9.0, 26.0);
    } else {
      return (size * 1.4 * scaleFactor).clamp(10.0, 28.0);
    }
  }

  // ✅ FIXED: Safe spacing calculation
  static double spacing(double size) {
    if (isMobile) {
      return size.clamp(0.0, 40.0); // ✅ FIXED: Prevent excessive spacing
    } else if (isTablet) {
      return (size * 1.3).clamp(0.0, 50.0);
    } else {
      return (size * 1.6).clamp(0.0, 60.0);
    }
  }

  // ✅ FIXED: Perfect icon sizing with constraints
  static double iconSize(double size) {
    if (isMobile) {
      return size.clamp(12.0, 32.0); // ✅ FIXED: Reasonable icon size range
    } else if (isTablet) {
      return (size * 1.25).clamp(14.0, 36.0);
    } else {
      return (size * 1.5).clamp(16.0, 40.0);
    }
  }

  // ✅ FIXED: Grid columns with overflow consideration
  static int getGridColumns() {
    if (isMobile) {
      return isPortrait ? 2 : 3;
    } else if (isTablet) {
      return isPortrait ? 3 : 4;
    } else {
      return isPortrait ? 4 : 6;
    }
  }

  // ✅ FIXED: Safe max width calculation
  static double getMaxContentWidth() {
    if (isMobile) {
      return screenWidth * 0.95; // ✅ FIXED: 5% margin on mobile
    } else if (isTablet) {
      return math.min(screenWidth * 0.9, 800);
    } else {
      return math.min(screenWidth * 0.8, 1200);
    }
  }

  // Get sidebar width for desktop
  static double getSidebarWidth() {
    if (isDesktop) {
      return math.min(screenWidth * 0.25, 300);
    }
    return 0;
  }

  // Check if should show sidebar
  static bool shouldShowSidebar() {
    return isDesktop || (isTablet && isLandscape);
  }

  // ✅ FIXED: Safe border radius
  static double borderRadius(double radius) {
    if (isMobile) {
      return radius.clamp(0.0, 24.0); // ✅ FIXED: Prevent excessive border radius
    } else if (isTablet) {
      return (radius * 1.2).clamp(0.0, 28.0);
    } else {
      return (radius * 1.4).clamp(0.0, 32.0);
    }
  }

  // Device type as string
  static String get deviceType {
    if (isMobile) return 'Mobile';
    if (isTablet) return 'Tablet';
    return 'Desktop';
  }
}
