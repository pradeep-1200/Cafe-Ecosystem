import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/home/models/cart_model.dart';

class OrderModel {
  final String orderId;
  final String userId;
  final String userName;
  final List<OrderItem> items;
  final double totalAmount;
  final String paymentId;
  final OrderStatus status;
  final DateTime createdAt;
  final String qrCodeData;

  OrderModel({
    required this.orderId,
    required this.userId,
    required this.userName,
    required this.items,
    required this.totalAmount,
    required this.paymentId,
    required this.status,
    required this.createdAt,
    required this.qrCodeData,
  });

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'userId': userId,
      'userName': userName,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'paymentId': paymentId,
      'status': status.toString().split('.').last,
      'createdAt': Timestamp.fromDate(createdAt),
      'qrCodeData': qrCodeData,
    };
  }

  // Create from Firebase document
  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      orderId: map['order_id'] ?? map['orderId'] ?? '',
      userId: map['user_id'] ?? map['userId'] ?? '',
      userName: map['user_name'] ?? map['userName'] ?? '',
      items: (map['items'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
          .toList() ?? [],
      totalAmount: (map['total_amount'] ?? map['totalAmount'] ?? 0).toDouble(),
      paymentId: map['payment_id'] ?? map['paymentId'] ?? '',
      status: OrderStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => OrderStatus.pending,
      ),
      createdAt: (map['created_at'] ?? map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      qrCodeData: map['qr_code_data'] ?? map['qrCodeData'] ?? '',
    );
  }

  // Copy with method for updates
  OrderModel copyWith({
    OrderStatus? status,
  }) {
    return OrderModel(
      orderId: orderId,
      userId: userId,
      userName: userName,
      items: items,
      totalAmount: totalAmount,
      paymentId: paymentId,
      status: status ?? this.status,
      createdAt: createdAt,
      qrCodeData: qrCodeData,
    );
  }
}

class OrderItem {
  final String productId;
  final String productName;
  final String productImage;
  final int quantity;
  final double price;
  final double totalPrice;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.quantity,
    required this.price,
    required this.totalPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'quantity': quantity,
      'price': price,
      'totalPrice': totalPrice,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productImage: map['productImage'] ?? '',
      quantity: map['quantity'] ?? 0,
      price: (map['price'] ?? 0).toDouble(),
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
    );
  }

  // Create from CartItem
  factory OrderItem.fromCartItem(CartItem cartItem) {
    return OrderItem(
      productId: cartItem.product.id,
      productName: cartItem.product.name,
      productImage: cartItem.product.imageUrl,
      quantity: cartItem.quantity,
      price: cartItem.product.price,
      totalPrice: cartItem.totalPrice,
    );
  }
}

enum OrderStatus {
  pending,
  processing,
  served,
  completed,
  cancelled,
  failed,
}
