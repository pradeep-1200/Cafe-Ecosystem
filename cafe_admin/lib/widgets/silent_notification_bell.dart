// lib/widgets/silent_notification_bell.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../providers/notification_provider.dart';

class SilentNotificationBell extends StatelessWidget {
  const SilentNotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        final isSilent = provider.isSilentMode;
        
        return IconButton(
          onPressed: () => provider.toggleSilentMode(),
          icon: isSilent ? _buildSilentIcon() : _buildActiveIcon(),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.lightGray,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActiveIcon() {
    return Icon(
      Icons.notifications_outlined,
      color: AppColors.primaryText,
      size: 24,
    );
  }

  Widget _buildSilentIcon() {
    return Stack(
      children: [
        Icon(
          Icons.notifications_off,
          color: AppColors.secondaryText,
          size: 24,
        ),
        // Add diagonal line when in silent mode
        Positioned.fill(
          child: CustomPaint(
            painter: DiagonalLinePainter(),
          ),
        ),
      ],
    );
  }
}

// Custom painter to draw diagonal line through the bell icon
class DiagonalLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    // Draw diagonal line from top-left to bottom-right
    canvas.drawLine(
      Offset(size.width * 0.2, size.height * 0.2),
      Offset(size.width * 0.8, size.height * 0.8),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
