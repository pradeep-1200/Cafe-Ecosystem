import 'package:cafeaura/services/payment_service.dart';
import 'package:cafeaura/services/razorpay_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/secure_logger.dart';
import '../features/navigation/controllers/navigation_controller.dart';
import '../features/home/controllers/home_controller.dart';
import '../features/home/screens/home_screen.dart';
import 'order_history_screen.dart';
import 'profile_screen.dart';
//import '../services/firebase_service.dart';
//import 'bill_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> 
    with TickerProviderStateMixin, WidgetsBindingObserver {
  
  int _currentIndex = 0;
  late AnimationController _rippleController;
  RazorpayService razorpayService = RazorpayService();
  PaymentService paymentService = PaymentService();
  
  // Auto-hide navigation variables
  bool _showBottomNav = true;
  bool _isThreeButtonNavigation = false;
  bool _isLayoutComplete = false;
  
  final List<Widget> _screens = [
    const HomeScreen(),
    const OrderHistoryScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    WidgetsBinding.instance.addObserver(this);
    
    // Delay navigation detection until after layout
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _detectNavigationType();
        setState(() {
          _isLayoutComplete = true;
        });
      }
    });
  }

  // Safe navigation type detection
  void _detectNavigationType() {
    if (!mounted) return;
    
    try {
      final mediaQuery = MediaQuery.of(context);
      final bottomPadding = mediaQuery.viewPadding.bottom;
      
      setState(() {
        _isThreeButtonNavigation = bottomPadding > 40.0;
      });
      
      SecureLogger.debug('Navigation Type: ${_isThreeButtonNavigation ? "Three-Button" : "Gesture"}');
      SecureLogger.debug('Bottom Padding: $bottomPadding');
    } catch (e) {
      SecureLogger.error('Error detecting navigation type', e);
    }
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    // Re-detection after layout changes
    if (_isLayoutComplete) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _detectNavigationType();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<NavigationController, HomeController>(
      builder: (context, navController, homeController, child) {
        // Sync local state with navigation controller
        if (_currentIndex != navController.currentIndex) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _currentIndex = navController.currentIndex;
              });
            }
          });
        }
        
        return Scaffold(
          backgroundColor: AppColors.background,
          resizeToAvoidBottomInset: false,
          
          // ✅ FIXED: AppBar only on Home tab (index 0)
          appBar: _currentIndex == 0 ? _buildSafeAppBar(context, navController, homeController) : null,
          
          // Layout-safe body
          body: _buildSafeBody(),
          
          // Layout-safe bottom navigation
          bottomNavigationBar: _buildSafeBottomNavigation(navController),
        );
      },
    );
  }

  // ✅ FIXED: Safe AppBar with correct controller types
  PreferredSizeWidget _buildSafeAppBar(
    BuildContext context, 
    NavigationController navController, 
    HomeController homeController  // ✅ FIXED: Correct type
  ) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(70),
      child: Container(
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
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          automaticallyImplyLeading: false,
          
          title: Container(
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
              onChanged: (query) {
                try {
                  homeController.searchProducts(query); // ✅ FIXED: Use homeController
                } catch (e) {
                  SecureLogger.error('Search error', e);
                }
              },
            ),
          ),
          
          actions: [
            // ✅ FIXED: Wishlist button using homeController
            Container(
              margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
              width: 36,
              height: 36,
              child: badges.Badge(
                badgeContent: Text(
                  '${homeController.wishlist.length}', // ✅ FIXED: homeController
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                badgeStyle: badges.BadgeStyle(
                  badgeColor: Colors.pink.shade400,
                  padding: const EdgeInsets.all(6),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _isLayoutComplete ? () {
                      _rippleController.forward().then((_) => _rippleController.reset());
                      _showWishlistBottomSheet(context, homeController); // ✅ FIXED
                    } : null,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.pink.shade400, Colors.pink.shade600],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.favorite_rounded, size: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            
            // ✅ FIXED: Cart button using homeController
            Container(
              margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
              width: 36,
              height: 36,
              child: badges.Badge(
                badgeContent: Text(
                  '${homeController.cartItemCount}', // ✅ FIXED: homeController
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                badgeStyle: badges.BadgeStyle(
                  badgeColor: AppColors.error,
                  padding: const EdgeInsets.all(6),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _isLayoutComplete ? () {
                      _rippleController.forward().then((_) => _rippleController.reset());
                      _showCartBottomSheet(context, homeController); // ✅ FIXED
                    } : null,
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
            ),
          ],
        ),
      ),
    );
  }

  // Layout-safe body with scroll detection
  Widget _buildSafeBody() {
    return NotificationListener<UserScrollNotification>(
      onNotification: (notification) {
        if (!_isLayoutComplete || !_isThreeButtonNavigation) return false;
        
        try {
          if (notification.direction == ScrollDirection.reverse) {
            if (_showBottomNav) {
              setState(() {
                _showBottomNav = false;
              });
            }
          } else if (notification.direction == ScrollDirection.forward) {
            if (!_showBottomNav) {
              setState(() {
                _showBottomNav = true;
              });
            }
          }
        } catch (e) {
          SecureLogger.error('Scroll notification error', e);
        }
        return false;
      },
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height - 
               MediaQuery.of(context).padding.top - 
               (_currentIndex == 0 ? 70 : 0) - // AppBar height only on Home tab
               (_showBottomNav ? 80 : 20), // Dynamic bottom nav height
        child: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
      ),
    );
  }

  // Layout-safe bottom navigation
  Widget _buildSafeBottomNavigation(NavigationController navController) {
    return Visibility(
      visible: _showBottomNav,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: _showBottomNav ? 1.0 : 0.0,
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Colors.white.withOpacity(0.95)],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
            border: Border.all(color: AppColors.primary.withOpacity(0.1), width: 1),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.15),
                blurRadius: 30,
                offset: const Offset(0, -10),
                spreadRadius: 5,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSafeNavItem(Icons.home_rounded, 'Home', 0, navController),
                _buildSafeNavItem(Icons.receipt_long_rounded, 'Orders', 1, navController),
                _buildSafeNavItem(Icons.person_rounded, 'Profile', 2, navController),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Layout-safe navigation item
  Widget _buildSafeNavItem(IconData icon, String label, int index, NavigationController navController) {
    final isActive = _currentIndex == index;
    
    return SizedBox(
      width: 65,
      height: 60,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _isLayoutComplete ? () {
            setState(() {
              _currentIndex = index;
            });
            navController.setCurrentIndex(index);
            HapticFeedback.lightImpact();
            
            if (_isThreeButtonNavigation && !_showBottomNav) {
              setState(() {
                _showBottomNav = true;
              });
            }
          } : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isActive 
                      ? AppColors.primaryGradient
                      : LinearGradient(
                          colors: [AppColors.grey100, AppColors.grey50],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 6),
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: isActive ? Colors.white : AppColors.textSecondary,
                ),
              ),
              
              const SizedBox(height: 4),
              
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? AppColors.primary : AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ FIXED: Wishlist bottom sheet with full functionality like cart
  void _showWishlistBottomSheet(BuildContext context, HomeController homeController) {
    if (!_isLayoutComplete) return;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      enableDrag: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.background, Colors.white],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 45,
                height: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.pink.shade400, Colors.pink.shade600]),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'My Wishlist',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (homeController.wishlist.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          // Clear wishlist
                          for (var product in [...homeController.wishlist]) {
                            homeController.removeFromWishlist(product);
                          }
                          setState(() {}); // Refresh bottom sheet UI
                        },
                        child: Text(
                          'Clear All',
                          style: GoogleFonts.poppins(
                            color: Colors.pink.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Wishlist Items or Empty State
              Expanded(
                child: homeController.wishlist.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.favorite_border_rounded,
                              size: 60,
                              color: Colors.pink.shade400,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Your wishlist is empty',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Add items you love to your wishlist',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: homeController.wishlist.length,
                        itemBuilder: (context, index) {
                          final product = homeController.wishlist[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.pink.withOpacity(0.1)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.pink.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Product Image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: CachedNetworkImage(
                                    imageUrl: product.imageUrl,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) => Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(Icons.fastfood, color: Colors.grey),
                                    ),
                                  ),
                                ),
                                
                                const SizedBox(width: 16),
                                
                                // Product Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        product.description,
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.star_rounded,
                                            size: 16,
                                            color: Colors.amber.shade600,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${product.rating}',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Text(
                                            homeController.formatPrice(product.price),
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.pink.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                
                                const SizedBox(width: 8),
                                
                                // Action Buttons
                                Column(
                                  children: [
                                    // Remove from Wishlist Button
                                    InkWell(
                                      onTap: () {
                                        homeController.removeFromWishlist(product);
                                        setState(() {}); // Refresh bottom sheet UI
                                      },
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.pink.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.favorite_rounded,
                                          size: 20,
                                          color: Colors.pink.shade600,
                                        ),
                                      ),
                                    ),
                                    
                                    const SizedBox(height: 12),
                                    
                                    // Add to Cart Button
                                    InkWell(
                                      onTap: () {
                                        homeController.addToCart(product);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '${product.name} added to cart!',
                                              style: GoogleFonts.poppins(),
                                            ),
                                            backgroundColor: AppColors.primary,
                                            duration: const Duration(seconds: 2),
                                          ),
                                        );
                                      },
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          gradient: AppColors.primaryGradient,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(
                                          Icons.add_shopping_cart_rounded,
                                          size: 20,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ UPDATED: Using extracted CartBottomSheet widget
  void _showCartBottomSheet(BuildContext context, HomeController homeController) {
    if (!_isLayoutComplete) return;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      enableDrag: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.background, Colors.white],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 45,
                height: 4,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Shopping Cart',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (homeController.cartItems.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          homeController.clearCart();
                          setState(() {}); // Refresh bottom sheet UI
                        },
                        child: Text(
                          'Clear All',
                          style: GoogleFonts.poppins(
                            color: Colors.red.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Cart Items or Empty State
              Expanded(
                child: homeController.cartItems.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shopping_cart_outlined,
                              size: 60,
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Your cart is empty',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: homeController.cartItems.length,
                        cacheExtent: 100,
                        itemBuilder: (context, index) {
                          final cartItem = homeController.cartItems[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Product Image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: CachedNetworkImage(
                                    imageUrl: cartItem.product.imageUrl,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) => Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(Icons.fastfood, color: Colors.grey),
                                    ),
                                  ),
                                ),
                                
                                const SizedBox(width: 16),
                                
                                // Product Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cartItem.product.name,
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        cartItem.product.description,
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            homeController.formatPrice(cartItem.product.price),
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          Text(
                                            'Total: ${homeController.formatPrice(cartItem.totalPrice)}',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                
                                const SizedBox(width: 8),
                                
                                // Quantity Controls and Delete
                                Column(
                                  children: [
                                    // Delete Button
                                    InkWell(
                                      onTap: () {
                                        // ✅ FIXED: Pass Product object, not String ID
                                        homeController.removeFromCart(cartItem.product);
                                        setState(() {}); // Refresh bottom sheet UI
                                      },
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.delete_outline,
                                          size: 20,
                                          color: Colors.red.shade600,
                                        ),
                                      ),
                                    ),
                                    
                                    const SizedBox(height: 12),
                                    
                                    // Quantity Controls
                                    Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withOpacity(0.05),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.primary.withOpacity(0.2),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          // Minus Button
                                          InkWell(
                                            onTap: () {
                                              // ✅ FIXED: Pass Product object, not String ID
                                              homeController.decrementCartItem(cartItem.product);
                                              setState(() {}); // Refresh bottom sheet UI
                                            },
                                            borderRadius: BorderRadius.circular(8),
                                            child: Container(
                                              width: 32,
                                              height: 32,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: AppColors.primary.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Icon(
                                                Icons.remove,
                                                size: 18,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ),
                                          
                                          // Quantity Display
                                          Container(
                                            constraints: const BoxConstraints(minWidth: 40),
                                            alignment: Alignment.center,
                                            padding: const EdgeInsets.symmetric(horizontal: 12),
                                            child: Text(
                                              '${cartItem.quantity}',
                                              style: GoogleFonts.poppins(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ),
                                          
                                          // Plus Button
                                          InkWell(
                                            onTap: () {
                                              // ✅ FIXED: Pass Product object, not String ID
                                              homeController.incrementCartItem(cartItem.product);
                                              setState(() {}); // Refresh bottom sheet UI
                                            },
                                            borderRadius: BorderRadius.circular(8),
                                            child: Container(
                                              width: 32,
                                              height: 32,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                gradient: AppColors.primaryGradient,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Icon(
                                                Icons.add,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              
              // Cart Summary and Checkout
              if (homeController.cartItems.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Order Summary
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.1),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Items (${homeController.cartItemCount})',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  homeController.formattedCartTotal,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  homeController.formatPrice(homeController.cartTotal),
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Checkout Button
                      SizedBox(
                        width: double.infinity,
                        height: 56, // Fixed height for better touch target
                        child: ElevatedButton(
                          onPressed: () async {
                            // Close cart bottom sheet
                            SharedPreferences pref = await SharedPreferences.getInstance();
                            String userId = pref.getString("user_Id").toString();
                            // razorpayService.startPayment(
                            //   amount: homeController.cartTotal,
                            //   item: homeController.cartItems, 
                            //   userId: userId,
                            //   paymentId: "", 
                            //   onSuccess: (ordId) {
                            //     print("Payment success! Order ID: $ordId");
                            //   },
                            //   onError: (error) {
                            //     print("Payment failed: $error");
                            //   }, 
                            //   context: context
                            // );

                            razorpayService.simulatePayment(
                              amount: homeController.cartTotal,
                              item: homeController.cartItems, 
                              userId: userId,
                              paymentId: "", 
                              onSuccess: (paymentId) {
                                print("Payment success! Order ID: $paymentId");
                                paymentService.afterPaymentSuccess(paymentId, homeController.cartTotal, homeController.cartItems, homeController.cartItemCount, userId);
                              },
                              onError: (error) {
                                print("Payment failed: $error");
                              }, 
                              context: context
                            );
                            
                            // Navigate to Payment Screen with cart data
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (context) => PaymentScreen(
                            //       cartItems: homeController.cartItems,
                            //       total: homeController.cartTotal,
                            //     ),
                            //   ),
                            // );
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ).copyWith(
                            backgroundColor: MaterialStateProperty.all(Colors.transparent),
                            shadowColor: MaterialStateProperty.all(Colors.transparent),
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.payment_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Proceed to Pay',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }


  @override
  void dispose() {
    _rippleController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
