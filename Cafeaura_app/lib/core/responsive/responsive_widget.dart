import 'package:flutter/material.dart';
import 'responsive_helper.dart';

class ResponsiveWidget extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  final Widget? mobileLandscape;
  final Widget? tabletPortrait;

  const ResponsiveWidget({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.mobileLandscape,
    this.tabletPortrait,
  });

  @override
  Widget build(BuildContext context) {
    ResponsiveHelper.init(context);
    
    if (ResponsiveHelper.isDesktop && desktop != null) {
      return desktop!;
    }
    
    if (ResponsiveHelper.isTablet) {
      if (ResponsiveHelper.isPortrait && tabletPortrait != null) {
        return tabletPortrait!;
      }
      if (tablet != null) {
        return tablet!;
      }
    }
    
    if (ResponsiveHelper.isMobile) {
      if (ResponsiveHelper.isLandscape && mobileLandscape != null) {
        return mobileLandscape!;
      }
      return mobile;
    }
    
    return mobile;
  }
}

// Extension for easy responsive values
extension ResponsiveExtension on num {
  double get w => ResponsiveHelper.width(toDouble());
  double get h => ResponsiveHelper.height(toDouble());
  double get sp => ResponsiveHelper.fontSize(toDouble());
  double get r => ResponsiveHelper.borderRadius(toDouble());
  double get s => ResponsiveHelper.spacing(toDouble());
}
