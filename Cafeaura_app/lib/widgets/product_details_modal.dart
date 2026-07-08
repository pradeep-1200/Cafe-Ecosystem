// lib/widgets/product_details_modal.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import '../features/home/models/product_model.dart';
import '../features/home/models/cart_model.dart';
import '../features/home/controllers/home_controller.dart';
import '../features/streak/controllers/streak_controller.dart';
import '../core/constants/app_colors.dart';
import '../services/razorpay_service.dart';
import '../services/payment_service.dart';
import '../services/firebase_service.dart';
import '../screens/order_qr_screen.dart';
import '../screens/streak_splash_screen.dart';

class ProductDetailsModal extends StatefulWidget {
  final Product product;
  final HomeController homeController;

  const ProductDetailsModal({
    Key? key,
    required this.product,
    required this.homeController,
  }) : super(key: key);

  @override
  State<ProductDetailsModal> createState() => _ProductDetailsModalState();
}

class _ProductDetailsModalState extends State<ProductDetailsModal> {
  late bool isFavorite;
  RazorpayService razorpayService = RazorpayService();
  PaymentService paymentService = PaymentService();
  FirebaseService firebaseService = FirebaseService();

  @override
  void initState() {
    super.initState();
    isFavorite = widget.product.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Container(
      height: screenHeight * 0.75,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 240,
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey.shade50,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: widget.product.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey.shade100,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey.shade100,
                          child: Icon(
                            Icons.image_not_supported,
                            size: 48,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.product.name,
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Text(
                              '₹${widget.product.price.toStringAsFixed(0)}',
                              style: GoogleFonts.poppins(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            const Spacer(),
                            if (widget.product.rating > 0) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.amber.shade200),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.star, size: 14, color: Colors.amber.shade600),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${widget.product.rating}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.amber.shade800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 16),

                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: widget.product.quantity > 0
                                ? Colors.green.shade50
                                : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: widget.product.quantity > 0
                                  ? Colors.green.shade200
                                  : Colors.red.shade200,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                widget.product.quantity > 0
                                    ? Icons.check_circle_outline
                                    : Icons.error_outline,
                                size: 16,
                                color: widget.product.quantity > 0
                                    ? Colors.green.shade600
                                    : Colors.red.shade600,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                widget.product.quantity > 0 ? 'In Stock' : 'Out of Stock',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: widget.product.quantity > 0
                                      ? Colors.green.shade600
                                      : Colors.red.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.product.description,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey.shade200, width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  _buildGlowingWishlistButton(),
                  const SizedBox(width: 12),

                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: widget.product.quantity > 0
                          ? AppColors.primaryGradient.scale(0.8)
                          : null,
                      color: widget.product.quantity > 0 ? null : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: widget.product.quantity > 0
                            ? () {
                                widget.homeController.addToCart(widget.product);
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        const Icon(Icons.check_circle, color: Colors.white),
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
                              }
                            : null,
                        child: Icon(
                          Icons.shopping_cart_rounded,
                          color: widget.product.quantity > 0 ? Colors.white : Colors.grey.shade500,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // ✅ BUY NOW BUTTON WITH STREAK FUNCTIONALITY
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: widget.product.quantity > 0
                            ? () async {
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

                                  List<CartItem> singleItemCart = [
                                    CartItem(product: widget.product, quantity: 1)
                                  ];

                                  await razorpayService.simulatePayment(
                                    amount: widget.product.price,
                                    item: singleItemCart,
                                    userId: userId,
                                    paymentId: "",
                                    onSuccess: (paymentId) async {
                                      try {
                                        print("✅ Buy Now Payment Success! Payment ID: $paymentId");

                                        String orderId = await paymentService.afterPaymentSuccess(
                                          paymentId,
                                          widget.product.price,
                                          singleItemCart,
                                          1,
                                          userId
                                        );

                                        print("✅ Buy Now Order Created! Order ID: $orderId");

                                        // ✅ UPDATE STREAK AFTER SUCCESSFUL BUY NOW PAYMENT
                                        final streakController = Provider.of<StreakController>(context, listen: false);
                                        final streakResult = await streakController.updateStreakAfterPurchase();
                                        final newStreak = streakResult['streak'];
                                        final shouldShowSplash = streakResult['showSplash'];

                                        final order = await firebaseService.getOrderById(orderId);

                                        if (order != null) {
                                          print("✅ Buy Now Order Retrieved! Navigating to screens...");
                                          Navigator.pop(context); // Close loading dialog
                                          Navigator.pop(context); // Close product modal

                                          // ✅ SHOW STREAK SPLASH IF NEEDED FOR BUY NOW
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
                                          print("❌ Buy Now Order not found!");
                                          Navigator.pop(context);
                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('Order created but could not load details'),
                                              backgroundColor: Colors.orange,
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        print("❌ Error in Buy Now payment success: $e");
                                        Navigator.pop(context);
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
                                      print("❌ Buy Now Payment Failed: $error");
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
                                  print("❌ Error initiating Buy Now payment: $e");
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Error: $e'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: widget.product.quantity > 0
                                ? AppColors.primaryGradient
                                : LinearGradient(
                                    colors: [Colors.grey.shade300, Colors.grey.shade400],
                                  ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Container(
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.payment_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Buy Now',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlowingWishlistButton() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: isFavorite ? Colors.pink.shade50 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFavorite ? Colors.pink.shade300 : Colors.grey.shade300,
          width: 1.5,
        ),
        boxShadow: isFavorite
            ? [
                BoxShadow(
                  color: Colors.pink.withOpacity(0.4),
                  spreadRadius: 3,
                  blurRadius: 8,
                  offset: const Offset(0, 0),
                ),
                BoxShadow(
                  color: Colors.pink.withOpacity(0.2),
                  spreadRadius: 6,
                  blurRadius: 15,
                  offset: const Offset(0, 0),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              isFavorite = !isFavorite;
            });
            widget.homeController.toggleWishlist(widget.product);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(
                      isFavorite ? Icons.favorite : Icons.heart_broken,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(isFavorite
                        ? 'Added to wishlist!'
                        : 'Removed from wishlist!'),
                  ],
                ),
                backgroundColor: isFavorite
                    ? Colors.pink.shade400
                    : Colors.grey.shade600,
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                margin: const EdgeInsets.all(16),
              ),
            );
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              key: ValueKey(isFavorite),
              color: isFavorite ? Colors.pink.shade600 : Colors.grey.shade600,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}
