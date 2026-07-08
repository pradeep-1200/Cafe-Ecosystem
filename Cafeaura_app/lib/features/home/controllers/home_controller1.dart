import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/product_model.dart';
import '../models/cart_model.dart';

class HomeController extends ChangeNotifier {
  bool _isLoading = false;
  String _searchQuery = '';
  List<Product> _products = [];
  // ✅ REMOVED: List<ProductCategory> _categories = [];
  List<Product> _favoriteProducts = [];
  List<Product> _wishlist = [];
  List<CartItem> _cartItems = [];

  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  // ✅ REMOVED: selectedCategory and categories getters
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

  // ✅ SIMPLIFIED: filteredProducts without category filtering
  List<Product> get filteredProducts {
    if (_searchQuery.isNotEmpty) {
      return _products.where((product) =>
          product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.description.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }
    return _products; // Return all products
  }

  List<Product> get popularProducts {
    return _products.where((product) => product.isPopular).toList();
  }

  // Cart Methods (unchanged)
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

  // Wishlist methods (unchanged)
  void addToWishlist(Product product) {
    if (!_wishlist.any((p) => p.id == product.id)) {
      _wishlist.add(product);
      notifyListeners();
    }
  }

  void removeFromWishlist(Product product) {
    _wishlist.removeWhere((p) => p.id == product.id);
    notifyListeners();
  }

  bool isInWishlist(String productId) {
    return _wishlist.any((p) => p.id == productId);
  }

  void toggleWishlist(Product product) {
    if (isInWishlist(product.id)) {
      removeFromWishlist(product);
    } else {
      addToWishlist(product);
    }
  }

  void searchProducts(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // ✅ SIMPLIFIED: Load data without categories
  Future<void> loadData() async {
    _setLoading(true);
    await Future.delayed(const Duration(milliseconds: 1500));
    _loadProducts(); // Only load products
    _setLoading(false);
  }

  // ✅ REMOVED: _loadCategories() method entirely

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
      Product(
        id: '3',
        name: 'Latte',
        description: 'Smooth coffee with steamed milk',
        imageUrl: 'https://images.unsplash.com/photo-1561882468-9110e03e0f78?w=800&q=80',
        price: 140.0,
        rating: 4.5,
      ),
      Product(
        id: '4',
        name: 'Americano',
        description: 'Espresso with hot water',
        imageUrl: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=800&q=80',
        price: 100.0,
        rating: 4.3,
      ),
      Product(
        id: '5',
        name: 'Croissant',
        description: 'Fresh baked buttery pastry',
        imageUrl: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=800&q=80',
        price: 80.0,
        rating: 4.4,
        isPopular: true,
      ),
      Product(
        id: '6',
        name: 'Chocolate Cake',
        description: 'Rich and moist chocolate cake',
        imageUrl: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=800&q=80',
        price: 200.0,
        rating: 4.9,
        isPopular: true,
      ),
      Product(
        id: '7',
        name: 'Green Tea',
        description: 'Refreshing and healthy green tea',
        imageUrl: 'https://images.unsplash.com/photo-1556881286-fc6915169721?w=800&q=80',
        price: 70.0,
        rating: 4.2,
      ),
      Product(
        id: '8',
        name: 'Sandwich',
        description: 'Grilled chicken sandwich',
        imageUrl: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=800&q=80',
        price: 180.0,
        rating: 4.7,
      ),
      Product(
        id: '9',
        name: 'Mocha',
        description: 'Coffee with chocolate and steamed milk',
        imageUrl: 'https://images.unsplash.com/photo-1514919224949-507650d44fb6?w=800&q=80',
        price: 160.0,
        rating: 4.7,
        isPopular: true,
      ),
      Product(
        id: '10',
        name: 'Iced Coffee',
        description: 'Chilled coffee with ice cubes',
        imageUrl: 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=800&q=80',
        price: 130.0,
        rating: 4.5,
      ),
    ];
  }

  // ✅ REMOVED: selectCategory method entirely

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

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
