// lib/screens/menu/widgets/menu_items_tab.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart'; // ✅ ADD THIS IMPORT for firstWhereOrNull
import '../../../providers/cafe_provider.dart';
import '../../../models/cafe_item.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../dialogs/menu_item_actions_dialog.dart';

class MenuItemsList extends StatelessWidget {
  final String searchQuery;

  const MenuItemsList({
    super.key,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CafeProvider>(
      builder: (context, cafeProvider, child) {
        if (cafeProvider.isLoading) {
          return _buildLoadingState();
        }

        if (cafeProvider.error != null) {
          return _buildErrorState(cafeProvider);
        }

        var items = _getFilteredItems(cafeProvider);
        return items.isEmpty
            ? _buildEmptyState()
            : _buildItemsGrid(items, context, cafeProvider);
      },
    );
  }

  List<CafeItem> _getFilteredItems(CafeProvider cafeProvider) {
    var items = cafeProvider.items;
    if (searchQuery.isNotEmpty) {
      items = items
          .where((item) =>
              item.name.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }
    return items;
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppColors.primaryOrange,
            strokeWidth: 3,
          ),
          const SizedBox(height: 16),
          Text(
            'Loading menu items...',
            style: TextStyles.bodyMedium.copyWith(
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(CafeProvider cafeProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Something went wrong',
              style: TextStyles.heading3.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              cafeProvider.error ?? 'Unknown error occurred',
              style: TextStyles.bodyMedium.copyWith(
                color: AppColors.secondaryText,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => cafeProvider.loadItems(),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.lightGray,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.restaurant_menu_outlined,
                size: 48,
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              searchQuery.isNotEmpty ? 'No items found' : 'No menu items yet',
              style: TextStyles.heading3.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              searchQuery.isNotEmpty
                  ? 'Try adjusting your search terms'
                  : 'Add your first menu item to get started',
              style: TextStyles.bodyMedium.copyWith(
                color: AppColors.secondaryText,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsGrid(
      List<CafeItem> items, BuildContext context, CafeProvider cafeProvider) {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        
        // ✅ FIXED: Use firstWhereOrNull to allow null return
        final activeOffer = cafeProvider.offers.firstWhereOrNull(
          (offer) => offer.itemId == item.id && 
                     offer.isActive && 
                     offer.offerPrice > 0,
        );

        // ✅ FIXED: Properly check for null offer
        final hasActiveOffer = activeOffer != null;

        return GestureDetector(
          onTap: () => _showItemActionsDialog(context, item),
          child: Stack(
            children: [
              // Main card
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias, // For proper clipping of corners
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image section
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          color: AppColors.lightGray,
                        ),
                        child: item.imageUrl != null &&
                                item.imageUrl!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(16),
                                ),
                                child: Image.network(
                                  item.imageUrl!,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Center(
                                      child: Icon(Icons.local_cafe, size: 40),
                                    );
                                  },
                                ),
                              )
                            : const Center(
                                child: Icon(Icons.local_cafe, size: 40),
                              ),
                      ),
                    ),
                    // Item details
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: TextStyles.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          // ✅ FIXED: Only show strikethrough and offer price if valid offer exists
                          Row(
                            children: [
                              Text(
                                '₹${item.price.toStringAsFixed(0)}',
                                style: hasActiveOffer
                                    ? TextStyles.bodyMedium.copyWith(
                                        color: AppColors.secondaryText,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.lineThrough,
                                        decorationColor: AppColors.secondaryText,
                                      )
                                    : TextStyles.bodyMedium.copyWith(
                                        color: AppColors.primaryOrange,
                                        fontWeight: FontWeight.w600,
                                      ),
                              ),
                              // ✅ FIXED: Only show offer price if valid offer exists
                              if (hasActiveOffer && activeOffer.offerPrice > 0) ...[
                                const SizedBox(width: 6),
                                Text(
                                  '₹${activeOffer.offerPrice.toStringAsFixed(0)}',
                                  style: TextStyles.bodyMedium.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Qty: ${item.quantity}',
                            style: TextStyles.bodySmall.copyWith(
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // ✅ FIXED: OFFER label - only show if valid offer exists
              if (hasActiveOffer)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      'OFFER',
                      style: TextStyles.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showItemActionsDialog(BuildContext context, CafeItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MenuItemActionsDialog(
        item: item,
        onDeleted: () {
          // Optionally refresh the items list
          Provider.of<CafeProvider>(context, listen: false).loadItems();
        },
      ),
    );
  }
}
