// lib/screens/home/widgets/home_welcome_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../utils/home_utils.dart';
import '../../broadcast_notification/broadcast_notification_screen.dart';

class HomeWelcomeCard extends StatefulWidget {
  const HomeWelcomeCard({super.key});

  @override
  State<HomeWelcomeCard> createState() => _HomeWelcomeCardState();
}

class _HomeWelcomeCardState extends State<HomeWelcomeCard>
    with TickerProviderStateMixin {
  bool _isShopOpen = true;
  bool _isUpdating = false;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late AnimationController _slideAnimationController;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _loadShopStatus();

    // Slide animation for toggle
    _slideAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _slideAnimationController, curve: Curves.easeInOut),
    );

    if (_isShopOpen) {
      _slideAnimationController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _slideAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadShopStatus() async {
    try {
      final email = _auth.currentUser?.email;
      if (email == null) return;

      final adminDoc = await _firestore
          .collection('admin')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (adminDoc.docs.isNotEmpty) {
        final data = adminDoc.docs.first.data();
        final status = data['isShopOpen'] ?? true;

        if (mounted) {
          setState(() {
            _isShopOpen = status;
            if (status) {
              _slideAnimationController.value = 1.0;
            } else {
              _slideAnimationController.value = 0.0;
            }
          });
        }
      }
    } catch (e) {
      print('Error loading shop status: $e');
    }
  }

  Future<void> _toggleShopStatus() async {
    if (_isUpdating) return;

    final newValue = !_isShopOpen;
    setState(() {
      _isUpdating = true;
    });

    // Animate toggle
    if (newValue) {
      await _slideAnimationController.forward();
    } else {
      await _slideAnimationController.reverse();
    }

    try {
      final email = _auth.currentUser?.email;
      if (email == null) {
        throw Exception('User not logged in');
      }

      final adminDocs = await _firestore
          .collection('admin')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (adminDocs.docs.isEmpty) {
        throw Exception('Admin document not found');
      }

      await adminDocs.docs.first.reference.update({
        'isShopOpen': newValue,
        'updatedAt': Timestamp.now(),
      });

      if (mounted) {
        setState(() {
          _isShopOpen = newValue;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  newValue ? Icons.check_circle : Icons.cancel,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  newValue
                      ? 'Shop is now OPEN for orders'
                      : 'Shop is now CLOSED for orders',
                ),
              ],
            ),
            backgroundColor: newValue ? AppColors.success : AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error updating shop status: $e');
      // Revert animation on error
      if (newValue) {
        await _slideAnimationController.reverse();
      } else {
        await _slideAnimationController.forward();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to update shop status'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _buildCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row with greeting and toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildGreetingText(),
              ),
              const SizedBox(width: 8),
              _buildCustomToggle(),
            ],
          ),
          const SizedBox(height: 8),
          _buildDateText(),
          const SizedBox(height: 12),
          _buildMessageText(),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BroadcastNotificationScreen(),
                ),
              );
            },
            child: _buildTapHint(),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomToggle() {
    return GestureDetector(
      onTap: _isUpdating ? null : _toggleShopStatus,
      child: AnimatedBuilder(
        animation: _slideAnimation,
        builder: (context, child) {
          return Container(
            width: 100,
            height: 38,
            decoration: BoxDecoration(
              color: _isShopOpen ? AppColors.success : const Color(0xFF4A5568),
              borderRadius: BorderRadius.circular(19),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Text label (OPEN or CLOSE) - positioned on opposite side of slider
                Positioned(
                  left: _isShopOpen ? 8 : null,
                  right: _isShopOpen ? null : 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Text(
                      _isShopOpen ? 'OPEN' : 'CLOSED',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
                // Animated shop icon slider
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  left: _slideAnimation.value * 50,
                  top: 0,
                  bottom: 0,
                  child: _buildShopIconSlider(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildShopIconSlider() {
    return Container(
      width: 50,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.creamBackground,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.storefront,
          size: 20,
          color: _isShopOpen ? AppColors.success : const Color(0xFF4A5568),
        ),
      ),
    );
  }

  BoxDecoration _buildCardDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
        colors: [
          AppColors.primaryOrange,
          AppColors.accentOrange,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: AppColors.primaryOrange.withOpacity(0.3),
          blurRadius: 15,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  Widget _buildGreetingText() {
    return Text(
      HomeUtils.getGreeting(),
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildDateText() {
    return Text(
      DateFormat('EEEE, MMM dd').format(DateTime.now()),
      style: const TextStyle(
        fontSize: 16,
        color: Colors.white,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  Widget _buildMessageText() {
    return Text(
      'Ready to manage your cafe today!',
      style: const TextStyle(
        fontSize: 16,
        color: Colors.white,
        fontWeight: FontWeight.w300,
      ),
    );
  }

  Widget _buildTapHint() {
    return Row(
      children: [
        Icon(
          Icons.touch_app,
          color: Colors.white.withOpacity(0.8),
          size: 16,
        ),
        const SizedBox(width: 6),
        Text(
          'Tap to send notification to all users',
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.8),
            fontWeight: FontWeight.w300,
          ),
        ),
      ],
    );
  }
}
