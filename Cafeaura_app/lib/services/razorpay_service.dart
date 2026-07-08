import 'package:cafeaura/features/home/models/cart_model.dart';
import 'package:cafeaura/services/payment_service.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../core/utils/secure_logger.dart';
import '../widgets/dialogs/payment_dialogs.dart';
import '../features/navigation/controllers/navigation_controller.dart';
import 'package:provider/provider.dart';

class RazorpayService {
  static const String _keyId = "rzp_test_jX6ztIo6CbZbcS";
  static Razorpay? _razorpay;
  PaymentService paymentService = PaymentService();

  // Store callbacks
  static Function(String)? _onSuccess;
  static Function(String)? _onError;
  static BuildContext? _context; // For navigation

  static Future<void> initializeRazorpay() async {
    try {
      if (_razorpay != null) {
        SecureLogger.debug("Razorpay already initialized");
        return;
      }
      _razorpay = Razorpay();
      _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
      _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
      _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
      SecureLogger.info("Razorpay initialized successfully");
    } catch (e) {
      SecureLogger.error("Error initializing Razorpay", e);
      rethrow;
    }
  }

  static void _handlePaymentSuccess(PaymentSuccessResponse response) {
    SecureLogger.logPaymentEvent("Payment successful", orderId: response.paymentId);
    
    final paymentId = response.paymentId ?? "NO_PAYMENT_ID";
    
    // Call the original success callback
    _onSuccess?.call(paymentId);

    // Navigate back to main screen and show enhanced success popup
    if (_context != null) {
      Navigator.of(_context!).popUntil((route) => route.isFirst);
      
      // Show enhanced success popup with vibration and animation
      PaymentDialogs.showPaymentSuccessPopup(
        _context!,
        paymentId,
        () {
          // Navigate to Orders tab (index 1 in MainScreen)
          try {
            final navController = Provider.of<NavigationController>(_context!, listen: false);
            navController.setCurrentIndex(1); // Orders tab
          } catch (e) {
            SecureLogger.error('Failed to navigate to Orders tab', e);
          }
        },
      );
    }
  }

  static void _handlePaymentError(PaymentFailureResponse response) {
    SecureLogger.error("Payment failed", "Code: ${response.code}, Message: ${response.message}");
    _onError?.call(response.message ?? "Unknown error");

    // Navigate back to main screen on error
    if (_context != null) {
      Navigator.of(_context!).popUntil((route) => route.isFirst);
      // The navigation to Orders tab should be handled by the error callback
    }
  }

  static void _handleExternalWallet(ExternalWalletResponse response) {
    SecureLogger.info("External wallet selected: ${response.walletName}");
  }

  Future<bool> startPayment({
    required double amount,
    required List<CartItem> item,
    required String userId,
    required String paymentId,
    required Function(String) onSuccess,
    required Function(String) onError,
    required BuildContext context,
  }) async {
    try {
      // Ensure Razorpay is ready
      await initializeRazorpay();
      if (_razorpay == null) {
        throw Exception("Razorpay not initialized");
      }

      // _onSuccess = onSuccess;
      _onError = onError;
      _context = context;

      var options = {
        'key': _keyId,
        'amount': (amount * 100).toInt(), // Amount in paise
        'currency': 'INR',
        'name': 'Cafeaura',
        'description': 'Online Order',
        'prefill': {
          'contact': userId,
          'email': 'test@example.com', // Razorpay often needs this
        }
      };

      SecureLogger.logPaymentEvent("Starting payment", amount: amount);
      _razorpay!.open(options);
      paymentId = await paymentService.getNewPaymentId();
      onSuccess(paymentId);
      return true;
    } catch (e) {
      SecureLogger.error("Error starting payment", e);
      onError(e.toString());
      return false;
    }
  }

  Future<bool> simulatePayment({
    required double amount,
    required List<CartItem> item,
    required String userId,
    required String paymentId,
    required Function(String) onSuccess,
    required Function(String) onError,
    required BuildContext context,
  }) async {
    try {
      // Store context for navigation
      _context = context;
      
      // Simulate payment delay
      print("In simulation payment");
      SecureLogger.debug("Simulating payment in debug mode");
      await Future.delayed(const Duration(seconds: 2));
      
      // Randomly simulate success or failure (70% success, 30% failure for realistic testing)
      final random = DateTime.now().millisecondsSinceEpoch % 100;
      final isSuccess = random < 70; // 70% chance of success
      
      if (isSuccess) {
        // Success scenario
        paymentId = await paymentService.getNewPaymentId();
        SecureLogger.logPaymentEvent("Payment simulation completed successfully", orderId: paymentId, amount: amount);
        
        // Call success callback
        await onSuccess(paymentId);
        
        // Show enhanced success popup with vibration and animation
        if (_context != null) {
          PaymentDialogs.showPaymentSuccessPopup(
            _context!,
            paymentId,
            () {
              // Navigate to Orders tab (index 1 in MainScreen)
              try {
                final navController = Provider.of<NavigationController>(_context!, listen: false);
                navController.setCurrentIndex(1); // Orders tab
              } catch (e) {
                SecureLogger.error('Failed to navigate to Orders tab', e);
              }
            },
          );
        }
        
        return true;
      } else {
        // Failure scenario
        final errorMessages = [
          "Payment declined by bank",
          "Insufficient funds",
          "Network error occurred",
          "Card verification failed",
          "Transaction timeout",
          "Payment gateway error"
        ];
        final errorMessage = errorMessages[DateTime.now().millisecond % errorMessages.length];
        
        SecureLogger.error("Payment simulation failed", errorMessage);
        
        // Call error callback
        onError(errorMessage);
        
        // Show enhanced error popup
        if (_context != null) {
          PaymentDialogs.showPaymentErrorPopup(
            _context!,
            errorMessage,
            () {
              // Navigate to Orders tab (index 1 in MainScreen)
              try {
                final navController = Provider.of<NavigationController>(_context!, listen: false);
                navController.setCurrentIndex(1); // Orders tab
              } catch (e) {
                SecureLogger.error('Failed to navigate to Orders tab', e);
              }
            },
          );
        }
        
        return false;
      }
    } catch (e) {
      SecureLogger.error("Error in payment simulation", e);
      onError(e.toString());
      
      // Show error popup for unexpected errors
      if (_context != null) {
        PaymentDialogs.showPaymentErrorPopup(
          _context!,
          "Unexpected error: ${e.toString()}",
          () {
            // Navigate to Orders tab (index 1 in MainScreen)
            try {
              final navController = Provider.of<NavigationController>(_context!, listen: false);
              navController.setCurrentIndex(1); // Orders tab
            } catch (e) {
              SecureLogger.error('Failed to navigate to Orders tab', e);
            }
          },
        );
      }
      
      return false;
    }
  }

  // Clean up listeners
  static void dispose() {
    _razorpay?.clear();
  }
}
