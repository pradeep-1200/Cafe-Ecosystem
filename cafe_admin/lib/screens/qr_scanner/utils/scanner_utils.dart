import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/qr_service.dart';
import '../../../providers/order_provider.dart';
import '../../../models/order.dart';

class ScannerUtils {
  static Future<void> processQRCode(
    String qrCode,
    BuildContext context,
    Function(Order) onShowOrderConfirmation,
    Function(BuildContext, String, String) onShowErrorDialog,
    Function(BuildContext, String, String) onShowInfoDialog,
  ) async {
    try {
      // Try to decode as JSON first (for structured QR codes)
      final qrData = QRService.decodeQRData(qrCode);
      String orderId;
      
      if (qrData != null) {
        orderId = qrData.orderId;
      } else {
        // If not JSON, treat the entire string as order ID
        orderId = qrCode.trim();
      }

      final orderProvider = context.read<OrderProvider>();
      final order = await orderProvider.getOrderByOrderId(orderId);
      
      if (order == null) {
        onShowErrorDialog(context, 'Order Not Found', 'No order found with ID: $orderId');
        return;
      }

      if (order.status == OrderStatus.served) {
        onShowInfoDialog(context, 'Order Already Served', 'This order has already been marked as served.');
        return;
      }

      if (order.status == OrderStatus.cancelled) {
        onShowErrorDialog(context, 'Order Cancelled', 'This order has been cancelled and cannot be served.');
        return;
      }

      // Show order details and confirm
      onShowOrderConfirmation(order);
    } catch (e) {
      onShowErrorDialog(context, 'Error', 'An error occurred while processing the QR code: $e');
    }
  }
}
