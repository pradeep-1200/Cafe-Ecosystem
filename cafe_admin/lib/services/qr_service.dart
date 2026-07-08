// lib/services/qr_service.dart

import 'dart:convert';

import '../models/order.dart';

class QRData {
  final String orderId;
  final String username;
  final DateTime orderTime;
  final List<OrderItem> items;
  final double totalPrice;

  QRData({
    required this.orderId,
    required this.username,
    required this.orderTime,
    required this.items,
    required this.totalPrice,
  });

  factory QRData.fromJson(Map<String, dynamic> json) {
    return QRData(
      orderId: json['orderId'],
      username: json['username'],
      orderTime: DateTime.fromMillisecondsSinceEpoch(json['orderTime']),
      items: (json['items'] as List)
          .map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
          .toList(),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'username': username,
      'orderTime': orderTime.toUtc().millisecondsSinceEpoch, // Fixed: Convert to UTC
      'items': items.map((item) => item.toMap()).toList(),
      'totalPrice': totalPrice,
    };
  }
}

class QRService {
  /// Decode QR code data to extract order information
  static QRData? decodeQRData(String qrCodeData) {
    try {
      final Map<String, dynamic> data = json.decode(qrCodeData);
      return QRData.fromJson(data);
    } catch (e) {
      print('Error decoding QR data: $e');
      return null;
    }
  }

  /// Encode order data to QR code string (for testing purposes)
  static String encodeOrderToQR(Order order) {
    final qrData = QRData(
      orderId: order.orderId, // Use orderId instead of id
      username: order.username,
      orderTime: order.orderTime,
      items: List<OrderItem>.from(order.items), // Cast to proper type
      totalPrice: order.totalAmount,
    );
    return json.encode(qrData.toJson());
  }

  /// Validate QR code format
  static bool isValidQRFormat(String qrCodeData) {
    try {
      final Map<String, dynamic> data = json.decode(qrCodeData);
      return data.containsKey('orderId') &&
          data.containsKey('username') &&
          data.containsKey('orderTime') &&
          data.containsKey('items') &&
          data.containsKey('totalPrice');
    } catch (e) {
      return false;
    }
  }

  /// Create a readable summary from QR data
  static String createOrderSummary(QRData qrData) {
    final buffer = StringBuffer();
    buffer.writeln('Order ID: ${qrData.orderId}');
    buffer.writeln('Customer: ${qrData.username}');
    buffer.writeln('Order Time: ${_formatDateTime(qrData.orderTime)}');
    buffer.writeln('Items:');
    for (final item in qrData.items) {
      buffer.writeln(' • ${item.productName} x${item.quantity} - ₹${item.totalPrice.toStringAsFixed(2)}');
    }
    buffer.writeln('Total: ₹${qrData.totalPrice.toStringAsFixed(2)}');
    return buffer.toString();
  }

  static String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
