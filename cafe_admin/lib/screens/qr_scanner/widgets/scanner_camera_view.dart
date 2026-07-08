// lib/screens/qr_scanner/widgets/scanner_camera_view.dart

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScannerCameraView extends StatelessWidget {
  final MobileScannerController controller;
  final Function(BarcodeCapture) onDetect;
  final bool isScanning;

  const ScannerCameraView({
    super.key,
    required this.controller,
    required this.onDetect,
    required this.isScanning,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Mobile Scanner with error handling
        _buildScanner(),
        // Custom Overlay
        _buildScannerOverlay(context),
      ],
    );
  }

  Widget _buildScanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(0),
      child: MobileScanner(
        controller: controller,
        onDetect: onDetect,
        errorBuilder: (context, error, child) {
          return Container(
            color: Colors.black,
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.camera_alt_outlined,
                    color: Colors.white54,
                    size: 64,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Camera Error',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Unable to access camera',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        placeholderBuilder: (context, child) {
          return Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(
                color: Colors.orange,
                strokeWidth: 3,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildScannerOverlay(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scanArea = size.width * 0.75;
    final scanAreaHeight = scanArea;

    return Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
      ),
      child: Stack(
        children: [
          // Create the scan area cutout
          Center(
            child: Container(
              width: scanArea,
              height: scanAreaHeight,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.transparent,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Stack(
                children: [
                  // Clear area in the middle
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  // Corner decorations
                  ..._buildCornerDecorations(),
                ],
              ),
            ),
          ),
          // Mask everything except the scan area
          _buildMask(context, scanArea, scanAreaHeight),
        ],
      ),
    );
  }

  List<Widget> _buildCornerDecorations() {
    const cornerSize = 30.0;
    const cornerThickness = 4.0;
    const cornerColor = Colors.orange;

    return [
      // Top-left corner
      Positioned(
        top: 0,
        left: 0,
        child: Container(
          width: cornerSize,
          height: cornerSize,
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: cornerColor, width: cornerThickness),
              left: BorderSide(color: cornerColor, width: cornerThickness),
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
            ),
          ),
        ),
      ),
      // Top-right corner
      Positioned(
        top: 0,
        right: 0,
        child: Container(
          width: cornerSize,
          height: cornerSize,
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: cornerColor, width: cornerThickness),
              right: BorderSide(color: cornerColor, width: cornerThickness),
            ),
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(20),
            ),
          ),
        ),
      ),
      // Bottom-left corner
      Positioned(
        bottom: 0,
        left: 0,
        child: Container(
          width: cornerSize,
          height: cornerSize,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: cornerColor, width: cornerThickness),
              left: BorderSide(color: cornerColor, width: cornerThickness),
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
            ),
          ),
        ),
      ),
      // Bottom-right corner
      Positioned(
        bottom: 0,
        right: 0,
        child: Container(
          width: cornerSize,
          height: cornerSize,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: cornerColor, width: cornerThickness),
              right: BorderSide(color: cornerColor, width: cornerThickness),
            ),
            borderRadius: BorderRadius.only(
              bottomRight: Radius.circular(20),
            ),
          ),
        ),
      ),
    ];
  }

  Widget _buildMask(BuildContext context, double scanArea, double scanAreaHeight) {
    final size = MediaQuery.of(context).size;
    return ClipPath(
      clipper: ScanAreaClipper(
        scanArea: scanArea,
        scanAreaHeight: scanAreaHeight,
        screenSize: size,
      ),
      child: Container(
        width: size.width,
        height: size.height,
        color: Colors.black.withOpacity(0.6),
      ),
    );
  }
}

class ScanAreaClipper extends CustomClipper<Path> {
  final double scanArea;
  final double scanAreaHeight;
  final Size screenSize;

  ScanAreaClipper({
    required this.scanArea,
    required this.scanAreaHeight,
    required this.screenSize,
  });

  @override
  Path getClip(Size size) {
    final path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final scanAreaRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: scanArea,
      height: scanAreaHeight,
    );

    final scanAreaPath = Path()
      ..addRRect(RRect.fromRectAndRadius(scanAreaRect, const Radius.circular(24)));

    return Path.combine(PathOperation.difference, path, scanAreaPath);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
