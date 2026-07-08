// lib/screens/qr_scanner/qr_scanner_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../models/order.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../dashboard/dashboard_controller.dart';
import 'widgets/scanner_camera_view.dart';
import 'widgets/scanner_top_bar.dart';
import 'widgets/scanner_bottom_controls.dart';
import 'widgets/scanner_overlays.dart';
import 'dialogs/scanner_dialogs.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => QRScannerScreenState();
}

class QRScannerScreenState extends State<QRScannerScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  
  MobileScannerController? controller;
  bool isScanning = false;
  bool isProcessing = false;
  bool isInitialized = false;
  bool isTabVisible = false;
  String? lastScannedCode;
  
  late AnimationController scanLineController;
  late Animation<double> scanLineAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initAnimations();
    
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkTabVisibility());
  }

  void _initAnimations() {
    scanLineController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    scanLineAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: scanLineController,
      curve: Curves.easeInOut,
    ));
  }

  void _checkTabVisibility() {
    if (!mounted) return;
    
    final dashboardController = context.read<DashboardController>();
    final isVisible = dashboardController.currentIndex == 3;
    
    if (isVisible != isTabVisible) {
      isTabVisible = isVisible;
      if (isVisible) {
        _onTabVisible();
      } else {
        _onTabHidden();
      }
    }
  }

  void _onTabVisible() {
    debugPrint('QR Scanner tab became visible');
    if (!isInitialized) {
      _initializeScanner();
    } else if (controller != null && !isProcessing) {
      _resumeCamera();
    }
  }

  void _onTabHidden() {
    debugPrint('QR Scanner tab became hidden');
    _pauseCamera();
  }

  Future<void> _initializeScanner() async {
    if (!mounted || isInitialized || !isTabVisible) return;
    
    try {
      debugPrint('Initializing QR Scanner...');
      controller = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
        facing: CameraFacing.back,
        torchEnabled: false,
        returnImage: false,
        formats: [BarcodeFormat.qrCode],
      );
      
      if (mounted && isTabVisible) {
        setState(() {
          isScanning = true;
          isInitialized = true;
        });
        scanLineController.repeat(reverse: true);
        debugPrint('Scanner initialized and started');
      }
    } catch (e) {
      debugPrint('Error initializing scanner: $e');
      if (mounted) {
        _showError('Camera initialization failed. Please check permissions.');
      }
    }
  }

  void _pauseCamera() {
    if (isScanning) {
      setState(() {
        isScanning = false;
      });
      scanLineController.stop();
      debugPrint('Camera paused');
    }
  }

  void _resumeCamera() {
    if (!isScanning && isInitialized && isTabVisible && !isProcessing) {
      setState(() {
        isScanning = true;
        lastScannedCode = null;
      });
      scanLineController.repeat(reverse: true);
      debugPrint('Camera resumed');
    }
  }

  void _stopScanning() {
    if (mounted && isScanning) {
      setState(() {
        isScanning = false;
      });
      scanLineController.stop();
      debugPrint('Scanner stopped');
    }
  }

  @override
  void dispose() {
    debugPrint('Disposing QR Scanner');
    WidgetsBinding.instance.removeObserver(this);
    scanLineController.dispose();
    _disposeController();
    super.dispose();
  }

  void _disposeController() {
    try {
      _stopScanning();
      controller?.dispose();
      controller = null;
      isInitialized = false;
      debugPrint('Controller disposed successfully');
    } catch (e) {
      debugPrint('Error disposing controller: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!isInitialized || !isTabVisible) return;
    
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
        _pauseCamera();
        break;
      case AppLifecycleState.resumed:
        if (mounted && controller != null && !isProcessing && isTabVisible) {
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted && isInitialized && isTabVisible) {
              _resumeCamera();
            }
          });
        }
        break;
      default:
        break;
    }
  }

  void updateTabVisibility(bool isVisible) {
    if (!mounted) return;
    
    if (isTabVisible != isVisible) {
      isTabVisible = isVisible;
      if (isVisible) {
        _onTabVisible();
      } else {
        _onTabHidden();
      }
    }
  }

  void _handleBackPress() {
    debugPrint('QR Scanner back button pressed');
    try {
      _stopScanning();
      final dashboardController = context.read<DashboardController>();
      if (dashboardController.canGoBack) {
        dashboardController.goBack();
      } else {
        dashboardController.changeTab(0);
      }
    } catch (e) {
      debugPrint('Error in back press: $e');
      final dashboardController = context.read<DashboardController>();
      dashboardController.changeTab(0);
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (isProcessing || !isScanning || !mounted || controller == null || !isTabVisible) {
      return;
    }

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final String? code = barcodes.first.rawValue;
    if (code == null || code.isEmpty || lastScannedCode == code) {
      return;
    }

    debugPrint('QR Code detected: $code');
    setState(() {
      isProcessing = true;
      isScanning = false;
      lastScannedCode = code;
    });
    
    HapticFeedback.mediumImpact();
    scanLineController.stop();
    _processQRCode(code);
  }

  Future<void> _processQRCode(String qrCode) async {
    try {
      final orderId = qrCode.trim();
      final orderProvider = context.read<OrderProvider>();
      final order = await orderProvider.getOrderByOrderId(orderId);

      if (mounted) {
        if (order != null) {
          _showOrderConfirmation(order);
        } else {
          ScannerDialogs.showErrorDialog(
            context,
            'Order Not Found',
            'No order found with ID: $orderId',
          );
        }
      }
    } catch (e) {
      debugPrint('Error processing QR code: $e');
      if (mounted) {
        ScannerDialogs.showErrorDialog(
          context,
          'Error',
          'An error occurred while processing the QR code: $e',
        );
      }
    }
    _resetScanning();
  }

  void _resetScanning() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && controller != null && isInitialized && isTabVisible) {
        setState(() {
          isProcessing = false;
          isScanning = true;
          lastScannedCode = null;
        });
        scanLineController.repeat(reverse: true);
      }
    });
  }

  Future<void> _processManualOrderId(String orderId) async {
    if (isProcessing) return;

    setState(() {
      isProcessing = true;
      isScanning = false;
    });

    try {
      final orderProvider = context.read<OrderProvider>();
      final order = await orderProvider.getOrderByOrderId(orderId);

      if (mounted) {
        if (order != null) {
          _showOrderConfirmation(order);
        } else {
          ScannerDialogs.showErrorDialog(
            context,
            'Order Not Found',
            'No order found with ID: $orderId',
          );
        }
      }
    } catch (e) {
      debugPrint('Error processing manual order ID: $e');
      if (mounted) {
        ScannerDialogs.showErrorDialog(
          context,
          'Error',
          'An error occurred: $e',
        );
      }
    }
    _resetScanning();
  }

  void _showOrderConfirmation(Order order) {
    ScannerDialogs.showOrderConfirmation(
      context,
      order,
      (Order order) async {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                const Text('Serving order and updating inventory...'),
              ],
            ),
            backgroundColor: AppColors.info,
            duration: const Duration(seconds: 2),
          ),
        );
        
        await _markOrderAsServed(order);
      },
    );
  }

  Future<void> _markOrderAsServed(Order order) async {
    try {
      final success = await context.read<OrderProvider>().markOrderAsServed(order.id);

      if (mounted) {
        if (success) {
          final totalItems = order.items.fold<int>(0, (sum, item) => sum + item.quantity);
          ScannerDialogs.showSuccessDialog(
            context,
            'Order Served Successfully!',
            'Order ${order.orderId} has been marked as served.\n\n'
                'Inventory updated: ${order.items.length} item types, $totalItems total units reduced from stock.\n\n'
                'Customer: ${order.username}',
          );
        } else {
          final error = context.read<OrderProvider>().error ?? 'Failed to update order';
          ScannerDialogs.showErrorDialog(context, 'Update Failed', error);
        }
      }
    } catch (e) {
      debugPrint('Error marking order as served: $e');
      if (mounted) {
        ScannerDialogs.showErrorDialog(context, 'Error', 'An error occurred: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardController>(
      builder: (context, controller, child) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _checkTabVisibility());
        
        return PopScope(
          canPop: false,
          onPopInvoked: (didPop) {
            if (!didPop) {
              _handleBackPress();
            }
          },
          child: Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              child: Stack(
                children: [
                  // Camera View
                  if (this.controller != null && isInitialized && isTabVisible)
                    ScannerCameraView(
                      controller: this.controller!,
                      onDetect: _onDetect,
                      isScanning: isScanning,
                    ),

                  // Loading state
                  if (this.controller == null || !isInitialized || !isTabVisible)
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white54,
                            size: 64,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isTabVisible ? 'Camera Loading...' : 'Camera Paused',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isTabVisible 
                              ? 'Please wait while camera initializes'
                              : 'Camera will resume when tab is active',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                  // Top Bar (Simple title only)
                  ScannerTopBar(
                    isScanning: isScanning,
                    onBack: _handleBackPress,
                  ),

                  // Scanning Animation
                  if (isScanning && this.controller != null && !isProcessing && isInitialized && isTabVisible)
                    ScannerOverlays.buildScanningOverlay(context, scanLineAnimation),

                  // Bottom Controls (Manual entry only)
                  ScannerBottomControls(
                    onManualEntry: () => ScannerDialogs.showManualEntry(
                      context,
                      _processManualOrderId,
                    ),
                  ),

                  // Processing Overlay
                  if (isProcessing)
                    ScannerOverlays.buildResultOverlay(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
