import 'package:flutter/material.dart';
import 'app_colors.dart';

ThemeData appTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,

  // Color Scheme - Cream theme to match user app
  colorScheme: ColorScheme.light(
    primary: AppColors.primaryOrange,
    secondary: AppColors.lightOrange,
    surface: AppColors.cardBackground,
    background: AppColors.scaffoldBackground,
    onPrimary: AppColors.onPrimaryText,
    onSurface: AppColors.primaryText,
    onBackground: AppColors.primaryText,
    onSecondary: AppColors.onPrimaryText,
    tertiary: AppColors.accentOrange,
    surfaceVariant: AppColors.offWhite,
  ),

  scaffoldBackgroundColor: AppColors.scaffoldBackground,

  // Text Theme - Clean and modern
  textTheme: const TextTheme(
    displayLarge: TextStyle(
      fontSize: 32.0,
      fontWeight: FontWeight.bold,
      color: AppColors.primaryText,
      letterSpacing: -0.5,
    ),
    titleLarge: TextStyle(
      fontSize: 22.0,
      fontWeight: FontWeight.w700,
      color: AppColors.primaryText,
    ),
    titleMedium: TextStyle(
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      color: AppColors.primaryText,
    ),
    bodyLarge: TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.w400,
      color: AppColors.primaryText,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontSize: 14.0,
      fontWeight: FontWeight.w400,
      color: AppColors.secondaryText,
      height: 1.4,
    ),
    labelLarge: TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      color: AppColors.onPrimaryText,
    ),
  ),

  // ElevatedButton Theme - Orange to match user app
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primaryOrange,
      foregroundColor: AppColors.onPrimaryText,
      elevation: 2,
      shadowColor: AppColors.primaryOrange.withOpacity(0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 28),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),

  // AppBar Theme - Cream background
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.scaffoldBackground,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    shadowColor: AppColors.lightShadow,
    iconTheme: IconThemeData(color: AppColors.primaryText),
    titleTextStyle: TextStyle(
      fontSize: 20.0,
      fontWeight: FontWeight.w700,
      color: AppColors.primaryText,
    ),
  ),

  // Card Theme - White cards with soft shadows
  cardTheme: CardThemeData(
    color: AppColors.cardBackground,
    elevation: 3,
    shadowColor: AppColors.cardShadow,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
  ),

  // Bottom Navigation Bar Theme - White background like user app
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: AppColors.cardBackground,
    selectedItemColor: AppColors.primaryOrange,
    unselectedItemColor: AppColors.secondaryText,
    type: BottomNavigationBarType.fixed,
    elevation: 8,
    selectedLabelStyle: TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 12,
    ),
    unselectedLabelStyle: TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 11,
    ),
  ),

  // FloatingActionButton Theme
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: AppColors.primaryOrange,
    foregroundColor: AppColors.onPrimaryText,
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(25)),
    ),
  ),

  // Input Decoration Theme
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surfaceColor,
    hintStyle: const TextStyle(color: AppColors.secondaryText),
    labelStyle: const TextStyle(color: AppColors.secondaryText),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(25.0),
      borderSide: const BorderSide(color: AppColors.mediumGray),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(25.0),
      borderSide: const BorderSide(color: AppColors.mediumGray),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(25.0),
      borderSide: const BorderSide(color: AppColors.primaryOrange, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
  ),

  // Chip Theme
  chipTheme: const ChipThemeData(
    backgroundColor: AppColors.lightGray,
    labelStyle: TextStyle(color: AppColors.primaryText),
    selectedColor: AppColors.primaryOrange,
    disabledColor: AppColors.mediumGray,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(25)),
    ),
  ),

  // Divider Theme
  dividerColor: AppColors.mediumGray,

  // Icon Theme
  iconTheme: const IconThemeData(
    color: AppColors.primaryText,
  ),
);
