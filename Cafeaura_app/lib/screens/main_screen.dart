import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../features/streak/controllers/streak_controller.dart';
import '../features/auth/service/firebaseAuth_service.dart';
import '../services/razorpay_service.dart';
import '../services/payment_service.dart';
import '../services/firebase_service.dart';
import 'order_history_screen.dart';
import 'profile_screen.dart';
import 'order_qr_screen.dart';
import 'streak_splash_screen.dart';

// ✅ UPDATED: WishlistScreen without ratings
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeController>(
      builder: (context, homeController, child) {
        return homeController.wishlist.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.pink.shade100,
                            Colors.pink.shade200,
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.favorite_border,
                        size: 60,
                        color: Colors.pink.shade400,
                      ),
                    ),
                    const SizedBox(height: 24),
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
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.pink.shade400, Colors.pink.shade600],
                        ),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Text(
                        'Start Shopping',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: homeController.wishlist.length,
                itemBuilder: (context, index) {
                  final product = homeController.wishlist[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.pink.shade100),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.pink.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CachedNetworkImage(
                            imageUrl: product.imageUrl,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                            errorWidget: (context, url, error) => Container(
                              width: 70,
                              height: 70,
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.fastfood, color: Colors.grey),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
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
                              // ✅ UPDATED: Show offer price if available, remove ratings
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (product.hasOffer && product.offerPrice > 0) ...[
                                    // Show original price with line-through
                                    Text(
                                      '₹${product.price.toStringAsFixed(0)}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppColors.textPrimary.withOpacity(0.85),
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.lineThrough,
                                        decorationColor: AppColors.textPrimary.withOpacity(0.85),
                                        decorationThickness: 2,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    // Show offer price
                                    Text(
                                      '₹${product.offerPrice.toStringAsFixed(0)}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF00C853), // Bright green
                                      ),
                                    ),
                                  ] else ...[
                                    // Show regular price
                                    Text(
                                      '₹${product.price.toStringAsFixed(0)}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.pink.shade600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          children: [
                            // Remove from wishlist
                            InkWell(
                              onTap: () => homeController.removeFromWishlist(product),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.pink.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.pink.shade200),
                                ),
                                child: Icon(
                                  Icons.favorite,
                                  size: 20,
                                  color: Colors.pink.shade600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Add to cart
                            InkWell(
                              onTap: () {
                                homeController.addToCart(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        Icon(Icons.check_circle, color: Colors.white),
                                        const SizedBox(width: 8),
                                        Text('Added to cart!'),
                                      ],
                                    ),
                                    backgroundColor: Colors.green.shade600,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    margin: const EdgeInsets.all(16),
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
                                child: Icon(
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
              );
      },
    );
  }
}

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
  FirebaseService firebaseService = FirebaseService();
  bool _isThreeButtonNavigation = false;
  bool _isLayoutComplete = false;
  static const Color darkOrange = Color(0xFFFF8C00);

  final List<Widget> _screens = [
    const HomeScreen(),
    const OrderHistoryScreen(),
    const WishlistScreen(),
    const ProfileScreen(),
  ];

  final List<String> _screenTitles = [
    '',
    'My Orders',
    'My Wishlist',
    'Profile',
  ];

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    WidgetsBinding.instance.addObserver(this);
    _debugUserIdAndOrders();
    _fixUserIdTemporarily();
    _checkUserService();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _detectNavigationType();
        setState(() {
          _isLayoutComplete = true;
        });
        final streakController = Provider.of<StreakController>(context, listen: false);
        streakController.loadStreak();
      }
    });
  }

  Future<void> _fixUserIdTemporarily() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    String currentUserId = pref.getString("user_Id") ?? "";
    if (currentUserId == "-" || currentUserId.isEmpty) {
      String newUserId = "user_${DateTime.now().millisecondsSinceEpoch}";
      await pref.setString("user_Id", newUserId);
      print("🔧 Temporarily fixed user_Id to: $newUserId");
    }
  }

  Future<void> _debugUserIdAndOrders() async {
    await firebaseService.debugUserIdStatus();
  }

  Future<void> _checkUserService() async {
    UserService userService = UserService();
    await userService.debugCurrentUserId();
  }

  void _detectNavigationType() {
    if (!mounted) return;
    try {
      final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
      setState(() {
        _isThreeButtonNavigation = bottomPadding > 0 && bottomPadding < 40;
      });
      SecureLogger.debug(
          'Navigation Type: ${_isThreeButtonNavigation ? "Three-Button" : "Gesture"}');
      SecureLogger.debug('Bottom Padding: $bottomPadding');
    } catch (e) {
      SecureLogger.error('Error detecting navigation type', e);
    }
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (_isLayoutComplete) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _detectNavigationType();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<NavigationController, HomeController, StreakController>(
      builder: (context, navController, homeController, streakController, child) {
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
          appBar: _buildOptimizedAppBar(context, navController, homeController, streakController),
          body: _buildOptimizedBody(),
          bottomNavigationBar: _buildOptimizedBottomNavigation(navController, homeController),
          extendBody: false,
        );
      },
    );
  }

  PreferredSizeWidget _buildOptimizedAppBar(
    BuildContext context,
    NavigationController navController,
    HomeController homeController,
    StreakController streakController,
  ) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(70),
      child: Container(
        color: AppColors.background,
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          automaticallyImplyLeading: false,
          title: _currentIndex == 0
              ? Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.primary.withOpacity(0.1), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    style: GoogleFonts.poppins(
                        fontSize: 14, color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search for coffee, food...',
                      hintStyle: GoogleFonts.poppins(
                          fontSize: 14, color: AppColors.textHint),
                      prefixIcon: Container(
                        width: 35,
                        height: 35,
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.search_rounded,
                            size: 18, color: Colors.white),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 16),
                    ),
                    onChanged: (query) {
                      try {
                        homeController.searchProducts(query); // Controller will handle trimming
                      } catch (e) {
                        SecureLogger.error('Search error', e);
                      }
                    },
                  ),
                )
              : _buildScreenTitle(),
          actions: [
            if (_currentIndex == 0) ...[
              _buildStreakButton(streakController),
              Container(
                margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
                width: 36,
                height: 36,
                child: badges.Badge(
                  badgeContent: Text(
                    '${homeController.cartItemCount}',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  badgeStyle: badges.BadgeStyle(
                    badgeColor: AppColors.error,
                    padding: const EdgeInsets.all(4),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _isLayoutComplete
                          ? () {
                              _showCartBottomSheet(context, homeController);
                            }
                          : null,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [darkOrange, darkOrange.withOpacity(0.8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.shopping_cart_rounded,
                            size: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ] else if (_currentIndex == 2) ...[
              Consumer<HomeController>(
                builder: (context, homeController, _) {
                  if (homeController.wishlist.isNotEmpty) {
                    return Container(
                      margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.pink.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.pink.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite,
                            size: 16,
                            color: Colors.pink.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${homeController.wishlist.length}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.pink.shade600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildScreenTitle() {
    if (_currentIndex == 1) {
      return Row(
        children: [
          Icon(
            Icons.receipt_long_rounded,
            color: AppColors.primary,
            size: 28,
          ),
          const SizedBox(width: 12),
          Text(
            _screenTitles[_currentIndex],
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      );
    } else if (_currentIndex == 2) {
      return Row(
        children: [
          Icon(
            Icons.favorite_rounded,
            color: Colors.pink.shade600,
            size: 28,
          ),
          const SizedBox(width: 12),
          Text(
            _screenTitles[_currentIndex],
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      );
    } else {
      return Text(
        _screenTitles[_currentIndex],
        style: GoogleFonts.poppins(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      );
    }
  }

  Widget _buildStreakButton(StreakController streakController) {
    if (streakController.isLoading) {
      return Container(
        margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
        width: 36,
        height: 36,
        child: Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
      width: 36,
      height: 36,
      child: badges.Badge(
        showBadge: streakController.currentStreak > 0,
        badgeContent: Text(
          '${streakController.currentStreak}',
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        badgeStyle: badges.BadgeStyle(
          badgeColor: streakController.streakColor,
          padding: const EdgeInsets.all(4),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              _showStreakDialog(context, streakController);
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: streakController.hasStreak
                      ? [streakController.streakColor, streakController.streakColor.withOpacity(0.8)]
                      : [Colors.grey.shade300, Colors.grey.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: streakController.hasStreak
                    ? [
                        BoxShadow(
                          color: streakController.streakColor.withOpacity(streakController.glowIntensity),
                          blurRadius: 8,
                          offset: const Offset(0, 0),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Icon(
                  Icons.local_fire_department_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptimizedBody() {
    return IndexedStack(
      index: _currentIndex,
      children: _screens,
    );
  }

  Widget _buildOptimizedBottomNavigation(NavigationController navController, HomeController homeController) {
    return Container(
      height: 80,
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          navController.setCurrentIndex(index);
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Wishlist'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  // ✅ FIXED: Working Proceed to Pay button
  void _showCartBottomSheet(BuildContext context, HomeController homeController) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 380;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      enableDrag: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          height: screenSize.height * 0.8,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Shopping Cart',
                      style: GoogleFonts.poppins(
                        fontSize: isSmallScreen ? 20 : 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (homeController.cartItems.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          homeController.clearCart();
                          setState(() {});
                        },
                        child: Text(
                          'Clear All',
                          style: GoogleFonts.poppins(
                            color: Colors.red.shade600,
                            fontWeight: FontWeight.w600,
                            fontSize: isSmallScreen ? 12 : 14,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Cart Items
              Expanded(
                child: homeController.cartItems.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: isSmallScreen ? 70 : 80,
                              height: isSmallScreen ? 70 : 80,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient.scale(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.shopping_cart_outlined,
                                size: isSmallScreen ? 35 : 40,
                                color: AppColors.primary,
                              ),
                            ),
                            SizedBox(height: isSmallScreen ? 16 : 20),
                            Text(
                              'Your cart is empty',
                              style: GoogleFonts.poppins(
                                fontSize: isSmallScreen ? 16 : 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: homeController.cartItems.length,
                        itemBuilder: (context, index) {
                          final cartItem = homeController.cartItems[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CachedNetworkImage(
                                    imageUrl: cartItem.product.imageUrl,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) => Container(
                                      width: 60,
                                      height: 60,
                                      color: Colors.grey.shade200,
                                      child: const Icon(Icons.fastfood),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cartItem.product.name,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      // ✅ Show effective price (offer or regular)
                                      Text(
                                        '₹${cartItem.product.effectivePrice.toStringAsFixed(0)}',
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: cartItem.product.hasOffer 
                                              ? const Color(0xFF00C853) 
                                              : AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: () {
                                        homeController.decrementCartItem(cartItem.product);
                                        setState(() {});
                                      },
                                      icon: Icon(
                                        Icons.remove,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    Text(
                                      '${cartItem.quantity}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        homeController.incrementCartItem(cartItem.product);
                                        setState(() {});
                                      },
                                      icon: Icon(
                                        Icons.add,
                                        color: AppColors.primary,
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

              // ✅ FIXED: Working checkout section
              if (homeController.cartItems.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Colors.grey.shade200)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: GoogleFonts.poppins(
                              fontSize: isSmallScreen ? 16 : 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            homeController.formattedCartTotal,
                            style: GoogleFonts.poppins(
                              fontSize: isSmallScreen ? 16 : 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: isSmallScreen ? 48 : 56,
                        child: ElevatedButton(
                          // ✅ FIXED: Working onPressed
                          onPressed: () async {
                            // Show loading dialog
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => AlertDialog(
                                content: Row(
                                  children: [
                                    CircularProgressIndicator(color: AppColors.primary),
                                    const SizedBox(width: 16),
                                    Text('Processing payment...'),
                                  ],
                                ),
                              ),
                            );

                            try {
                              SharedPreferences pref = await SharedPreferences.getInstance();
                              String userId = pref.getString("user_Id") ?? "";

                              await razorpayService.simulatePayment(
                                amount: homeController.cartTotal,
                                item: homeController.cartItems,
                                userId: userId,
                                paymentId: "",
                                onSuccess: (paymentId) async {
                                  try {
                                    print("✅ Cart Payment Success! Payment ID: $paymentId");
                                    String orderId = await paymentService.afterPaymentSuccess(
                                      paymentId,
                                      homeController.cartTotal,
                                      homeController.cartItems,
                                      homeController.cartItemCount,
                                      userId
                                    );

                                    // ✅ UPDATE STREAK AFTER SUCCESSFUL CART PAYMENT
                                    final streakController = Provider.of<StreakController>(context, listen: false);
                                    final streakResult = await streakController.updateStreakAfterPurchase();
                                    final newStreak = streakResult['streak'];
                                    final shouldShowSplash = streakResult['showSplash'];

                                    final order = await firebaseService.getOrderById(orderId);

                                    if (order != null) {
                                      Navigator.pop(context); // Close loading dialog
                                      Navigator.pop(context); // Close cart sheet
                                      homeController.clearCart(); // Clear cart after successful payment

                                      // ✅ SHOW STREAK SPLASH IF NEEDED FOR CART PAYMENT
                                      if (shouldShowSplash && newStreak > 0) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => StreakSplashScreen(
                                              streakCount: newStreak,
                                              onComplete: () {
                                                streakController.markSplashShown();
                                                Navigator.pop(context); // Close splash
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => OrderQRScreen(order: order),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        );
                                      } else {
                                        // No splash needed, go directly to QR screen
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => OrderQRScreen(order: order),
                                          ),
                                        );
                                      }
                                    } else {
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Order created but could not load details'),
                                          backgroundColor: Colors.orange,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error processing order: $e'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                onError: (error) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Payment failed: $error'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                },
                                context: context,
                              );
                            } catch (e) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.payment_rounded,
                                    color: Colors.white,
                                    size: isSmallScreen ? 20 : 22,
                                  ),
                                  SizedBox(width: isSmallScreen ? 8 : 12),
                                  Text(
                                    'Proceed to Pay',
                                    style: GoogleFonts.poppins(
                                      fontSize: isSmallScreen ? 16 : 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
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

  void _showStreakDialog(BuildContext context, StreakController streakController) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.local_fire_department, color: streakController.streakColor),
            const SizedBox(width: 8),
            Text(
              'Your Streak',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [streakController.streakColor, streakController.streakColor.withOpacity(0.7)],
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${streakController.currentStreak}',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              streakController.currentStreak == 0
                  ? 'Start your streak today!'
                  : 'Keep the streak going!',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }
}
