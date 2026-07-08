// lib/screens/home/widgets/home_orders.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../providers/order_provider.dart';
import '../../../models/order.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../dialogs/home_order_details_dialog.dart';

class HomeOrders extends StatefulWidget {
  const HomeOrders({super.key});

  @override
  State<HomeOrders> createState() => _HomeOrdersState();
}

class _HomeOrdersState extends State<HomeOrders> {
  bool showAllOrders = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        // Get only pending orders
        final pendingOrders = orderProvider.orders.where((order) {
          return order.status == OrderStatus.pending;
        }).toList();
        
        // Sort by order time (ascending - first come first serve)
        pendingOrders.sort((a, b) => a.orderTime.compareTo(b.orderTime));
        
        // Determine how many orders to show
        final ordersToShow = showAllOrders ? pendingOrders : pendingOrders.take(5).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section header
            _buildSectionHeader(context, pendingOrders.length),
            const SizedBox(height: 12),
            
            // Orders list or empty state
            if (pendingOrders.isEmpty)
              _buildEmptyState()
            else
              _buildOrdersList(ordersToShow),
          ],
        );
      },
    );
  }

  /// Builds the section header with title and View All button
  Widget _buildSectionHeader(BuildContext context, int totalOrders) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Live Orders', // Changed from "Orders" to "Live Orders"
          style: TextStyles.heading3.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (totalOrders > 5)
          TextButton(
            onPressed: () {
              setState(() {
                showAllOrders = !showAllOrders;
              });
            },
            child: Text(
              showAllOrders ? 'Show Less' : 'View All ($totalOrders)',
              style: const TextStyle(
                color: AppColors.primaryOrange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  /// Builds the empty state when no pending orders exist
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.mediumGray.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 40,
            color: AppColors.secondaryText,
          ),
          const SizedBox(height: 8),
          Text(
            'No live orders',
            style: TextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryText,
            ),
          ),
          Text(
            'New orders will appear here when customers place them',
            style: TextStyles.bodySmall.copyWith(
              color: AppColors.secondaryText,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Builds the WhatsApp-style orders list
  Widget _buildOrdersList(List<Order> orders) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.mediumGray.withOpacity(0.2)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: orders.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          color: AppColors.mediumGray.withOpacity(0.2),
          indent: 72,
          endIndent: 0,
        ),
        itemBuilder: (context, index) {
          final order = orders[index];
          return _buildOrderListItem(context, order);
        },
      ),
    );
  }

  /// Builds a single order list item - UPDATED with time-based color coding
  Widget _buildOrderListItem(BuildContext context, Order order) {
    final firstItem = order.items.isNotEmpty ? order.items.first : null;
    final orderItems = List<OrderItem>.from(order.items);
    
    // Create item names preview for WhatsApp-style display
    String itemNames;
    if (orderItems.isNotEmpty) {
      if (orderItems.length == 1) {
        itemNames = orderItems.first.productName;
      } else {
        // Show first item + count of others
        itemNames = orderItems.first.productName;
        if (orderItems.length > 1) {
          itemNames += ' +${orderItems.length - 1} more';
        }
      }
    } else {
      itemNames = 'No items';
    }
    
    // Preview message with price and customer
    final previewMessage = '₹${order.totalAmount.toStringAsFixed(0)} • ${order.username}';
    
    // Get time-based color for order status
    final Color timeBasedColor = _getOrderTimeColor(order.orderTime);
    
    // Extract order number from order ID (e.g., "ORD_1" -> "1")
    String orderNumber = order.orderId.replaceAll(RegExp(r'[^0-9]'), '');
    if (orderNumber.isEmpty) orderNumber = '?';

    return InkWell(
      onTap: () => _showOrderDetails(context, order),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Order Avatar
            _buildOrderAvatar(firstItem),
            const SizedBox(width: 12),
            
            // Order Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Item Names
                  Text(
                    itemNames,
                    style: TextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  
                  // Price and Customer Info
                  Text(
                    previewMessage,
                    style: TextStyles.bodyMedium.copyWith(
                      color: AppColors.secondaryText,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            
            const SizedBox(width: 8),
            
            // UPDATED: Rounded rectangle with order number and time-based color
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: timeBasedColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                orderNumber,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Get color based on time elapsed since order was placed
  Color _getOrderTimeColor(DateTime orderTime) {
    final now = DateTime.now();
    final difference = now.difference(orderTime);
    
    if (difference.inMinutes < 3) {
      return Colors.green; // Green for first 3 minutes
    } else if (difference.inMinutes < 6) {
      return Colors.orange; // Orange for 3-6 minutes  
    } else {
      return Colors.red; // Red after 6 minutes
    }
  }

  /// Builds the avatar using the first item's image like WhatsApp profile pic
  Widget _buildOrderAvatar(dynamic firstItem) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primaryOrange.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: CircleAvatar(
        radius: 23,
        backgroundColor: AppColors.lightGray,
        child: (firstItem != null && 
                firstItem.productImage != null && 
                firstItem.productImage!.isNotEmpty)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(23),
                child: Image.network(
                  firstItem.productImage!,
                  width: 46,
                  height: 46,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.fastfood,
                      size: 24,
                      color: AppColors.primaryOrange,
                    );
                  },
                ),
              )
            : const Icon(
                Icons.fastfood,
                size: 24,
                color: AppColors.primaryOrange,
              ),
      ),
    );
  }

  /// Shows order details dialog
  void _showOrderDetails(BuildContext context, Order order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => HomeOrderDetailsDialog(order: order),
    );
  }
}
