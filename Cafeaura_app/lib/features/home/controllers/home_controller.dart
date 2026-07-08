import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/product_model.dart';
import '../models/cart_model.dart';

class HomeController extends ChangeNotifier {
  bool _isLoading = false;
  String _searchQuery = '';
  List<Product> _products = [];
  List<Product> _favoriteProducts = [];
  List<Product> _wishlist = [];
  List<CartItem> _cartItems = [];

  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  List<Product> get products => _products;
  List<Product> get favoriteProducts => _favoriteProducts;
  List<Product> get wishlist => _wishlist;
  List<CartItem> get cartItems => _cartItems;
  NumberFormat get currencyFormatter => _currencyFormatter;

  int get cartItemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get cartTotal => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  String get formattedCartTotal => _currencyFormatter.format(cartTotal);

  // ✅ FIXED: Search with trimmed input
  List<Product> get filteredProducts {
    final trimmedQuery = _searchQuery.trim(); // ✅ TRIM SPACES
    if (trimmedQuery.isNotEmpty) {
      return _products.where((product) =>
          product.name.toLowerCase().contains(trimmedQuery.toLowerCase()) ||
          product.description.toLowerCase().contains(trimmedQuery.toLowerCase())).toList();
    }
    
    // ✅ SORT: Wishlist items first, then others
    final sortedProducts = List<Product>.from(_products);
    sortedProducts.sort((a, b) {
      if (a.isFavorite && !b.isFavorite) return -1;
      if (!a.isFavorite && b.isFavorite) return 1;
      return 0;
    });
    return sortedProducts;
  }

  List<Product> get popularProducts {
    return _products.where((product) => product.isPopular).toList();
  }

  void addToCart(Product product) {
    final existingIndex = _cartItems.indexWhere((item) => item.product.id == product.id);
    if (existingIndex >= 0) {
      _cartItems[existingIndex].quantity++;
    } else {
      _cartItems.add(CartItem(product: product, quantity: 1));
    }
    notifyListeners();
  }

  void removeFromCart(Product product) {
    _cartItems.removeWhere((item) => item.product.id == product.id);
    notifyListeners();
  }

  void updateCartItemQuantity(String productId, int newQuantity) {
    if (newQuantity <= 0) {
      removeFromCart(_products.firstWhere((p) => p.id == productId));
      return;
    }

    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _cartItems[index].quantity = newQuantity;
      notifyListeners();
    }
  }

  void incrementCartItem(Product product) {
    final index = _cartItems.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _cartItems[index].quantity++;
      notifyListeners();
    }
  }

  void decrementCartItem(Product product) {
    final index = _cartItems.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      if (_cartItems[index].quantity > 1) {
        _cartItems[index].quantity--;
      } else {
        _cartItems.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  bool isInCart(String productId) {
    return _cartItems.any((item) => item.product.id == productId);
  }

  int getCartItemQuantity(String productId) {
    final item = _cartItems.firstWhere(
      (item) => item.product.id == productId,
      orElse: () => CartItem(product: Product(
        id: '', name: '', description: '', imageUrl: '', price: 0, rating: 0,
      ), quantity: 0),
    );
    return item.product.id.isEmpty ? 0 : item.quantity;
  }

  String formatPrice(double price) {
    return _currencyFormatter.format(price);
  }

  void addToWishlist(Product product) {
    if (!_wishlist.any((p) => p.id == product.id)) {
      _wishlist.add(product);
      // ✅ UPDATE: Set favorite status in products list too
      final productIndex = _products.indexWhere((p) => p.id == product.id);
      if (productIndex >= 0) {
        _products[productIndex].isFavorite = true;
      }
      notifyListeners();
    }
  }

  void removeFromWishlist(Product product) {
    _wishlist.removeWhere((p) => p.id == product.id);
    // ✅ UPDATE: Remove favorite status from products list too
    final productIndex = _products.indexWhere((p) => p.id == product.id);
    if (productIndex >= 0) {
      _products[productIndex].isFavorite = false;
    }
    notifyListeners();
  }

  bool isInWishlist(String productId) {
    return _wishlist.any((p) => p.id == productId);
  }

  void toggleWishlist(Product product) {
    final index = _wishlist.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      _wishlist.removeAt(index);
      product.isFavorite = false;
      // ✅ UPDATE: Sync with products list
      final productIndex = _products.indexWhere((p) => p.id == product.id);
      if (productIndex >= 0) {
        _products[productIndex].isFavorite = false;
      }
    } else {
      _wishlist.add(product);
      product.isFavorite = true;
      // ✅ UPDATE: Sync with products list
      final productIndex = _products.indexWhere((p) => p.id == product.id);
      if (productIndex >= 0) {
        _products[productIndex].isFavorite = true;
      }
    }
    notifyListeners();
  }

  // ✅ FIXED: Search with trimmed input
  void searchProducts(String query) {
    _searchQuery = query; // Don't trim here, trim in getter
    notifyListeners();
  }

  Future<void> loadData() async {
    _setLoading(true);
    await Future.delayed(const Duration(milliseconds: 1500));
    _loadProducts();
    _setLoading(false);
  }

  void _loadProducts() {
    _products = [
      Product(
        id: '1',
        name: 'Espresso',
        description: 'Strong and bold coffee shot',
        imageUrl: 'https://images.unsplash.com/photo-1510707577719-ae7c14805e3a?w=800&q=80',
        price: 120.0,
        rating: 4.8,
        isPopular: true,
      ),
      Product(
        id: '2',
        name: 'Cappuccino',
        description: 'Coffee with steamed milk foam',
        imageUrl: 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=800&q=80',
        price: 150.0,
        rating: 4.6,
        isPopular: true,
      ),
      // Add more products...
    ];
  }

  void toggleFavorite(String productId) {
    final productIndex = _products.indexWhere((p) => p.id == productId);
    if (productIndex != -1) {
      _products[productIndex].toggleFavorite();
      if (_products[productIndex].isFavorite) {
        if (!_favoriteProducts.any((p) => p.id == productId)) {
          _favoriteProducts.add(_products[productIndex]);
        }
      } else {
        _favoriteProducts.removeWhere((p) => p.id == productId);
      }
      notifyListeners();
    }
  }

  void notifyCartChanged() => notifyListeners();
  void notifyWishlistChanged() => notifyListeners();

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void batchUpdate(Function() updates) {
    updates();
    notifyListeners();
  }
}
