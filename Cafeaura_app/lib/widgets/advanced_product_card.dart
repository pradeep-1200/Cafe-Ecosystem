import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../features/home/models/product_model.dart';
import '../core/constants/app_colors.dart';
import '../features/home/controllers/home_controller.dart';
import 'package:provider/provider.dart';

class AdvancedProductCard extends StatefulWidget {
  final Product product;
  final bool isPopular;
  final VoidCallback onAddToCart;
  final VoidCallback onToggleWishlist;
  final VoidCallback onTap;

  const AdvancedProductCard({
    Key? key,
    required this.product,
    required this.isPopular,
    required this.onAddToCart,
    required this.onToggleWishlist,
    required this.onTap,
  }) : super(key: key);

  @override
  State<AdvancedProductCard> createState() => _AdvancedProductCardState();
}

class _AdvancedProductCardState extends State<AdvancedProductCard>
    with TickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _hoverController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _scaleAnimation =
        Tween<double>(begin: 1.0, end: 1.01).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final small = screenW < 380;

    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _hoverController.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _hoverController.reverse();
      },
      child: AnimatedBuilder(
        animation: _hoverController,
        builder: (_, __) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: GestureDetector(
              onTap: widget.onTap,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(small ? 16 : 20),
                  border: Border.all(
                    color: _isHovered
                        ? AppColors.primary.withOpacity(0.2)
                        : AppColors.grey100,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.06),
                      blurRadius: small ? 6 : 8,
                      offset: Offset(0, small ? 2 : 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image & overlays
                    Expanded(
                      flex: 3,
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(small ? 16 : 20),
                              topRight: Radius.circular(small ? 16 : 20),
                            ),
                            child: CachedNetworkImage(
                              imageUrl: widget.product.imageUrl,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(
                                color: AppColors.grey100,
                                child: const Center(child: CircularProgressIndicator()),
                              ),
                              errorWidget: (_, __, ___) => Container(
                                color: Colors.red.shade100,
                                child: Icon(Icons.broken_image,
                                    size: small ? 24 : 32,
                                    color: Colors.red.shade400),
                              ),
                            ),
                          ),
                          if (widget.product.quantity <= 0)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.7),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(small ? 16 : 20),
                                    topRight: Radius.circular(small ? 16 : 20),
                                  ),
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.inventory_2_outlined,
                                          color: Colors.white,
                                          size: small ? 20 : 24),
                                      const SizedBox(height: 4),
                                      Text('Out of Stock',
                                          style: GoogleFonts.poppins(
                                              fontSize: small ? 10 : 12,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          if (widget.product.isPopular)
                            Positioned(
                              top: small ? 8 : 12,
                              left: small ? 8 : 12,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: small ? 6 : 8,
                                    vertical: small ? 2 : 4),
                                decoration: BoxDecoration(
                                  color: Colors.orange,
                                  borderRadius:
                                      BorderRadius.circular(small ? 8 : 12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.local_fire_department,
                                        size: small ? 8 : 10, color: Colors.white),
                                    const SizedBox(width: 2),
                                    Text('Popular',
                                        style: GoogleFonts.poppins(
                                            fontSize: small ? 6 : 8,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white)),
                                  ],
                                ),
                              ),
                            ),
                          // ✅ UPDATED: Synced wishlist button
                          Positioned(
                            top: small ? 8 : 12,
                            right: small ? 8 : 12,
                            child: Consumer<HomeController>(
                              builder: (context, controller, _) {
                                final isInWishlist = controller.isInWishlist(widget.product.id);
                                return GestureDetector(
                                  onTap: () {
                                    widget.onToggleWishlist();
                                    // ✅ Ensure state sync
                                    setState(() {
                                      widget.product.isFavorite = !widget.product.isFavorite;
                                    });
                                  },
                                  child: Container(
                                    width: small ? 26 : 32,
                                    height: small ? 26 : 32,
                                    decoration: BoxDecoration(
                                      color: isInWishlist
                                          ? Colors.pink.shade100
                                          : Colors.white.withOpacity(0.9),
                                      shape: BoxShape.circle,
                                      border: isInWishlist
                                          ? Border.all(color: Colors.pink.shade300, width: 1.5)
                                          : null,
                                    ),
                                    child: Icon(
                                      isInWishlist ? Icons.favorite : Icons.favorite_border,
                                      size: small ? 12 : 14,
                                      color: isInWishlist
                                          ? Colors.pink.shade600
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Details & price
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: EdgeInsets.all(small ? 10 : 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                    fontSize: small ? 14 : 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                    height: 1.2)),
                            const SizedBox(height: 4),
                            Text(widget.product.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                    fontSize: small ? 11 : 12,
                                    color: AppColors.textSecondary,
                                    height: 1.1)),
                            const Spacer(),
                            // ✅ UPDATED: Price with offer support
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // ✅ Show original price with line-through if offer exists
                                      if (widget.product.hasOffer && widget.product.offerPrice > 0) ...[
                                        Text(
                                          '₹${widget.product.price.toStringAsFixed(0)}',
                                          style: GoogleFonts.poppins(
                                            fontSize: small ? 11 : 12,
                                            color: AppColors.textPrimary.withOpacity(0.85), // ✅ BRIGHTER
                                            fontWeight: FontWeight.bold, // ✅ BOLDER
                                            decoration: TextDecoration.lineThrough,
                                            decorationColor: AppColors.textPrimary.withOpacity(0.85),
                                            decorationThickness: 2,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        // ✅ Show offer price in bright green
                                        Text(
                                          '₹${widget.product.offerPrice.toStringAsFixed(0)}',
                                          style: GoogleFonts.poppins(
                                            fontSize: small ? 15 : 17,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF00C853), // ✅ BRIGHT GREEN, NO GLOW
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ] else ...[
                                        // ✅ Show regular price if no offer
                                        Text(
                                          '₹${widget.product.price.toStringAsFixed(0)}',
                                          style: GoogleFonts.poppins(
                                            fontSize: small ? 15 : 17,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: widget.product.quantity > 0
                                      ? () {
                                          final homeController = Provider.of<HomeController>(context, listen: false);
                                          homeController.addToCart(widget.product);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Row(
                                                children: [
                                                  const Icon(Icons.check_circle, color: Colors.white),
                                                  const SizedBox(width: 8),
                                                  Text('${widget.product.name} added to cart!'),
                                                ],
                                              ),
                                              backgroundColor: Colors.green.shade600,
                                              behavior: SnackBarBehavior.floating,
                                              duration: const Duration(seconds: 1),
                                              margin: const EdgeInsets.all(16),
                                            ),
                                          );
                                        }
                                      : null,
                                  borderRadius:
                                      BorderRadius.circular(small ? 8 : 10),
                                  child: Container(
                                    width: small ? 28 : 32,
                                    height: small ? 30 : 34,
                                    decoration: BoxDecoration(
                                      gradient: widget.product.quantity > 0
                                          ? AppColors.primaryGradient
                                          : null,
                                      color: widget.product.quantity > 0
                                          ? null
                                          : Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(
                                          small ? 8 : 10),
                                    ),
                                    child: Icon(
                                      widget.product.quantity > 0
                                          ? Icons.add
                                          : Icons.remove,
                                      size: small ? 16 : 18,
                                      color: widget.product.quantity > 0
                                          ? Colors.white
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
