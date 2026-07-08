import 'product_model.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product, 
    this.quantity = 1,
  });

  double get totalPrice => product.price * quantity;

  // Helper methods
  void incrementQuantity() => quantity++;
  void decrementQuantity() {
    if (quantity > 1) quantity--;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItem &&
          runtimeType == other.runtimeType &&
          product.id == other.product.id;

  @override
  int get hashCode => product.id.hashCode;
}
