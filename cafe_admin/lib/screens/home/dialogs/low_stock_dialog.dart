// lib/screens/home/dialogs/low_stock_dialog.dart

import 'package:flutter/material.dart';
import '../../../models/cafe_item.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';

class LowStockDialog extends StatelessWidget {
  final List<CafeItem> items;
  const LowStockDialog({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Center(
        child: Text('Low Stock Items', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ),
      content: items.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('All items are well stocked.', textAlign: TextAlign.center),
            )
          : SizedBox(
              width: 320,
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (context, idx) {
                  final item = items[idx];
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppColors.lightGray,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        // Circle Avatar for food
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.white,
                          backgroundImage: item.imageUrl != null && item.imageUrl!.isNotEmpty
                              ? NetworkImage(item.imageUrl!)
                              : null,
                          child: item.imageUrl == null || item.imageUrl!.isEmpty
                              ? const Icon(Icons.fastfood, color: AppColors.primaryOrange, size: 24)
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(item.name, style: TextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'x${item.quantity}',
                            style: TextStyle(
                              color: AppColors.warning,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                separatorBuilder: (context, idx) => const SizedBox(height: 12),
              ),
            ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOrange,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('OK', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}
