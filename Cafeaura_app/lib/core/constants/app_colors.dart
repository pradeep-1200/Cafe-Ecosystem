import 'package:flutter/material.dart';

class AppColors {
  // Primary Orange Palette
  static const Color primary = Color(0xFFFF6B35);
  static const Color primaryLight = Color(0xFFFF8A5B);
  static const Color primaryDark = Color(0xFFE85A2B);
  static const Color primaryExtraLight = Color(0xFFFFF4F1);
  
  // Secondary Colors
  static const Color secondary = Color(0xFFF7931E);
  static const Color accent = Color(0xFFFFB347);
  static const Color orangeGlow = Color(0xFFFF9F66);
  
  // Black Palette
  static const Color black = Color(0xFF0A0A0A);
  static const Color blackLight = Color(0xFF1A1A1A);
  static const Color blackMedium = Color(0xFF2D2D2D);
  static const Color blackSoft = Color(0xFF3D3D3D);
  
  // White Palette
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFFDFDFD);
  static const Color whiteDark = Color(0xFFF8F8F8);
  static const Color whiteSmoke = Color(0xFFF5F5F5);
  static const Color cream = Color(0xFFFFFBF7);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF0A0A0A);
  static const Color textSecondary = Color(0xFF4A4A4A);
  static const Color textHint = Color(0xFF8A8A8A);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color textOnOrange = Color(0xFFFFFFFF);
  
  // Background Colors
  static const Color background = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFF0A0A0A);
  static const Color backgroundGrey = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1A1A1A);
  
  // Status Colors
  static const Color success = Color(0xFF34D399);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFFFB347);
  static const Color info = Color(0xFF60A5FA);
  
  // Neutral Greys
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF4F4F5);
  static const Color grey200 = Color(0xFFE4E4E7);
  static const Color grey300 = Color(0xFFD4D4D8);
  static const Color grey400 = Color(0xFFA1A1AA);
  static const Color grey500 = Color(0xFF71717A);
  static const Color grey600 = Color(0xFF52525B);
  static const Color grey700 = Color(0xFF3F3F46);
  static const Color grey800 = Color(0xFF27272A);
  static const Color grey900 = Color(0xFF18181B);
  
  // Advanced Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF6B35), Color(0xFFF7931E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF0A0A0A), Color(0xFF2D2D2D)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient lightGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF8F8F8)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  // Shadow Colors
  static const Color shadowLight = Color(0x0A000000);
  static const Color shadowMedium = Color(0x1A000000);
  static const Color shadowDark = Color(0x40000000);
  static const Color shadowOrange = Color(0x26FF6B35);
  
  // Border Colors
  static const Color borderLight = Color(0xFFEFEFEF);
  static const Color borderMedium = Color(0xFFDDDDDD);
  static const Color borderDark = Color(0xFFBBBBBB);
}
