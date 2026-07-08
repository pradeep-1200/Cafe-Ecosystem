import 'package:cloud_firestore/cloud_firestore.dart';

class OfferModel {
  final String id;
  final String itemId;
  final String itemName;
  final String itemImage;
  final String offerName;
  final double originalPrice;
  final double offerPrice;
  final double discountPercentage;
  final bool isActive;
  final DateTime createdAt;

  OfferModel({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.itemImage,
    required this.offerName,
    required this.originalPrice,
    required this.offerPrice,
    required this.discountPercentage,
    required this.isActive,
    required this.createdAt,
  });

  factory OfferModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OfferModel(
      id: doc.id,
      itemId: data['itemId'] ?? '',
      itemName: data['itemName'] ?? '',
      itemImage: data['itemImage'] ?? '',
      offerName: data['offerName'] ?? '',
      originalPrice: (data['originalPrice'] ?? 0).toDouble(),
      offerPrice: (data['offerPrice'] ?? 0).toDouble(),
      discountPercentage: (data['discountPercentage'] ?? 0).toDouble(),
      isActive: data['isActive'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
