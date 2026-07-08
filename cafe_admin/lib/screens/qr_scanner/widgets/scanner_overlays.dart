import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class ScannerOverlays {
  static Widget buildScanningOverlay(BuildContext context, Animation<double> animation) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          return CustomPaint(
            painter: ScanLinePainter(animation.value),
          );
        },
      ),
    );
  }

  static Widget buildResultOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.4),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withOpacity(0.5)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.orange,
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Processing QR Code...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Please wait',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ScanLinePainter extends CustomPainter {
  final double progress;
  
  ScanLinePainter(this.progress);
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.orange
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;
      
    final glowPaint = Paint()
      ..color = Colors.orange.withOpacity(0.3)
      ..strokeWidth = 8.0
      ..style = PaintingStyle.stroke;
    
    final centerX = size.width / 2;
    final scanArea = size.width * 0.75;
    final scanAreaHeight = scanArea;
    
    final scanAreaTop = (size.height - scanAreaHeight) / 2;
    final scanAreaBottom = scanAreaTop + scanAreaHeight;
    
    final y = scanAreaTop + (scanAreaBottom - scanAreaTop) * progress;
    final lineStart = Offset(centerX - scanArea / 2 + 30, y);
    final lineEnd = Offset(centerX + scanArea / 2 - 30, y);
    
    // Draw glow effect
    canvas.drawLine(lineStart, lineEnd, glowPaint);
    // Draw main line
    canvas.drawLine(lineStart, lineEnd, paint);
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
