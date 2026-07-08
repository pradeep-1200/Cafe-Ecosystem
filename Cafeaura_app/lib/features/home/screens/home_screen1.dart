import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
//import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/home_controller.dart';
import '../models/product_model.dart';
import '../../../widgets/advanced_product_card.dart';
import '../../../widgets/product_details_modal.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin, TickerProviderStateMixin {
  
  @override
  bool get wantKeepAlive => true;

  late AnimationController _heroController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    
    _heroController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _heroController.forward();
        _pulseController.repeat(reverse: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return Consumer<HomeController>(
      builder: (context, controller, child) {
        // ✅ FIXED: Collection name changed from 'items' to 'item'
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('item').snapshots(),
          builder: (context, snapshot) {
            print('🔥 Firebase Connection: ${snapshot.connectionState}');
            print('📊 Has Data: ${snapshot.hasData}');
            print('📈 Document Count: ${snapshot.data?.docs.length ?? 0}');
            
            // Handle loading state
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildAdvancedLoadingScreen();
            }
            
            // Handle errors
            if (snapshot.hasError) {
              print('Firebase Error: ${snapshot.error}');
              return _buildErrorScreen();
            }
            
            // Handle empty data
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return _buildEmptyScreen();
            }
            
            // ✅ Convert Firebase data to Product objects
            final List<Product> products = snapshot.data!.docs.map((doc) {
              try {
                final data = doc.data() as Map<String, dynamic>;
                print('📄 Document: ${doc.id} - $data');
                
                return Product(
                  id: doc.id,
                  name: data['name'] ?? '',
                  description: data['description'] ?? '',
                  imageUrl: data['img_url'] ?? '',
                  price: (data['price'] ?? 0).toDouble(),
                  rating: (data['rating'] ?? 0.0).toDouble(),
                  quantity: data['quantity'] ?? 0,
                  isPopular: data['isPopular'] ?? false,
                );
              } catch (e) {
                print('Error parsing product ${doc.id}: $e');
                return null;
              }
            }).where((product) => product != null).cast<Product>().toList();
            
            // Filter popular products
            final popularProducts = products.where((p) => p.isPopular).toList();
            
            // Apply search filter if needed
            final filteredProducts = controller.searchQuery.isNotEmpty
                ? products.where((product) =>
                    product.name.toLowerCase().contains(controller.searchQuery.toLowerCase()) ||
                    product.description.toLowerCase().contains(controller.searchQuery.toLowerCase())).toList()
                : products;
            
            // ✅ YOUR EXISTING UI STRUCTURE - COMPLETELY UNCHANGED
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ✅ YOUR EXISTING HERO SECTION
                    _buildFixedHeroSection(),
                    
                    const SizedBox(height: 20),
                    
                    // ✅ YOUR EXISTING POPULAR SECTION (now with Firebase data)
                    if (popularProducts.isNotEmpty)
                      _buildAdvancedPopularSection(popularProducts, controller),
                    
                    const SizedBox(height: 20),
                    
                    // ✅ YOUR EXISTING PRODUCTS SECTION (now with Firebase data)
                    _buildAdvancedProductsSection(filteredProducts, controller),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ✅ YOUR EXISTING HERO SECTION - COMPLETELY UNCHANGED
  Widget _buildFixedHeroSection() {
    return FadeInUp(
      duration: const Duration(milliseconds: 800),
      child: Container(
        width: double.infinity,
        height: 130,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.secondary,
              AppColors.primary.withOpacity(0.8),
            ],
            stops: const [0.0, 0.6, 1.0],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.4),
              blurRadius: 25,
              offset: const Offset(0, 10),
              spreadRadius: 3,
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -10,
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withOpacity(0.15 + _pulseController.value * 0.1),
                          Colors.white.withOpacity(0.05 + _pulseController.value * 0.05),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Text(
                      '🎉 Special Offer',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.white.withOpacity(0.95),
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Flexible(
                    child: Text(
                      '30% OFF\nYour First Order',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.0,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.2),
                            offset: const Offset(0, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.25),
                          Colors.white.withOpacity(0.15),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_offer_rounded,
                          size: 10,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Use Code: FIRST30',
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ YOUR EXISTING POPULAR SECTION - UNCHANGED (now uses Firebase data)
  Widget _buildAdvancedPopularSection(List<Product> popularProducts, HomeController controller) {
    return FadeInUp(
      delay: const Duration(milliseconds: 400),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                size: 20,
                color: Colors.orange.shade600,
              ),
              const SizedBox(width: 6),
              Text(
                'Popular Items',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange.shade400, Colors.red.shade400],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'HOT',
                  style: GoogleFonts.poppins(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: popularProducts.length,
              itemBuilder: (context, index) {
                final product = popularProducts[index];
                return Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 12),
                  child: AdvancedProductCard(
                    product: product,
                    isPopular: true,
                    onAddToCart: () {
                      controller.addToCart(product);
                      _showAddToCartSuccess(product.name);
                    },
                    onToggleWishlist: () {
                      controller.toggleWishlist(product);
                    },
                    onTap: () {
                      _showAdvancedProductDetail(product, controller);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ✅ YOUR EXISTING PRODUCTS SECTION - UNCHANGED (now uses Firebase data)
  Widget _buildAdvancedProductsSection(List<Product> products, HomeController controller) {
    return FadeInUp(
      delay: const Duration(milliseconds: 600),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'All Items',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient.scale(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${products.length} items',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return AdvancedProductCard(
                product: product,
                isPopular: product.isPopular,
                onAddToCart: () {
                  controller.addToCart(product);
                  _showAddToCartSuccess(product.name);
                },
                onToggleWishlist: () {
                  controller.toggleWishlist(product);
                },
                onTap: () {
                  _showAdvancedProductDetail(product, controller);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  // ✅ YOUR EXISTING METHODS - COMPLETELY UNCHANGED
  void _showAdvancedProductDetail(Product product, HomeController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ProductDetailsModal(
        product: product,
        homeController: controller,
      ),
    );
  }

  void _showAddToCartSuccess(String productName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, size: 16, color: Colors.green),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$productName added to cart!',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ✅ YOUR EXISTING ERROR/LOADING SCREENS
  Widget _buildAdvancedLoadingScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.background, Colors.white],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Loading delicious food...',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.background, Colors.white],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 20),
            Text(
              'Error loading products',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check your Firebase connection',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() {}),
              child: Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.background, Colors.white],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 20),
            Text(
              'No products found in "item" collection',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ask admin to add items to Firebase',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Test Firebase connection
                FirebaseFirestore.instance.collection('item').limit(1).get().then((snapshot) {
                  print('✅ Firebase connection successful');
                  print('📊 Collection "item" has ${snapshot.docs.length} documents');
                }).catchError((error) {
                  print('❌ Firebase connection failed: $error');
                });
              },
              child: Text('Test Connection'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _heroController.dispose();
    _pulseController.dispose();
    super.dispose();
  }
}
