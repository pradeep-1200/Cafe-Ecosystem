import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../features/home/controllers/home_controller.dart';
import '../cart/cart_bottom_sheet.dart'; // Assuming path
import '../cart/wishlist_bottom_sheet.dart'; // New import

/// Custom AppBar widget for the home tab, handling search and action buttons.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final HomeController homeController;
  final Function() onNavigateToOrders;

  const CustomAppBar({
    super.key, 
    required this.homeController, 
    required this.onNavigateToOrders,
  });

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background,
            AppColors.background.withOpacity(0.95),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: _buildSearchField(context),
        actions: [
          _buildWishlistButton(context),
          _buildCartButton(context),
        ],
      ),
    );
  }

  /// Builds the search text field.
  Widget _buildSearchField(BuildContext context) {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.grey50.withOpacity(0.8),
            Colors.white.withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.1), width: 1.5),
      ),
      child: TextField(
        style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search for coffee, food...',
          hintStyle: GoogleFonts.poppins(fontSize: 14, color: AppColors.textHint),
          prefixIcon: Container(
            width: 35,
            height: 35,
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.search_rounded, size: 18, color: Colors.white),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
        onChanged: homeController.searchProducts, // Handles search query
      ),
    );
  }

  /// Builds the wishlist button with badge.
  Widget _buildWishlistButton(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
      width: 36,
      height: 36,
      child: badges.Badge(
        badgeContent: Text(
          '${homeController.wishlist.length}',
          style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        badgeStyle: badges.BadgeStyle(badgeColor: Colors.pink.shade400, padding: const EdgeInsets.all(6)),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => WishlistBottomSheet(homeController: homeController),
            ),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.pink.shade400, Colors.pink.shade600]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.favorite_rounded, size: 18, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the cart button with badge.
  Widget _buildCartButton(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
      width: 36,
      height: 36,
      child: badges.Badge(
        badgeContent: Text(
          '${homeController.cartItemCount}',
          style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        badgeStyle: badges.BadgeStyle(badgeColor: AppColors.error, padding: const EdgeInsets.all(6)),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => CartBottomSheet(
                homeController: homeController,
                onNavigateToOrders: onNavigateToOrders,
              ),
            ),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.shopping_cart_rounded, size: 18, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
