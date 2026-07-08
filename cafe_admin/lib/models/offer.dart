// lib/models/offer.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class Offer {
  final String id;
  final String itemId;
  final String itemName;
  final String? itemImage;
  final String offerName;
  final double originalPrice;
  final double offerPrice;
  final double discountPercentage;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final bool isActive;

  Offer({
    required this.id,
    required this.itemId,
    required this.itemName,
    this.itemImage,
    required this.offerName,
    required this.originalPrice,
    required this.offerPrice,
    required this.discountPercentage,
    required this.createdAt,
    this.expiresAt,
    this.isActive = true,
  });

  factory Offer.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Offer(
      id: doc.id,
      itemId: data['itemId'] ?? '',
      itemName: data['itemName'] ?? '',
      itemImage: data['itemImage'],
      offerName: data['offerName'] ?? '',
      originalPrice: (data['originalPrice'] ?? 0).toDouble(),
      offerPrice: (data['offerPrice'] ?? 0).toDouble(),
      discountPercentage: (data['discountPercentage'] ?? 0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      expiresAt: data['expiresAt'] != null
          ? (data['expiresAt'] as Timestamp).toDate()
          : null,
      isActive: data['isActive'] ?? true,
    );
  }

  factory Offer.fromMap(Map<String, dynamic> data, String id) {
    return Offer(
      id: id,
      itemId: data['itemId'] ?? '',
      itemName: data['itemName'] ?? '',
      itemImage: data['itemImage'],
      offerName: data['offerName'] ?? '',
      originalPrice: (data['originalPrice'] ?? 0).toDouble(),
      offerPrice: (data['offerPrice'] ?? 0).toDouble(),
      discountPercentage: (data['discountPercentage'] ?? 0).toDouble(),
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      expiresAt: data['expiresAt'] != null
          ? data['expiresAt'] is Timestamp
              ? (data['expiresAt'] as Timestamp).toDate()
              : null
          : null,
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'itemName': itemName,
      'itemImage': itemImage,
      'offerName': offerName,
      'originalPrice': originalPrice,
      'offerPrice': offerPrice,
      'discountPercentage': discountPercentage,
      'createdAt': Timestamp.fromDate(createdAt),
      if (expiresAt != null) 'expiresAt': Timestamp.fromDate(expiresAt!),
      'isActive': isActive,
    };
  }

  Offer copyWith({
    String? id,
    String? itemId,
    String? itemName,
    String? itemImage,
    String? offerName,
    double? originalPrice,
    double? offerPrice,
    double? discountPercentage,
    DateTime? createdAt,
    DateTime? expiresAt,
    bool? isActive,
  }) {
    return Offer(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      itemImage: itemImage ?? this.itemImage,
      offerName: offerName ?? this.offerName,
      originalPrice: originalPrice ?? this.originalPrice,
      offerPrice: offerPrice ?? this.offerPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isActive: isActive ?? this.isActive,
    );
  }

  String get formattedDiscount {
    return '${discountPercentage.toStringAsFixed(0)}% OFF';
  }

  String get formattedOriginalPrice {
    return '₹${originalPrice.toStringAsFixed(0)}';
  }

  String get formattedOfferPrice {
    return '₹${offerPrice.toStringAsFixed(0)}';
  }

  double get savings {
    return originalPrice - offerPrice;
  }

  String get formattedSavings {
    return '₹${savings.toStringAsFixed(0)}';
  }

  @override
  String toString() {
    return 'Offer{id: $id, itemName: $itemName, offerName: $offerName, originalPrice: $originalPrice, offerPrice: $offerPrice}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Offer &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          itemId == other.itemId;

  @override
  int get hashCode => id.hashCode ^ itemId.hashCode;
}
