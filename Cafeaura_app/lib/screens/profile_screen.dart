import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart'; 
import '../core/constants/app_colors.dart';
import '../features/auth/controllers/auth_controller.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/navigation/controllers/navigation_controller.dart'; 
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final isSmallScreen = screenWidth < 380;

    final horizontalPadding = isSmallScreen ? 16.0 : 20.0;
    final headerFontSize = isSmallScreen ? 20.0 : 24.0;
    final profileCardPadding = isSmallScreen ? 16.0 : 20.0;
    final avatarSize = isSmallScreen ? 60.0 : 80.0;
    final menuItemPadding = isSmallScreen ? 12.0 : 16.0;
    final buttonHeight = isSmallScreen ? 48.0 : 56.0;

    return Consumer<AuthController>(
      builder: (context, authController, child) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Container(
            width: double.infinity,
            // ✅ FIXED: Use EdgeInsets.only() to control top padding separately
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 10, // ✅ Reduced from +20 to +10
              left: horizontalPadding,
              right: horizontalPadding,
              bottom: horizontalPadding,
            ),
            child: Column(
              children: [
                // Header
                Row(
                  children: [
                    Icon(
                      Icons.person_rounded,
                      color: AppColors.primary,
                      size: isSmallScreen ? 24 : 28,
                    ),
                    SizedBox(width: isSmallScreen ? 8 : 12),
                    Expanded(
                      child: Text(
                        'Profile',
                        style: GoogleFonts.poppins(
                          fontSize: headerFontSize,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                // ✅ REDUCED: Smaller spacing after header
                SizedBox(height: isSmallScreen ? 16 : 24), // Changed from 24:32 to 16:24

                // Profile Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(profileCardPadding),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(isSmallScreen ? 16 : 20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: isSmallScreen ? 15 : 20,
                        offset: Offset(0, isSmallScreen ? 6 : 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Avatar
                      Container(
                        width: avatarSize,
                        height: avatarSize,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: isSmallScreen ? 1.5 : 2,
                          ),
                        ),
                        child: Icon(
                          Icons.person_rounded,
                          size: avatarSize * 0.5,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 12 : 16),

                      // User name
                      Text(
                        authController.userName ?? 'Welcome User',
                        style: GoogleFonts.poppins(
                          fontSize: isSmallScreen ? 16 : 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: isSmallScreen ? 4 : 6),

                      // User email
                      Text(
                        authController.userEmail ?? 'user@example.com',
                        style: GoogleFonts.poppins(
                          fontSize: isSmallScreen ? 12 : 14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // ✅ REDUCED: Smaller spacing after profile card
                SizedBox(height: isSmallScreen ? 20 : 28), // Changed from 24:32 to 20:28

                // Menu Items with proper navigation
                _buildResponsiveMenuItem(
                  icon: Icons.shopping_bag_outlined,
                  title: 'My Orders',
                  subtitle: 'Track your recent orders',
                  onTap: () {
                    // ✅ FIXED: Navigate to Order History
                    final navController = Provider.of<NavigationController>(context, listen: false);
                    navController.setCurrentIndex(1); // Orders tab
                  },
                  isSmallScreen: isSmallScreen,
                  menuItemPadding: menuItemPadding,
                ),
                SizedBox(height: isSmallScreen ? 12 : 16),

                _buildResponsiveMenuItem(
                  icon: Icons.favorite_outline,
                  title: 'Wishlist',
                  subtitle: 'Your favorite items',
                  onTap: () {
                    // ✅ FIXED: Show wishlist instruction
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(Icons.favorite, color: Colors.white),
                            SizedBox(width: 8),
                            Text('Tap the wishlist icon in the top right corner'),
                          ],
                        ),
                        backgroundColor: Colors.pink.shade400,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        margin: const EdgeInsets.all(16),
                      ),
                    );
                  },
                  isSmallScreen: isSmallScreen,
                  menuItemPadding: menuItemPadding,
                ),
                SizedBox(height: isSmallScreen ? 12 : 16),

                _buildResponsiveMenuItem(
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  subtitle: 'App preferences & settings',
                  onTap: () {
                    // ✅ FIXED: Navigate to Settings Screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  },
                  isSmallScreen: isSmallScreen,
                  menuItemPadding: menuItemPadding,
                ),
                // ✅ REDUCED: Smaller spacing before logout button
                SizedBox(height: isSmallScreen ? 28 : 40), // Changed from 32:48 to 28:40

                // Logout Button
                SizedBox(
                  width: double.infinity,
                  height: buttonHeight,
                  child: ElevatedButton(
                    onPressed: authController.isLoading ? null : () async {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 16),
                          ),
                          title: Text(
                            'Logout',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: isSmallScreen ? 16 : 18,
                            ),
                          ),
                          content: Text(
                            'Are you sure you want to logout?',
                            style: GoogleFonts.poppins(fontSize: isSmallScreen ? 14 : 16),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(
                                'Cancel',
                                style: GoogleFonts.poppins(
                                  color: AppColors.textSecondary,
                                  fontSize: isSmallScreen ? 12 : 14,
                                ),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                Navigator.pop(context);
                                await authController.logout();
                                if (context.mounted) {
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const LoginScreen(),
                                    ),
                                    (route) => false,
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              child: Text('Logout'),
                            ),
                          ],
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade50,
                      foregroundColor: Colors.red.shade600,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 16),
                        side: BorderSide(
                          color: Colors.red.shade200,
                          width: 1,
                        ),
                      ),
                    ),
                    child: authController.isLoading
                        ? SizedBox(
                            width: isSmallScreen ? 16 : 20,
                            height: isSmallScreen ? 16 : 20,
                            child: CircularProgressIndicator(
                              color: Colors.red.shade600,
                              strokeWidth: 2,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.logout_rounded,
                                size: isSmallScreen ? 16 : 20,
                                color: Colors.red.shade600,
                              ),
                              SizedBox(width: isSmallScreen ? 6 : 8),
                              Text(
                                'Logout',
                                style: GoogleFonts.poppins(
                                  fontSize: isSmallScreen ? 14 : 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red.shade600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                SizedBox(height: isSmallScreen ? 16 : 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildResponsiveMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isSmallScreen,
    required double menuItemPadding,
  }) {
    final iconSize = isSmallScreen ? 20.0 : 24.0;
    final containerSize = isSmallScreen ? 40.0 : 48.0;
    final titleFontSize = isSmallScreen ? 14.0 : 16.0;
    final subtitleFontSize = isSmallScreen ? 10.0 : 12.0;
    final borderRadius = isSmallScreen ? 12.0 : 16.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        padding: EdgeInsets.all(menuItemPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.05),
              blurRadius: isSmallScreen ? 8 : 10,
              offset: Offset(0, isSmallScreen ? 2 : 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: containerSize,
              height: containerSize,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(isSmallScreen ? 10 : 12),
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: iconSize,
              ),
            ),
            SizedBox(width: isSmallScreen ? 12 : 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: subtitleFontSize,
                      color: AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: isSmallScreen ? 14 : 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
