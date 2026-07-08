import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double price;
  final double rating;
  final int quantity;
  final bool isPopular;
  bool isFavorite;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // ✅ NEW: Offer support
  final bool hasOffer;
  final double offerPrice;
  final String offerName;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.rating,
    this.quantity = 0,
    this.isPopular = false,
    this.isFavorite = false,
    this.createdAt,
    this.updatedAt,
    this.hasOffer = false,
    this.offerPrice = 0.0,
    this.offerName = '',
  });

  // ✅ Get effective price (offer price if available, otherwise regular price)
  double get effectivePrice => hasOffer && offerPrice > 0 ? offerPrice : price;

  void toggleFavorite() {
    isFavorite = !isFavorite;
  }

  // ✅ ENHANCED: fromFirestore with offer support
  factory Product.fromFirestore(DocumentSnapshot doc) {
    try {
      final data = doc.data() as Map?;
      if (data == null) {
        throw Exception('Document data is null for ${doc.id}');
      }

      return Product(
        id: doc.id,
        name: data['name'] ?? 'Unknown Product',
        description: data['description'] ?? '',
        imageUrl: data['img_url'] ?? data['imageUrl'] ?? '',
        price: _parseDouble(data['price']),
        rating: _parseDouble(data['rating']),
        quantity: _parseInt(data['quantity']),
        isPopular: data['isPopular'] ?? false,
        isFavorite: data['isFavorite'] ?? false,
        createdAt: _parseDateTime(data['createdAt']),
        updatedAt: _parseDateTime(data['updatedAt']),
        hasOffer: data['hasOffer'] ?? false,
        offerPrice: _parseDouble(data['offerPrice']),
        offerName: data['offerName'] ?? '',
      );
    } catch (e) {
      print('❌ Failed to parse document ${doc.id}: $e');
      rethrow;
    }
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'img_url': imageUrl,
      'price': price,
      'rating': rating,
      'quantity': quantity,
      'isPopular': isPopular,
      'isFavorite': isFavorite,
      'hasOffer': hasOffer,
      'offerPrice': offerPrice,
      'offerName': offerName,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'price': price,
      'rating': rating,
      'quantity': quantity,
      'isPopular': isPopular,
      'isFavorite': isFavorite,
      'hasOffer': hasOffer,
      'offerPrice': offerPrice,
      'offerName': offerName,
    };
  }
}
