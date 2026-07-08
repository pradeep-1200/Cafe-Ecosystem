// lib/models/cafe_item.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class CafeItem {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final String? imageUrl;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;

  CafeItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    this.imageUrl,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
  });

  // Helper method to convert empty strings to null
  static String? _emptyToNull(String? value) {
    return (value?.isEmpty ?? true) ? null : value;
  }

  factory CafeItem.fromMap(Map<String, dynamic> map, String id) {
    return CafeItem(
      id: _emptyToNull(id) ?? '',
      name: _emptyToNull(map['name']) ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 0,
      imageUrl: _emptyToNull(map['img_url']),
      category: _emptyToNull(map['category']) ?? 'General',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  factory CafeItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CafeItem(
      id: doc.id,
      name: _emptyToNull(data['name']) ?? '',
      price: (data['price'] ?? 0).toDouble(),
      imageUrl: _emptyToNull(data['img_url']),
      quantity: data['quantity'] ?? 0,
      category: _emptyToNull(data['category']) ?? 'General',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'quantity': quantity,
      'img_url': imageUrl ?? '',
      'category': category,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  CafeItem copyWith({
    String? id,
    String? name,
    double? price,
    int? quantity,
    String? imageUrl,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CafeItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'CafeItem{id: $id, name: $name, price: $price, quantity: $quantity, imageUrl: $imageUrl, category: $category, createdAt: $createdAt, updatedAt: $updatedAt}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CafeItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          price == other.price &&
          quantity == other.quantity &&
          imageUrl == other.imageUrl &&
          category == other.category;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      price.hashCode ^
      quantity.hashCode ^
      imageUrl.hashCode ^
      category.hashCode;
}
