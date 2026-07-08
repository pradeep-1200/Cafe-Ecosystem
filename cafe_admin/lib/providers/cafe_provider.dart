import 'dart:io';

import 'package:flutter/material.dart';

import '../models/cafe_item.dart';
import '../models/offer.dart';
import '../services/firebase_service.dart';

class CafeProvider extends ChangeNotifier {
  List<CafeItem> _items = [];
  List<Offer> _offers = [];
  bool _isLoading = false;
  bool _offersLoading = false;
  String? _error;
  Map<String, dynamic> _dashboardStats = {};

  // NEW: Category-related state
  List<Map<String, dynamic>> _categories = [];
  List<String> _availableCategories = [];
  bool _categoriesLoading = false;

  // Getters
  List<CafeItem> get items => _items;
  List<Offer> get offers => _offers;
  bool get isLoading => _isLoading;
  bool get offersLoading => _offersLoading;
  String? get error => _error;
  Map<String, dynamic> get dashboardStats => _dashboardStats;

  // NEW: Category getters
  List<Map<String, dynamic>> get categories => _categories;
  List<String> get availableCategories => _availableCategories;
  bool get categoriesLoading => _categoriesLoading;

  // Private methods for state management
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setOffersLoading(bool loading) {
    _offersLoading = loading;
    notifyListeners();
  }

  void _setCategoriesLoading(bool loading) {
    _categoriesLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  // 🔥 ENHANCED: Load items with better error handling
  void loadItems() {
    print('📱 CafeProvider: Loading items...');
    _setError(null);
    FirebaseService.getCafeItems().listen(
      (items) {
        print('✅ CafeProvider: Loaded ${items.length} items');
        _items = items;
        _error = null; // Clear any previous errors
        notifyListeners();
      },
      onError: (error) {
        print('❌ CafeProvider: Error loading items: $error');
        _setError('Failed to load menu items. Please check your connection.');
      },
    );
  }

  // 🔥 ENHANCED: Load offers with graceful error handling - NO MORE ERROR SCREENS!
  void loadOffers() {
    print('📱 CafeProvider: Loading offers...');
    _setOffersLoading(true);
    FirebaseService.getOffers().listen(
      (offers) {
        print('✅ CafeProvider: Loaded ${offers.length} offers');
        _offers = offers;
        _setOffersLoading(false);
        // Don't set error to null here to avoid clearing item errors
      },
      onError: (error) {
        print('⚠️ CafeProvider: Error loading offers (non-critical): $error');
        // Don't show error for offers - it's not critical for menu functionality
        _offers = []; // Set empty list
        _setOffersLoading(false);
        // Only log the error, don't show it to user
        print('ℹ️ CafeProvider: Offers functionality disabled due to index requirements');
      },
    );
  }

  // NEW: Load categories
  void loadCategories() {
    print('📱 CafeProvider: Loading categories...');
    _setCategoriesLoading(true);
    FirebaseService.getCategories().listen(
      (categories) {
        print('✅ CafeProvider: Loaded ${categories.length} categories');
        _categories = categories;
        _setCategoriesLoading(false);
      },
      onError: (error) {
        print('❌ CafeProvider: Error loading categories: $error');
        _categories = [];
        _setCategoriesLoading(false);
      },
    );
  }

  // Load dashboard stats
  Future<void> loadDashboardStats() async {
    try {
      _setLoading(true);
      _dashboardStats = await FirebaseService.getDashboardStats();
      _setLoading(false);
    } catch (e) {
      print('❌ Error loading dashboard stats: $e');
      _setError('Failed to load dashboard statistics');
      _setLoading(false);
    }
  }

  // UPDATED: Add new item with category
  Future<bool> addItem({
    required String name,
    required double price,
    required int quantity,
    required String category, // NEW: Added category parameter
    File? imageFile,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      // Create temporary item to get ID
      final tempItem = CafeItem(
        id: '', // Will be set by Firebase
        name: name,
        price: price,
        quantity: quantity,
        category: category, // NEW: Added category
        imageUrl: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Add item to Firebase to get ID
      final itemId = await FirebaseService.addCafeItem(tempItem);

      // Upload image if provided
      String? imageUrl;
      if (imageFile != null) {
        imageUrl = await FirebaseService.uploadImage(imageFile, itemId);
      }

      // Update item with image URL if upload was successful
      if (imageUrl != null) {
        final finalItem = CafeItem(
          id: itemId,
          name: name,
          price: price,
          quantity: quantity,
          category: category, // NEW: Added category
          imageUrl: imageUrl,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await FirebaseService.updateCafeItem(finalItem);
      }

      _setLoading(false);
      return true;
    } catch (e) {
      print('❌ Error adding item: $e');
      _setError('Failed to add item: $e');
      _setLoading(false);
      return false;
    }
  }

  // UPDATED: Update existing item with category
  Future<bool> updateItem({
    required String itemId,
    required String name,
    required double price,
    required int quantity,
    required String category, // NEW: Added category parameter
    File? imageFile,
    String? existingImageUrl,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      String? imageUrl = existingImageUrl;

      // Upload new image if provided
      if (imageFile != null) {
        final uploadedUrl = await FirebaseService.uploadImage(
          imageFile,
          itemId,
          existingImageUrl: existingImageUrl,
        );
        if (uploadedUrl != null) {
          imageUrl = uploadedUrl;
        }
      }

      // Update item
      final updatedItem = CafeItem(
        id: itemId,
        name: name,
        price: price,
        quantity: quantity,
        category: category, // NEW: Added category
        imageUrl: imageUrl,
        createdAt: DateTime.now(), // Will be preserved in Firebase
        updatedAt: DateTime.now(),
      );

      await FirebaseService.updateCafeItem(updatedItem);
      _setLoading(false);
      return true;
    } catch (e) {
      print('❌ Error updating item: $e');
      _setError('Failed to update item: $e');
      _setLoading(false);
      return false;
    }
  }

  // 🔥 ENHANCED DELETE ITEM WITH COMPLETE CLEANUP
  Future<bool> deleteItem(String itemId) async {
    try {
      _setLoading(true);
      _setError(null);

      print('🗑️ CafeProvider: Starting item deletion process for: $itemId');

      // Call the enhanced Firebase service method
      final success = await FirebaseService.deleteCafeItem(itemId);

      if (success) {
        // Remove from local list if deletion succeeded
        _items.removeWhere((item) => item.id == itemId);
        notifyListeners();
        print('✅ CafeProvider: Item removed from local state');
      } else {
        _setError('Failed to delete item completely from all platforms');
      }

      _setLoading(false);
      return success;
    } catch (e) {
      print('❌ CafeProvider: Error in deleteItem: $e');
      _setError('Failed to delete item: $e');
      _setLoading(false);
      return false;
    }
  }

  // Create offer (only if offers are working)
  Future<bool> createOffer(Offer offer) async {
    try {
      _setLoading(true);
      _setError(null);

      final offerId = await FirebaseService.createOffer(offer);
      _setLoading(false);

      if (offerId != null) {
        // Optionally reload offers
        loadOffers();
        return true;
      }

      return false;
    } catch (e) {
      print('❌ Error creating offer: $e');
      _setError('Failed to create offer: $e');
      _setLoading(false);
      return false;
    }
  }

  // Delete offer
  Future<bool> deleteOffer(String offerId) async {
    try {
      _setLoading(true);
      _setError(null);

      final success = await FirebaseService.deleteOffer(offerId);
      if (success) {
        _offers.removeWhere((offer) => offer.id == offerId);
        notifyListeners();
      }

      _setLoading(false);
      return success;
    } catch (e) {
      print('❌ Error deleting offer: $e');
      _setError('Failed to delete offer: $e');
      _setLoading(false);
      return false;
    }
  }

  // End offer method
  Future<bool> endOffer(String offerId) async {
    try {
      print('🚫 CafeProvider: Ending offer: $offerId');
      _setLoading(true);
      _setError(null);

      // Update offer in Firestore: set isActive = false
      final success = await FirebaseService.deactivateOffer(offerId);

      if (success) {
        // Update local offers list
        final offerIndex = _offers.indexWhere((offer) => offer.id == offerId);
        if (offerIndex != -1) {
          _offers[offerIndex] = _offers[offerIndex].copyWith(isActive: false);
          print('✅ CafeProvider: Offer deactivated locally');
        }

        // Reload offers to ensure consistency
        loadOffers();
        notifyListeners();
        _setLoading(false);
        return true;
      } else {
        _setError('Failed to end offer');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      print('❌ CafeProvider: Error ending offer: $e');
      _setError('Failed to end offer: $e');
      _setLoading(false);
      return false;
    }
  }

  // Get offers for specific item (TEST METHOD)
  List<Offer> getOffersForItem(String itemId) {
    return _offers.where((offer) => offer.itemId == itemId && offer.isActive).toList();
  }

  // NEW: Get items by category from Firebase Stream
  Stream<List<CafeItem>> getItemsByCategory(String category) {
    return FirebaseService.getItemsByCategory(category);
  }

  // NEW: Get items for a specific category from current items list (TEST METHOD)
  List<CafeItem> getLocalItemsByCategory(String category) {
    if (category.isEmpty) {
      return _items.where((item) => item.category.isEmpty).toList();
    }
    return _items.where((item) => item.category == category).toList();
  }

  // NEW: Get category statistics (TEST METHOD)
  Map<String, int>? getCategoryStatistics() {
    if (_items.isEmpty) return null;
    
    final stats = <String, int>{};
    for (final item in _items) {
      stats[item.category] = (stats[item.category] ?? 0) + 1;
    }
    return stats;
  }

  // NEW: Get items count for a specific category (TEST METHOD)
  int getItemsCountForCategory(String category) {
    return _items.where((item) => item.category == category).length;
  }

  // NEW: Get all unique categories from current items (TEST METHOD)
  List<String> getUniqueCategories() {
    if (_items.isEmpty) return [];
    
    final categories = <String>{};
    for (final item in _items) {
      categories.add(item.category);
    }
    return categories.toList()..sort();
  }

  // NEW: Initialize all data (call this when app starts)
  Future<void> initializeData() async {
    loadItems();
    loadOffers();
    loadCategories();
    await loadDashboardStats();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}