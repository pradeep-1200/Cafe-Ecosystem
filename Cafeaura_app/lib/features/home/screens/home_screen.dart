import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../../widgets/special_offers_section.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/home_controller.dart';
import '../models/product_model.dart';
import '../../../widgets/advanced_product_card.dart';
import '../../../widgets/product_details_modal.dart';
import 'package:cached_network_image/cached_network_image.dart';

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
  late Stream<QuerySnapshot> _productsStream;
  late Stream<QuerySnapshot> _offersStream;

  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(seconds: 3));
    _productsStream = FirebaseFirestore.instance.collection('item').snapshots();
    _offersStream = FirebaseFirestore.instance
        .collection('offers')
        .snapshots();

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
    return StreamBuilder<QuerySnapshot>(
      stream: _productsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildAdvancedLoadingScreen();
        }

        if (snapshot.hasError) {
          return _buildErrorScreen();
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyScreen();
        }

        final List<Product> products = snapshot.data!.docs
            .map((doc) {
              try {
                final data = doc.data() as Map<String, dynamic>;
                return Product(
                  id: doc.id,
                  name: data['name'] ?? '',
                  description: data['description'] ?? '',
                  imageUrl: data['img_url'] ?? '',
                  price: (data['price'] ?? 0).toDouble(),
                  rating: (data['rating'] ?? 0.0).toDouble(),
                  quantity: data['quantity'] ?? 0,
                  isPopular: data['isPopular'] ?? false,
                  hasOffer: data['hasOffer'] ?? false,
                  offerPrice: (data['offerPrice'] ?? 0).toDouble(),
                  offerName: data['offerName'] ?? '',
                );
              } catch (e) {
                return null;
              }
            })
            .where((p) => p != null)
            .cast<Product>()
            .toList();

        final popularProducts = products.where((p) => p.isPopular).toList();

        return Consumer<HomeController>(
          builder: (context, controller, child) {
            final filteredProducts = controller.searchQuery.trim().isNotEmpty
                ? products
                    .where((p) =>
                        p.name.toLowerCase().contains(controller.searchQuery.trim().toLowerCase()) ||
                        p.description.toLowerCase().contains(controller.searchQuery.trim().toLowerCase()))
                    .toList()
                : products;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildResponsiveHeroSection(products),
                  const SpecialOffersSection(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        if (popularProducts.isNotEmpty)
                          _buildAdvancedPopularSection(popularProducts, controller),
                        const SizedBox(height: 20),
                        _buildAdvancedProductsSection(filteredProducts, controller),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ✅ FIXED: Responsive carousel with proper constraints
  Widget _buildResponsiveHeroSection(List<Product> allProducts) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isSmallScreen = screenWidth < 360;
        final isMediumScreen = screenWidth < 400;
        
        // ✅ FIXED: Dynamic height based on screen size
        double carouselHeight;
        if (isSmallScreen) {
          carouselHeight = 160.0;
        } else if (isMediumScreen) {
          carouselHeight = 180.0;
        } else {
          carouselHeight = 200.0;
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: StreamBuilder<QuerySnapshot>(
            stream: _offersStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildResponsiveLoadingCarousel(carouselHeight);
              }

              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return _buildResponsiveFallback(carouselHeight, screenWidth, isSmallScreen);
              }

              final activeOffers = snapshot.data!.docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return data['isActive'] == true;
              }).toList();

              if (activeOffers.isEmpty) {
                return _buildResponsiveFallback(carouselHeight, screenWidth, isSmallScreen);
              }

              return FadeInUp(
                duration: const Duration(milliseconds: 800),
                child: Container(
                  height: carouselHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: CarouselSlider(
                    options: CarouselOptions(
                      height: carouselHeight,
                      enlargeCenterPage: false,
                      autoPlay: true,
                      autoPlayInterval: const Duration(seconds: 5),
                      viewportFraction: 1.0,
                      disableCenter: false,
                    ),
                    items: activeOffers.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return Builder(
                        builder: (_) => Container(
                          width: screenWidth,
                          margin: EdgeInsets.zero,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: _buildClickableOfferCard(
                              data,
                              screenWidth,
                              isSmallScreen,
                              isMediumScreen,
                              carouselHeight,
                              allProducts
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ✅ COMPLETELY UPDATED: New offer card layout with your specifications
  Widget _buildClickableOfferCard(
    Map<String, dynamic> offerData,
    double screenWidth,
    bool isSmallScreen,
    bool isMediumScreen,
    double containerHeight,
    List<Product> allProducts
  ) {
    final itemName = offerData['itemName'] ?? 'Special Item';
    final offerName = offerData['offerName'] ?? 'Limited Offer';
    final originalPrice = (offerData['originalPrice'] ?? 0).toDouble();
    final offerPrice = (offerData['offerPrice'] ?? 0).toDouble();
    final discountPercentage = (offerData['discountPercentage'] ?? 0).toDouble();
    final itemImage = offerData['itemImage'] ?? '';

    // Find the specific product for this offer
    final matchingProduct = allProducts.firstWhere(
      (product) => product.name.toLowerCase() == itemName.toLowerCase(),
      orElse: () => Product(
        id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
        name: itemName,
        description: 'Special offer item',
        imageUrl: itemImage,
        price: originalPrice,
        rating: 4.5,
        quantity: 10,
        hasOffer: true,
        offerPrice: offerPrice,
        offerName: offerName,
      ),
    );

    // ✅ UPDATED: Responsive sizing based on your requirements
    final double offerNameFontSize = isSmallScreen ? 14 : (isMediumScreen ? 16 : 18);
    final double discountFontSize = isSmallScreen ? 16 : (isMediumScreen ? 18 : 20);
    final double itemNameFontSize = isSmallScreen ? 14 : (isMediumScreen ? 16 : 18);
    final double priceFontSize = isSmallScreen ? 18 : (isMediumScreen ? 22 : 24);
    final double originalPriceFontSize = isSmallScreen ? 12 : (isMediumScreen ? 14 : 16);
    final double buttonFontSize = isSmallScreen ? 10 : (isMediumScreen ? 11 : 12);
    final double padding = isSmallScreen ? 12 : (isMediumScreen ? 16 : 20);

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => ProductDetailsModal(
            product: matchingProduct,
            homeController: Provider.of<HomeController>(context, listen: false),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        height: containerHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 15,
              offset: const Offset(0, 8),
              spreadRadius: 2,
            ),
          ],
          // ✅ FIXED: Background image with proper constraints
          image: itemImage.isNotEmpty
              ? DecorationImage(
                  image: CachedNetworkImageProvider(itemImage),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.4),
                    BlendMode.darken,
                  ),
                )
              : null,
          color: itemImage.isEmpty ? AppColors.primaryExtraLight : null,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.2),
                Colors.black.withOpacity(0.5),
              ],
            ),
          ),
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ NEW: Top row with offer name (left) and discount badge (right)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ✅ UPDATED: Offer name on top-left with increased size
                  Flexible(
                    flex: 3,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: padding * 0.8,
                        vertical: padding * 0.3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        offerName,
                        style: GoogleFonts.poppins(
                          fontSize: offerNameFontSize,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          height: 1.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // ✅ UPDATED: Discount badge on top-right with star shape and increased size
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: padding * 0.7,
                      vertical: padding * 0.35,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.orange.shade400,
                          Colors.orange.shade600,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.white,
                          size: isSmallScreen ? 12 : 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${discountPercentage.round()}% OFF',
                          style: GoogleFonts.poppins(
                            fontSize: discountFontSize,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // ✅ NEW: Bottom row with item name (left) and prices (right)
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // ✅ UPDATED: Item name on the left with proper size
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          itemName,
                          style: GoogleFonts.poppins(
                            fontSize: itemNameFontSize,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                            letterSpacing: -0.3,
                            shadows: [
                              Shadow(
                                offset: const Offset(-1, -1),
                                blurRadius: 2,
                                color: Colors.black.withOpacity(0.8),
                              ),
                              Shadow(
                                offset: const Offset(1, -1),
                                blurRadius: 2,
                                color: Colors.black.withOpacity(0.8),
                              ),
                              Shadow(
                                offset: const Offset(1, 1),
                                blurRadius: 2,
                                color: Colors.black.withOpacity(0.8),
                              ),
                              Shadow(
                                offset: const Offset(-1, 1),
                                blurRadius: 2,
                                color: Colors.black.withOpacity(0.8),
                              ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 16),

                  // ✅ UPDATED: Prices on the right with larger, clearer fonts
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Original price (if exists)
                        if (originalPrice > 0) ...[
                          Text(
                            '₹${originalPrice.toInt()}',
                            style: GoogleFonts.poppins(
                              fontSize: originalPriceFontSize,
                              color: Colors.white.withOpacity(0.8),
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: Colors.white.withOpacity(0.8),
                              decorationThickness: 2,
                              shadows: [
                                Shadow(
                                  offset: const Offset(1, 1),
                                  blurRadius: 3,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                        ],
                        
                        // ✅ UPDATED: Offer price with larger, clearer font
                        Text(
                          '₹${offerPrice.toInt()}',
                          style: GoogleFonts.poppins(
                            fontSize: priceFontSize,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF4CAF50),
                            letterSpacing: -0.5,
                            shadows: [
                              Shadow(
                                offset: const Offset(0, 0),
                                blurRadius: 10,
                                color: Colors.black.withOpacity(0.8),
                              ),
                              Shadow(
                                offset: const Offset(2, 2),
                                blurRadius: 4,
                                color: Colors.black.withOpacity(0.6),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ✅ UPDATED: Call-to-action button with "GRAB NOW"
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: padding * 0.9,
                    vertical: padding * 0.4,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    'GRAB NOW',
                    style: GoogleFonts.poppins(
                      fontSize: buttonFontSize,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResponsiveLoadingCarousel(double height) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.lightGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 3,
            ),
            const SizedBox(height: 12),
            Text(
              'Loading offers...',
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

  Widget _buildResponsiveFallback(double height, double screenWidth, bool isSmallScreen) {
    final offers = [
      {
        'title': 'SPECIAL\nOFFERS',
        'subtitle': 'Up to 50% OFF',
        'color': AppColors.primary,
        'bgColor': AppColors.primaryExtraLight,
      },
      {
        'title': 'LIMITED TIME\nDEALS',
        'subtitle': 'Flash Sale',
        'color': AppColors.secondary,
        'bgColor': AppColors.cream,
      },
      {
        'title': 'MEGA\nSAVINGS',
        'subtitle': 'Don\'t Miss Out',
        'color': AppColors.primaryDark,
        'bgColor': AppColors.primaryExtraLight,
      },
    ];

    return FadeInUp(
      duration: const Duration(milliseconds: 800),
      child: Container(
        height: height,
        width: double.infinity,
        child: CarouselSlider(
          options: CarouselOptions(
            height: height,
            enlargeCenterPage: false,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            viewportFraction: 1.0,
            disableCenter: false,
          ),
          items: offers.map((offer) {
            return Builder(
              builder: (_) => Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: offer['bgColor'] as Color,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: (offer['color'] as Color).withOpacity(0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (offer['color'] as Color).withOpacity(0.15),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
                  child: Row(
                    children: [
                      Flexible(
                        flex: 1,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: isSmallScreen ? 40 : 50,
                              height: isSmallScreen ? 40 : 50,
                              decoration: BoxDecoration(
                                color: offer['color'] as Color,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: (offer['color'] as Color).withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.local_offer_outlined,
                                color: Colors.white,
                                size: isSmallScreen ? 20 : 25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: isSmallScreen ? 12 : 16),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              offer['title'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: isSmallScreen ? 14 : 18,
                                fontWeight: FontWeight.w900,
                                color: offer['color'] as Color,
                                height: 1.1,
                                letterSpacing: -0.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: isSmallScreen ? 4 : 6),
                            Text(
                              offer['subtitle'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: isSmallScreen ? 10 : 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: isSmallScreen ? 6 : 8),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: isSmallScreen ? 8 : 10,
                                vertical: isSmallScreen ? 3 : 4,
                              ),
                              decoration: BoxDecoration(
                                color: offer['color'] as Color,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'EXPLORE',
                                style: GoogleFonts.poppins(
                                  fontSize: isSmallScreen ? 8 : 10,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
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
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildAdvancedPopularSection(
      List<Product> popularProducts, HomeController controller) {
    return FadeInUp(
      delay: const Duration(milliseconds: 400),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.local_fire_department,
                  size: 20, color: Colors.orange.shade600),
              const SizedBox(width: 6),
              Text('Popular Items',
                  style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [Colors.orange.shade400, Colors.red.shade400]),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('HOT',
                    style: GoogleFonts.poppins(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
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
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${product.name} added to cart!')),
                      );
                    },
                    onToggleWishlist: () => controller.toggleWishlist(product),
                    onTap: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => ProductDetailsModal(
                          product: product, homeController: controller),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedProductsSection(
      List<Product> products, HomeController controller) {
    return FadeInUp(
      delay: const Duration(milliseconds: 600),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('All Items',
                  style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient.scale(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${products.length} items',
                    style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemBuilder: (context, index) {
              final product = products[index];
              return AdvancedProductCard(
                product: product,
                isPopular: product.isPopular,
                onAddToCart: () {
                  controller.addToCart(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${product.name} added to cart!')),
                  );
                },
                onToggleWishlist: () => controller.toggleWishlist(product),
                onTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => ProductDetailsModal(
                      product: product, homeController: controller),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedLoadingScreen() =>
      const Center(child: CircularProgressIndicator());

  Widget _buildErrorScreen() =>
      const Center(child: Text('Error loading products'));

  Widget _buildEmptyScreen() =>
      const Center(child: Text('No products available'));

  @override
  void dispose() {
    _heroController.dispose();
    _pulseController.dispose();
    super.dispose();
  }
}
