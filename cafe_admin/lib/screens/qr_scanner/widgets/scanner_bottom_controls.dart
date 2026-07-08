// lib/screens/qr_scanner/widgets/scanner_bottom_controls.dart
import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class ScannerBottomControls extends StatelessWidget {
  final VoidCallback onManualEntry;

  const ScannerBottomControls({
    super.key,
    required this.onManualEntry,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 60,
      left: 0,
      right: 0,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.primaryOrange,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryOrange.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: onManualEntry,
                icon: const Icon(Icons.keyboard),
                color: Colors.white,
                iconSize: 28,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Manual Entry',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
