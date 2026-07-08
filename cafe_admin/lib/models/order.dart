// lib/models/order.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String productId;
  final String productName;
  final double price;
  final int quantity;
  final double totalPrice;
  final String? productImage;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.totalPrice,
    this.productImage,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      productImage: map['productImage'],
    );
  }

  // For Firebase compatibility with your database structure
  factory OrderItem.fromFirestoreMap(Map<String, dynamic> data) {
    return OrderItem(
      productId: data['productId'] ?? '',
      productName: data['productName'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      quantity: data['quantity'] ?? 0,
      totalPrice: (data['totalPrice'] ?? 0).toDouble(),
      productImage: data['productImage'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'price': price,
      'quantity': quantity,
      'totalPrice': totalPrice,
      if (productImage != null) 'productImage': productImage,
    };
  }

  @override
  String toString() {
    return 'OrderItem{productId: $productId, productName: $productName, price: $price, quantity: $quantity, totalPrice: $totalPrice}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderItem &&
          runtimeType == other.runtimeType &&
          productId == other.productId &&
          productName == other.productName &&
          quantity == other.quantity;

  @override
  int get hashCode => productId.hashCode ^ productName.hashCode ^ quantity.hashCode;
}

enum OrderStatus {
  pending,
  served,
  cancelled,
}

class Order {
  final String id; // Document ID
  final String orderId; // order_id from database
  final String username; // user_name from database
  final String userId; // user_id from database
  final String paymentId; // payment_id from database
  final List<OrderItem> items;
  final double totalAmount; // total_amount from database
  final int totalQuantity; // quantity from database
  final OrderStatus status;
  final DateTime orderTime; // created_at from database
  final DateTime? servedTime; // served_time from database

  Order({
    required this.id,
    required this.orderId,
    required this.username,
    required this.userId,
    required this.paymentId,
    required this.items,
    required this.totalAmount,
    required this.totalQuantity,
    this.status = OrderStatus.pending,
    required this.orderTime,
    this.servedTime,
  });

  // Updated to match your exact database structure
  factory Order.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return Order(
      id: doc.id,
      orderId: data['order_id'] ?? '',
      username: data['user_name'] ?? '',
      userId: data['user_id'] ?? '',
      paymentId: data['payment_id'] ?? '',
      items: (data['items'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromFirestoreMap(item as Map<String, dynamic>))
          .toList() ?? [],
      totalAmount: (data['total_amount'] ?? 0).toDouble(),
      totalQuantity: data['quantity'] ?? 0,
      orderTime: (data['created_at'] as Timestamp).toDate(),
      status: _parseOrderStatus(data['status']),
      servedTime: data['served_time'] != null 
          ? (data['served_time'] as Timestamp).toDate() 
          : null,
    );
  }

  // Legacy support for existing fromMap method
  factory Order.fromMap(Map<String, dynamic> map, String id) {
    String statusStr = map['status'] ?? 'pending';
    OrderStatus orderStatus = _parseOrderStatus(statusStr);

    List<OrderItem> orderItems = [];
    if (map['items'] is List) {
      orderItems = (map['items'] as List)
          .map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
          .toList();
    } else if (map['item'] is List) {
      // Fallback for legacy data structure
      orderItems = (map['item'] as List)
          .map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
          .toList();
    }

    return Order(
      id: id,
      orderId: map['order_id'] ?? '',
      username: map['user_name'] ?? map['userName'] ?? '',
      userId: map['user_id'] ?? '',
      paymentId: map['payment_id'] ?? '',
      items: orderItems,
      totalAmount: (map['total_amount'] ?? map['total_price'] ?? 0).toDouble(),
      totalQuantity: map['quantity'] ?? 0,
      status: orderStatus,
      orderTime: map['created_at'] is Timestamp
          ? (map['created_at'] as Timestamp).toDate()
          : map['time'] is Timestamp
          ? (map['time'] as Timestamp).toDate()
          : DateTime.now(),
      servedTime: map['served_time'] is Timestamp
          ? (map['served_time'] as Timestamp).toDate()
          : null,
    );
  }

  static OrderStatus _parseOrderStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return OrderStatus.pending;
      case 'served':
        return OrderStatus.served;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'order_id': orderId,
      'user_name': username,
      'user_id': userId,
      'payment_id': paymentId,
      'items': items.map((item) => item.toMap()).toList(),
      'total_amount': totalAmount,
      'quantity': totalQuantity,
      'status': status.name,
      'created_at': Timestamp.fromDate(orderTime),
      if (servedTime != null) 'served_time': Timestamp.fromDate(servedTime!),
    };
  }

  Order copyWith({
    String? id,
    String? orderId,
    String? username,
    String? userId,
    String? paymentId,
    List<OrderItem>? items,
    double? totalAmount,
    int? totalQuantity,
    OrderStatus? status,
    DateTime? orderTime,
    DateTime? servedTime,
  }) {
    return Order(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      username: username ?? this.username,
      userId: userId ?? this.userId,
      paymentId: paymentId ?? this.paymentId,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      status: status ?? this.status,
      orderTime: orderTime ?? this.orderTime,
      servedTime: servedTime ?? this.servedTime,
    );
  }

  String get statusDisplayName {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.served:
        return 'Served';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get formattedOrderTime {
    final now = DateTime.now();
    final difference = now.difference(orderTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }

  String get formattedServedTime {
    if (servedTime == null) return '';
    
    final now = DateTime.now();
    final difference = now.difference(servedTime!);

    if (difference.inMinutes < 1) {
      return 'Served just now';
    } else if (difference.inMinutes < 60) {
      return 'Served ${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return 'Served ${difference.inHours} hours ago';
    } else {
      return 'Served ${difference.inDays} days ago';
    }
  }

  int get totalItemCount {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  @override
  String toString() {
    return 'Order{id: $id, orderId: $orderId, username: $username, items: $items, totalAmount: $totalAmount, status: $status}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Order &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          orderId == other.orderId;

  @override
  int get hashCode => id.hashCode ^ orderId.hashCode;
}
