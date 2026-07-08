// lib/services/firebase_service.dart
import 'dart:io';
import 'dart:async';
import 'dart:convert'; // For json encoding/decoding
import 'package:flutter/services.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:http/http.dart' as http; // For HTTP requests
import '../models/cafe_item.dart';
import '../models/order.dart' as order_model;
import '../models/offer.dart';
import 'package:googleapis_auth/auth_io.dart' as auth;

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Cloudinary configuration
  static final CloudinaryPublic _cloudinary = CloudinaryPublic(
    'dqtv4tbhu',
    'cafe_admin',
  );

  // Collections
  static const String _itemsCollection = 'item';
  static const String _ordersCollection = 'orders';
  static const String _adminCollection = 'admin';
  static const String _offersCollection = 'offers';
  static const String _categoriesCollection = 'categories';

  // NEW: Separate instant order collections
  static const String _instantOrdersUpiCollection = 'instant_orders_upi';
  static const String _instantOrdersCashCollection = 'instant_orders_cash';
  
  // NEW: Payment collection from user app
  static const String _paymentsCollection = 'payments';

  /// Get current user from Firebase Auth
  static User? get currentUser => _auth.currentUser;

  /// Check if user is currently logged in
  static bool get isLoggedIn => _auth.currentUser != null;

  static const String _projectId = 'cafesystem-269c0'; // ← ADD THIS MISSING CONSTANT

// Add the missing _storeBroadcastRecord method:
/// Store broadcast record for admin tracking
static Future<void> _storeBroadcastRecord(
  String title,
  String message,
  int userCount,
) async {
  try {
    await _firestore.collection('broadcast_history').add({
      'title': title,
      'message': message,
      'sent_to_users': userCount,
      'sent_at': Timestamp.now(),
      'sent_by': currentUser?.email ?? 'Unknown Admin',
      'project_id': _projectId,
    });
    print('📝 Broadcast record stored successfully');
  } catch (e) {
    print('❌ Error storing broadcast record: $e');
  }
}

static Future<String?> _getAccessToken() async {
  try {
    // Load service account from assets
    final serviceAccountJson = await rootBundle.loadString('assets/credentials/service-account.json');
    final serviceAccount = jsonDecode(serviceAccountJson);
    
    // Create credentials
    final credentials = auth.ServiceAccountCredentials.fromJson(serviceAccount);
    
    // Get authenticated HTTP client
    final client = await auth.clientViaServiceAccount(
      credentials,
      ['https://www.googleapis.com/auth/firebase.messaging'],
    );
    
    // Get access token
    final accessToken = client.credentials.accessToken.data;
    
    // Close client
    client.close();
    
    print('✅ Successfully obtained access token');
    return accessToken;
    
  } catch (e) {
    print('❌ Error getting access token: $e');
    return null;
  }
}

/// Send broadcast notification using FCM v1 API (WORKING VERSION)
static Future<bool> sendBroadcastNotification({
  required String title,
  required String message,
}) async {
  try {
    print('🚀 Starting broadcast notification...');

    // Get all user tokens from Firestore
    final userTokensSnapshot = await _firestore
        .collection('users')
        .where('fcm_token', isNotEqualTo: null)
        .get();

    if (userTokensSnapshot.docs.isEmpty) {
      print('❌ No user tokens found in Firestore');
      return false;
    }

    // Extract valid tokens
    final tokens = <String>[];
    for (final doc in userTokensSnapshot.docs) {
      final token = doc.data()['fcm_token'] as String?;
      if (token != null && token.isNotEmpty) {
        tokens.add(token);
      }
    }

    if (tokens.isEmpty) {
      print('❌ No valid FCM tokens found');
      return false;
    }

    print('📱 Found ${tokens.length} valid user tokens');

    // Get access token
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      print('❌ Failed to get access token');
      return false;
    }

    print('🔑 Successfully got access token');

    // Send notification to each token individually
    int successCount = 0;
    int failureCount = 0;

    for (final token in tokens) {
      final success = await _sendNotificationToSingleToken(
        token: token,
        title: title,
        message: message,
        accessToken: accessToken,
      );
      
      if (success) {
        successCount++;
      } else {
        failureCount++;
      }
      
      // Small delay to avoid rate limiting
      await Future.delayed(const Duration(milliseconds: 100));
    }

    print('✅ Successfully sent to $successCount users');
    print('❌ Failed to send to $failureCount users');

    // Store broadcast record
    await _storeBroadcastRecord(title, message, successCount);
    
    return successCount > 0;
    
  } catch (e) {
    print('❌ Error in sendBroadcastNotification: $e');
    return false;
  }
}

/// Send notification to a single token
static Future<bool> _sendNotificationToSingleToken({
  required String token,
  required String title,
  required String message,
  required String accessToken,
}) async {
  try {
    final url = 'https://fcm.googleapis.com/v1/projects/$_projectId/messages:send';
    
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken',
    };

    final payload = {
      'message': {
        'token': token,
        'notification': {
          'title': title,
          'body': message,
        },
        'data': {
          'type': 'broadcast',
          'title': title,
          'message': message,
          'timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
        },
        'android': {
          'notification': {
            'icon': 'ic_notification',
            'color': '#FF6B35',
            'channel_id': 'high_importance_channel',
          },
          'priority': 'high', 
        },
        'apns': {
          'payload': {
            'aps': {
              'alert': {
                'title': title,
                'body': message,
              },
              'sound': 'default',
              'badge': 1,
            },
          },
        },
      },
    };

    final response = await http.post(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200) {
      print('✅ Sent to token: ${token.substring(0, 20)}...');
      return true;
    } else {
      print('❌ Failed to send to token: ${response.statusCode} - ${response.body}');
      return false;
    }
    
  } catch (e) {
    print('❌ Error sending to individual token: $e');
    return false;
  }
}





  /// NEW: Stream that combines all order and payment collections for real-time updates
  static Stream<bool> getOrdersChangeStream() {
    try {
      late StreamController<bool> controller;
      late List<StreamSubscription> subscriptions;

      controller = StreamController<bool>(
        onListen: () {
          subscriptions = [
            _firestore.collection(_ordersCollection).snapshots().listen((_) {
              if (!controller.isClosed) controller.add(true);
            }),
            _firestore.collection(_instantOrdersUpiCollection).snapshots().listen((_) {
              if (!controller.isClosed) controller.add(true);
            }),
            _firestore.collection(_instantOrdersCashCollection).snapshots().listen((_) {
              if (!controller.isClosed) controller.add(true);
            }),
            _firestore.collection(_paymentsCollection).snapshots().listen((_) {
              if (!controller.isClosed) controller.add(true);
            }),
          ];
        },
        onCancel: () {
          for (final sub in subscriptions) {
            sub.cancel();
          }
        },
      );

      return controller.stream;
    } catch (e) {
      print('❌ Error in getOrdersChangeStream: $e');
      return Stream.value(false);
    }
  }
  

  /// NEW: Get real-time dashboard stats stream
  static Stream<Map<String, dynamic>> getDashboardStatsStream() {
    return getOrdersChangeStream().asyncMap((_) async {
      return await getDashboardStats();
    });
  }

  /// Get current user data
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        // Get additional user data from Firestore if needed
        final userDoc = await _firestore
            .collection(_adminCollection)
            .where('email', isEqualTo: user.email)
            .limit(1)
            .get();

        if (userDoc.docs.isNotEmpty) {
          final userData = userDoc.docs.first.data();
          return {
            'id': user.uid,
            'email': user.email,
            'name': userData['name'] ?? user.displayName ?? 'Admin',
            'role': userData['role'] ?? 'admin',
            'firebaseUid': user.uid,
          };
        }

        // Return basic Firebase user data if no Firestore doc
        return {
          'id': user.uid,
          'email': user.email,
          'name': user.displayName ?? 'Admin',
          'role': 'admin',
          'firebaseUid': user.uid,
        };
      }

      return null;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  /// Authenticate user with email and password using Firebase Auth
  static Future<Map<String, dynamic>?> authenticateUser({
    required String email,
    required String password,
  }) async {
    try {
      print('🔐 Attempting to authenticate user: $email');
      
      // Sign in with Firebase Auth
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final User? user = result.user;

      if (user != null) {
        print('✅ Firebase Auth successful for user: $email');

        // Check if user exists in admin collection
        final userDoc = await _firestore
            .collection(_adminCollection)
            .where('email', isEqualTo: email.toLowerCase())
            .where('isActive', isEqualTo: true)
            .limit(1)
            .get();

        if (userDoc.docs.isNotEmpty) {
          final userData = userDoc.docs.first.data();
          print('✅ Admin found in Firestore: ${userData['name']}');
          
          return {
            'id': user.uid,
            'email': user.email,
            'name': userData['name'],
            'role': userData['role'] ?? 'admin',
            'firebaseUid': user.uid,
          };
        } else {
          // If not in admin collection, sign out and return null
          print('❌ User not found in admin collection, signing out');
          await _auth.signOut();
          return null;
        }
      }

      return null;
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      switch (e.code) {
        case 'user-not-found':
          throw Exception('No user found for that email.');
        case 'wrong-password':
          throw Exception('Wrong password provided.');
        case 'invalid-email':
          throw Exception('Invalid email address.');
        case 'user-disabled':
          throw Exception('User account has been disabled.');
        case 'too-many-requests':
          throw Exception('Too many failed attempts. Try again later.');
        default:
          throw Exception('Authentication failed: ${e.message}');
      }
    } catch (e) {
      print('❌ Error authenticating user: $e');
      throw Exception('Authentication failed. Please try again.');
    }
  }

  /// Create admin user with Firebase Auth and Firestore
  static Future<bool> createAdminUser({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Check if admin already exists in Firestore
      final existingAdmin = await _firestore
          .collection(_adminCollection)
          .where('email', isEqualTo: email.toLowerCase())
          .get();

      if (existingAdmin.docs.isNotEmpty) {
        print('Admin with email $email already exists in Firestore');
        return false;
      }

      // Create user with Firebase Auth
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final User? user = result.user;

      if (user != null) {
        // Update user profile
        await user.updateDisplayName(name);

        // Create admin document in Firestore
        final adminData = {
          'email': email.toLowerCase(),
          'name': name,
          'role': 'admin',
          'firebaseUid': user.uid,
          'createdAt': Timestamp.now(),
          'isActive': true,
        };

        await _firestore.collection(_adminCollection).add(adminData);

        print('Admin user created successfully: $email');
        return true;
      }

      return false;
    } on FirebaseAuthException catch (e) {
      print('Error creating admin user: ${e.code} - ${e.message}');
      switch (e.code) {
        case 'weak-password':
          throw Exception('The password provided is too weak.');
        case 'email-already-in-use':
          throw Exception('The account already exists for that email.');
        case 'invalid-email':
          throw Exception('Invalid email address.');
        default:
          throw Exception('Failed to create account: ${e.message}');
      }
    } catch (e) {
      print('Error creating admin user: $e');
      return false;
    }
  }
/// Send password reset email
static Future<bool> sendPasswordResetEmail(String email) async {
  try {
    await _auth.sendPasswordResetEmail(email: email.trim());
    print('✅ Password reset email sent to: $email');
    return true;
  } on FirebaseAuthException catch (e) {
    print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
    rethrow;
  } catch (e) {
    print('❌ Error sending password reset email: $e');
    return false;
  }
}

  /// Sign out current user
  static Future<void> logout() async {
    try {
      await _auth.signOut();
      print('✅ User signed out successfully');
    } catch (e) {
      print('❌ Error signing out: $e');
      throw Exception('Logout failed: $e');
    }
  }

  /// Get all admin users (for management)
  static Future<List<Map<String, dynamic>>> getAllAdminUsers() async {
    try {
      final adminsSnapshot = await _firestore
          .collection(_adminCollection)
          .where('role', isEqualTo: 'admin')
          .orderBy('createdAt', descending: true)
          .get();

      return adminsSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error fetching admin users: $e');
      return [];
    }
  }

  /// Delete admin user
  static Future<bool> deleteAdminUser(String adminId) async {
    try {
      await _firestore.collection(_adminCollection).doc(adminId).delete();
      print('Admin user deleted successfully: $adminId');
      return true;
    } catch (e) {
      print('Error deleting admin user: $e');
      return false;
    }
  }

  /// Update admin user status
  static Future<bool> updateAdminUserStatus(String adminId, bool isActive) async {
    try {
      await _firestore.collection(_adminCollection).doc(adminId).update({
        'isActive': isActive,
        'updatedAt': Timestamp.now(),
      });
      print('Admin user status updated: $adminId -> $isActive');
      return true;
    } catch (e) {
      print('Error updating admin user status: $e');
      return false;
    }
  }

  /// Create a new offer
  static Future<String?> createOffer(Offer offer) async {
    try {
      print('📝 Creating offer: ${offer.offerName} for item: ${offer.itemName}');
      
      final docRef = await _firestore
          .collection(_offersCollection)
          .add(offer.toMap());
          
      print('✅ Offer created successfully with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error creating offer: $e');
      return null;
    }
  }

  /// Get all offers without composite index requirement
  static Stream<List<Offer>> getOffers() {
    try {
      print('📱 Loading offers with simplified query...');
      
      // Simple query without orderBy to avoid composite index requirement
      return _firestore
          .collection(_offersCollection)
          .where('isActive', isEqualTo: true)
          .snapshots()
          .map((snap) {
            print('📦 Retrieved ${snap.docs.length} offers from Firestore');
            final offers = snap.docs
                .map((doc) => Offer.fromFirestore(doc))
                .toList();
            
            // Sort in memory instead of using orderBy in query
            offers.sort((a, b) => b.createdAt.compareTo(a.createdAt));
            print('✅ Offers sorted in memory by creation date');
            
            return offers;
          });
    } catch (e) {
      print('❌ Error in getOffers stream: $e');
      // Return empty stream on error to prevent app crashes
      return Stream.value([]);
    }
  }

  /// Get offers for a specific item (simplified query)
  static Stream<List<Offer>> getOffersForItem(String itemId) {
    try {
      return _firestore
          .collection(_offersCollection)
          .where('itemId', isEqualTo: itemId)
          .where('isActive', isEqualTo: true)
          .snapshots()
          .map((snap) {
            final offers = snap.docs
                .map((doc) => Offer.fromFirestore(doc))
                .toList();
            
            // Sort in memory
            offers.sort((a, b) => b.createdAt.compareTo(a.createdAt));
            return offers;
          });
    } catch (e) {
      print('❌ Error in getOffersForItem stream: $e');
      return Stream.value([]);
    }
  }

  /// Update offer
  static Future<bool> updateOffer(Offer offer) async {
    try {
      await _firestore
          .collection(_offersCollection)
          .doc(offer.id)
          .update(offer.toMap());
      print('✅ Offer updated successfully: ${offer.id}');
      return true;
    } catch (e) {
      print('❌ Error updating offer: $e');
      return false;
    }
  }

  /// Delete offer
  static Future<bool> deleteOffer(String offerId) async {
    try {
      await _firestore
          .collection(_offersCollection)
          .doc(offerId)
          .delete();
      print('✅ Offer deleted successfully: $offerId');
      return true;
    } catch (e) {
      print('❌ Error deleting offer: $e');
      return false;
    }
  }

  /// Deactivate offer (soft delete)
  static Future<bool> deactivateOffer(String offerId) async {
    try {
      await _firestore
          .collection(_offersCollection)
          .doc(offerId)
          .update({
            'isActive': false,
            'deactivatedAt': Timestamp.now(),
          });
      print('✅ Offer deactivated successfully: $offerId');
      return true;
    } catch (e) {
      print('❌ Error deactivating offer: $e');
      return false;
    }
  }
    /// Update shop open/close status in admin document
  static Future<bool> updateShopStatus(bool isOpen) async {
    try {
      final email = _auth.currentUser?.email;
      if (email == null) {
        print('❌ No user logged in');
        return false;
      }

      print('🏪 Updating shop status for admin: $email to ${isOpen ? "OPEN" : "CLOSED"}');

      final adminDocs = await _firestore
          .collection(_adminCollection)
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (adminDocs.docs.isEmpty) {
        print('❌ Admin document not found for email: $email');
        return false;
      }

      await adminDocs.docs.first.reference.update({
        'isShopOpen': isOpen,
        'updatedAt': Timestamp.now(),
      });

      print('✅ Shop status updated successfully to: ${isOpen ? "OPEN" : "CLOSED"}');
      return true;
    } catch (e) {
      print('❌ Error updating shop status: $e');
      return false;
    }
  }

  /// Get shop status stream for real-time updates
  static Stream<bool> getShopStatusStream() {
    try {
      final email = _auth.currentUser?.email;
      if (email == null) {
        return Stream.value(true); // Default to open if no user
      }

      return _firestore
          .collection(_adminCollection)
          .where('email', isEqualTo: email)
          .limit(1)
          .snapshots()
          .map((snapshot) {
        if (snapshot.docs.isEmpty) return true;
        return snapshot.docs.first.data()['isShopOpen'] ?? true;
      });
    } catch (e) {
      print('❌ Error in getShopStatusStream: $e');
      return Stream.value(true);
    }
  }


  /// NEW: Get categories stream (only categoryName with random document IDs)
  static Stream<List<Map<String, dynamic>>> getCategories() {
    try {
      print('📱 Loading categories...');
      return _firestore
          .collection(_categoriesCollection)
          .orderBy('categoryName')
          .snapshots()
          .map((snap) => snap.docs.map((doc) {
                final data = doc.data();
                data['id'] = doc.id; // Random document ID
                return data; // Contains only categoryName and id
              }).toList());
    } catch (e) {
      print('❌ Error in getCategories stream: $e');
      return Stream.value([]);
    }
  }

  /// NEW: Add category to categories collection (only categoryName)
  static Future<String?> addCategory(String categoryName) async {
    try {
      // Check if category already exists
      final existingCategory = await _firestore
          .collection(_categoriesCollection)
          .where('categoryName', isEqualTo: categoryName)
          .limit(1)
          .get();

      if (existingCategory.docs.isNotEmpty) {
        print('ℹ️ Category "$categoryName" already exists');
        return existingCategory.docs.first.id;
      }

      // Add new category with random document ID
      final docRef = await _firestore
          .collection(_categoriesCollection)
          .add({'categoryName': categoryName});

      print('✅ Category "$categoryName" added with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error adding category: $e');
      return null;
    }
  }

  /// NEW: Update category name
  static Future<bool> updateCategory(String categoryId, String newCategoryName) async {
    try {
      await _firestore
          .collection(_categoriesCollection)
          .doc(categoryId)
          .update({
            'categoryName': newCategoryName,
            'updatedAt': Timestamp.now(),
          });
      print('✅ Category updated to "$newCategoryName"');
      return true;
    } catch (e) {
      print('❌ Error updating category: $e');
      return false;
    }
  }

  /// NEW: Delete category (only if no items are using it)
  static Future<bool> deleteCategory(String categoryId, String categoryName) async {
    try {
      // Check if any items are using this category
      final itemsWithCategory = await _firestore
          .collection(_itemsCollection)
          .where('category', isEqualTo: categoryName)
          .limit(1)
          .get();

      if (itemsWithCategory.docs.isNotEmpty) {
        print('❌ Cannot delete category "$categoryName" - items are using it');
        return false;
      }

      // Delete category
      await _firestore
          .collection(_categoriesCollection)
          .doc(categoryId)
          .delete();

      print('✅ Category "$categoryName" deleted successfully');
      return true;
    } catch (e) {
      print('❌ Error deleting category: $e');
      return false;
    }
  }

  /// NEW: Ensure category exists when adding/updating items
  static Future<void> _ensureCategoryExists(String categoryName) async {
    try {
      // Check if category exists
      final existingCategory = await _firestore
          .collection(_categoriesCollection)
          .where('categoryName', isEqualTo: categoryName)
          .limit(1)
          .get();

      if (existingCategory.docs.isEmpty) {
        // Add category if it doesn't exist
        await addCategory(categoryName);
        print('✅ Category "$categoryName" auto-created');
      }
    } catch (e) {
      print('❌ Error ensuring category exists: $e');
    }
  }

  /// NEW: Get items count for each category
  static Future<Map<String, int>> getCategoriesWithItemCount() async {
    try {
      final categoryCounts = <String, int>{};

      // Get all categories
      final categoriesSnapshot = await _firestore
          .collection(_categoriesCollection)
          .get();

      for (final categoryDoc in categoriesSnapshot.docs) {
        final categoryName = categoryDoc.data()['categoryName'];
        
        // Count items for this category
        final itemsSnapshot = await _firestore
            .collection(_itemsCollection)
            .where('category', isEqualTo: categoryName)
            .get();
        
        categoryCounts[categoryName] = itemsSnapshot.docs.length;
      }

      return categoryCounts;
    } catch (e) {
      print('❌ Error getting categories with item count: $e');
      return {};
    }
  }

  static Stream<List<CafeItem>> getCafeItems() {
    return _firestore
        .collection(_itemsCollection)
        .snapshots()
        .map(
          (snap) =>
              snap.docs
                  .map((doc) => CafeItem.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  /// Get items by category (unchanged - uses foreign key relationship)
  static Stream<List<CafeItem>> getItemsByCategory(String category) {
    try {
      return _firestore
          .collection(_itemsCollection)
          .where('category', isEqualTo: category)
          .snapshots()
          .map((snap) => snap.docs
              .map((doc) => CafeItem.fromMap(doc.data(), doc.id))
              .toList());
    } catch (e) {
      print('❌ Error in getItemsByCategory stream: $e');
      return Stream.value([]);
    }
  }

  /// UPDATED: Add cafe item with auto-category creation
  static Future<String> addCafeItem(CafeItem item) async {
    // Ensure category exists in categories collection
    await _ensureCategoryExists(item.category);

    final docRef = await _firestore
        .collection(_itemsCollection)
        .add(item.toMap());

    return docRef.id;
  }

  /// UPDATED: Update cafe item with auto-category creation
  static Future<void> updateCafeItem(CafeItem item) async {
    // Ensure category exists in categories collection
    await _ensureCategoryExists(item.category);

    await _firestore
        .collection(_itemsCollection)
        .doc(item.id)
        .update(item.toMap());
  }

  /// Extract public_id from Cloudinary URL
  static String? _extractPublicId(String imageUrl) {
    try {
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;

      // Find the version segment (starts with 'v')
      final vIndex = pathSegments.indexWhere((s) => s.startsWith('v'));
      if (vIndex == -1 || vIndex >= pathSegments.length - 1) return null;

      // Get everything after the version segment
      final publicIdWithExtension = pathSegments.sublist(vIndex + 1).join('/');

      // Remove file extension
      final publicId = publicIdWithExtension.contains('.')
          ? publicIdWithExtension.substring(0, publicIdWithExtension.lastIndexOf('.'))
          : publicIdWithExtension;

      return publicId;
    } catch (e) {
      print('❌ Error extracting public ID: $e');
      return null;
    }
  }

  /// Delete all offers associated with an item
  static Future<void> _deleteOffersForItem(String itemId) async {
    try {
      print('🗑️ Deleting offers for item: $itemId');

      final offersSnapshot = await _firestore
          .collection(_offersCollection)
          .where('itemId', isEqualTo: itemId)
          .get();

      if (offersSnapshot.docs.isNotEmpty) {
        final batch = _firestore.batch();

        for (final doc in offersSnapshot.docs) {
          batch.delete(doc.reference);
        }

        await batch.commit();
        print('✅ Deleted ${offersSnapshot.docs.length} offers for item: $itemId');
      } else {
        print('ℹ️ No offers found for item: $itemId');
      }
    } catch (e) {
      print('❌ Error deleting offers for item $itemId: $e');
      // Don't throw error, just log it
    }
  }

  /// UPDATED: Delete cafe item (simplified - no category cleanup needed)
  static Future<bool> deleteCafeItem(String itemId) async {
    try {
      print('🚀 Starting deletion process for item: $itemId');

      // First, get the item to retrieve details
      final itemDoc = await _firestore
          .collection(_itemsCollection)
          .doc(itemId)
          .get();

      if (!itemDoc.exists) {
        print('❌ Item not found: $itemId');
        return false;
      }

      final itemData = itemDoc.data()!;
      final imageUrl = itemData['img_url'] as String?;
      final itemName = itemData['name'] as String? ?? 'Unknown Item';

      print('📋 Item details - Name: $itemName, Image URL: ${imageUrl ?? "No image"}');

      // Step 1: Delete associated offers first
      print('🗑️ Step 1: Deleting associated offers...');
      await _deleteOffersForItem(itemId);

      // Step 2: Delete the item document from Firestore
      print('🗑️ Step 2: Deleting from Firestore...');
      await _firestore
          .collection(_itemsCollection)
          .doc(itemId)
          .delete();

      print('✅ Item deleted from Firestore: $itemId');

      // Step 3: Log image deletion requirement
      if (imageUrl != null && imageUrl.isNotEmpty) {
        final publicId = _extractPublicId(imageUrl);
        print('ℹ️ Step 3: Image deletion required for public_id: $publicId');
        print('⚠️ Note: Client-side Cloudinary deletion requires backend implementation');
      }

      print('🎉 Item deletion completed successfully for "$itemName"');
      return true;
    } catch (e) {
      print('❌ Error deleting cafe item: $e');
      return false;
    }
  }

  // Image Upload (unchanged)
  static Future<String?> uploadImage(
    File imageFile,
    String itemId, {
    String? existingImageUrl,
  }) async {
    try {
      print('📤 Starting Cloudinary upload for item: $itemId');

      // Note about old image deletion
      if (existingImageUrl != null && existingImageUrl.isNotEmpty) {
        final publicId = _extractPublicId(existingImageUrl);
        print('🗑️ Old image public_id: $publicId (requires backend deletion)');
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final publicId = 'item_${itemId}_$timestamp';

      final response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: 'cafe_items',
          publicId: publicId,
          resourceType: CloudinaryResourceType.Image,
        ),
      );

      print('✅ Cloudinary upload successful: ${response.secureUrl}');
      return response.secureUrl;
    } catch (e) {
      print('❌ Error uploading image to Cloudinary: $e');
      return null;
    }
  }

  // Method to reduce item quantities when order is served (unchanged)
  static Future<bool> reduceItemQuantities(List<order_model.OrderItem> orderItems) async {
    try {
      print('📦 Starting inventory reduction for ${orderItems.length} items');

      // Use a batch write for atomic operations
      final batch = _firestore.batch();

      for (final orderItem in orderItems) {
        print('🔄 Processing item: ${orderItem.productName} (ID: ${orderItem.productId}), Quantity to reduce: ${orderItem.quantity}');

        // Get the item document reference
        final itemRef = _firestore.collection(_itemsCollection).doc(orderItem.productId);

        // Get current item data
        final itemDoc = await itemRef.get();

        if (!itemDoc.exists) {
          print('⚠️ Warning: Item ${orderItem.productId} not found in database');
          continue;
        }

        final currentData = itemDoc.data()!;
        final currentQuantity = currentData['quantity'] ?? 0;
        final newQuantity = currentQuantity - orderItem.quantity;

        print('📊 Item ${orderItem.productName}: Current quantity = $currentQuantity, Reducing by ${orderItem.quantity}, New quantity = $newQuantity');

        // Ensure quantity doesn't go below 0
        final finalQuantity = newQuantity < 0 ? 0 : newQuantity;

        // Add to batch
        batch.update(itemRef, {
          'quantity': finalQuantity,
          'updatedAt': Timestamp.now(),
        });
      }

      // Execute all updates atomically
      await batch.commit();
      print('✅ Inventory reduction completed successfully');
      return true;
    } catch (e) {
      print('❌ Error reducing item quantities: $e');
      return false;
    }
  }

  // Method to restore item quantities if order is cancelled after being served (unchanged)
  static Future<bool> restoreItemQuantities(List<order_model.OrderItem> orderItems) async {
    try {
      print('🔄 Starting inventory restoration for ${orderItems.length} items');

      final batch = _firestore.batch();

      for (final orderItem in orderItems) {
        final itemRef = _firestore.collection(_itemsCollection).doc(orderItem.productId);

        // Get current item data
        final itemDoc = await itemRef.get();

        if (!itemDoc.exists) {
          print('⚠️ Warning: Item ${orderItem.productId} not found in database');
          continue;
        }

        final currentData = itemDoc.data()!;
        final currentQuantity = currentData['quantity'] ?? 0;
        final newQuantity = currentQuantity + orderItem.quantity;

        print('📈 Restoring ${orderItem.productName}: Current quantity = $currentQuantity, Adding ${orderItem.quantity}, New quantity = $newQuantity');

        batch.update(itemRef, {
          'quantity': newQuantity,
          'updatedAt': Timestamp.now(),
        });
      }

      await batch.commit();
      print('✅ Inventory restoration completed successfully');
      return true;
    } catch (e) {
      print('❌ Error restoring item quantities: $e');
      return false;
    }
  }

  static Stream<List<order_model.Order>> getOrders() {
    return _firestore
        .collection(_ordersCollection)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => order_model.Order.fromFirestore(doc))
                  .toList(),
        );
  }

  // UPDATED: Now includes inventory management with order parameter
  static Future<bool> updateOrderStatus(
    String documentId,
    order_model.OrderStatus status, {
    order_model.Order? order,
  }) async {
    try {
      final Map<String, dynamic> updateData = {
        'status': status.name,
      };

      if (status == order_model.OrderStatus.served) {
        updateData['served_time'] = Timestamp.now();

        // NEW: Reduce inventory when order is served
        if (order != null) {
          final orderItems = List<order_model.OrderItem>.from(order.items);
          final inventoryReduced = await reduceItemQuantities(orderItems);

          if (!inventoryReduced) {
            print('⚠️ Warning: Failed to reduce inventory for order ${order.orderId}');
            // You might want to throw an exception here to prevent marking as served
            // throw Exception('Failed to update inventory');
          }
        }
      }

      await _firestore
          .collection(_ordersCollection)
          .doc(documentId)
          .update(updateData);

      return true;
    } catch (e) {
      print('❌ Error updating order status: $e');
      return false;
    }
  }

  static Future<order_model.Order?> getOrderById(String orderId) async {
    try {
      final doc = await _firestore.collection(_ordersCollection).doc(orderId).get();

      if (doc.exists) {
        return order_model.Order.fromFirestore(doc);
      }

      return null;
    } catch (e) {
      print('❌ Error getting order by ID: $e');
      return null;
    }
  }

  // This is the key method for QR scanning - search by order_id field
  static Future<order_model.Order?> getOrderByOrderId(String orderId) async {
    try {
      print('🔍 Searching for order with order_id: $orderId');

      final querySnapshot = await _firestore
          .collection(_ordersCollection)
          .where('order_id', isEqualTo: orderId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        print('✅ Order found: ${doc.data()}');
        return order_model.Order.fromFirestore(doc);
      }

      print('❌ No order found with order_id: $orderId');
      return null;
    } catch (e) {
      print('❌ Error getting order by order_id: $e');
      return null;
    }
  }

  static Future<void> addOrder(order_model.Order order) async {
    try {
      await _firestore
          .collection(_ordersCollection)
          .doc(order.id)
          .set(order.toMap());
    } catch (e) {
      print('❌ Error adding order: $e');
      rethrow;
    }
  }

  // NEW: Add instant UPI order to separate collection
  static Future<void> addInstantUpiOrder(order_model.Order order) async {
    try {
      print('💳 Adding UPI instant order to collection: $_instantOrdersUpiCollection');
      await _firestore
          .collection(_instantOrdersUpiCollection)
          .add(order.toMap());
      print('✅ UPI instant order added successfully: ${order.orderId}');
    } catch (e) {
      print('❌ Error adding UPI instant order: $e');
      rethrow;
    }
  }

  // NEW: Add instant Cash order to separate collection
  static Future<void> addInstantCashOrder(order_model.Order order) async {
    try {
      print('💰 Adding Cash instant order to collection: $_instantOrdersCashCollection');
      await _firestore
          .collection(_instantOrdersCashCollection)
          .add(order.toMap());
      print('✅ Cash instant order added successfully: ${order.orderId}');
    } catch (e) {
      print('❌ Error adding Cash instant order: $e');
      rethrow;
    }
  }

  // NEW: Generic method to add instant order based on payment method
  static Future<void> addInstantOrder(order_model.Order order, String paymentMethod) async {
    try {
      print('📝 Adding instant order with payment method: $paymentMethod');

      if (paymentMethod.toLowerCase() == 'upi') {
        await addInstantUpiOrder(order);
      } else if (paymentMethod.toLowerCase() == 'cash') {
        await addInstantCashOrder(order);
      } else {
        print('⚠️ Unknown payment method: $paymentMethod, defaulting to UPI collection');
        await addInstantUpiOrder(order);
      }
    } catch (e) {
      print('❌ Error adding instant order: $e');
      rethrow;
    }
  }

  // NEW: Get instant UPI orders
  static Stream<List<order_model.Order>> getInstantUpiOrders() {
    return _firestore
        .collection(_instantOrdersUpiCollection)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => order_model.Order.fromFirestore(doc))
                  .toList(),
        );
  }

  // NEW: Get instant Cash orders
  static Stream<List<order_model.Order>> getInstantCashOrders() {
    return _firestore
        .collection(_instantOrdersCashCollection)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => order_model.Order.fromFirestore(doc))
                  .toList(),
        );
  }

  /// NEW: Get detailed revenue breakdown for today's dashboard
  static Future<Map<String, dynamic>> getTodayRevenueBreakdown() async {
    try {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final todayEnd = todayStart.add(const Duration(days: 1));

      print('Fetching revenue breakdown for date range: $todayStart to $todayEnd');

      double instantCashRevenue = 0;
      double instantUpiRevenue = 0;
      double paymentCollectionRevenue = 0;

      // Get instant UPI orders revenue for today
      final instantUpiSnapshot = await _firestore
          .collection(_instantOrdersUpiCollection)
          .where('created_at', isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart))
          .where('created_at', isLessThan: Timestamp.fromDate(todayEnd))
          .get();

      print('Found ${instantUpiSnapshot.docs.length} instant UPI orders for today');

      for (final doc in instantUpiSnapshot.docs) {
        final data = doc.data();
        final totalAmount = (data['total_amount'] ?? 0).toDouble();
        final status = data['status']?.toString().toLowerCase() ?? 'pending';

        // Add to revenue if not cancelled
        if (status != 'cancelled') {
          instantUpiRevenue += totalAmount;
        }

        print('Instant UPI Order: ${data['order_id']}, Status: $status, Amount: $totalAmount');
      }

      // Get instant Cash orders revenue for today
      final instantCashSnapshot = await _firestore
          .collection(_instantOrdersCashCollection)
          .where('created_at', isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart))
          .where('created_at', isLessThan: Timestamp.fromDate(todayEnd))
          .get();

      print('Found ${instantCashSnapshot.docs.length} instant Cash orders for today');

      for (final doc in instantCashSnapshot.docs) {
        final data = doc.data();
        final totalAmount = (data['total_amount'] ?? 0).toDouble();
        final status = data['status']?.toString().toLowerCase() ?? 'pending';

        // Add to revenue if not cancelled
        if (status != 'cancelled') {
          instantCashRevenue += totalAmount;
        }

        print('Instant Cash Order: ${data['order_id']}, Status: $status, Amount: $totalAmount');
      }

      // NEW: Get payments from user app (separate collection)
      final paymentsSnapshot = await _firestore
          .collection(_paymentsCollection)
          .where('created_at', isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart))
          .where('created_at', isLessThan: Timestamp.fromDate(todayEnd))
          .get();

      print('Found ${paymentsSnapshot.docs.length} user app payments for today');

      for (final doc in paymentsSnapshot.docs) {
        final data = doc.data();
        final amount = (data['amount'] ?? 0).toDouble();
        final status = data['status']?.toString().toLowerCase() ?? 'pending';

        // Add to revenue if payment is successful
        if (status == 'success' || status == 'completed') {
          paymentCollectionRevenue += amount;
        }

        print('User Payment: ${data['payment_id'] ?? doc.id}, Status: $status, Amount: $amount');
      }

      // Get regular orders revenue for today (payment collection)
      final regularOrdersSnapshot = await _firestore
          .collection(_ordersCollection)
          .where('created_at', isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart))
          .where('created_at', isLessThan: Timestamp.fromDate(todayEnd))
          .get();

      print('Found ${regularOrdersSnapshot.docs.length} regular orders for today');

      for (final doc in regularOrdersSnapshot.docs) {
        final data = doc.data();
        final totalAmount = (data['total_amount'] ?? 0).toDouble();
        final status = data['status']?.toString().toLowerCase() ?? 'pending';

        // Add to revenue if not cancelled
        if (status != 'cancelled') {
          paymentCollectionRevenue += totalAmount;
        }

        print('Regular Order: ${data['order_id']}, Status: $status, Amount: $totalAmount');
      }

      // Calculate totals
      final totalCashRevenue = instantCashRevenue; // Only instant cash for cash total
      final totalUpiRevenue = instantUpiRevenue + paymentCollectionRevenue; // UPI instant + payment collection + user payments
      final totalRevenue = totalCashRevenue + totalUpiRevenue;

      print('Revenue breakdown calculated:');
      print('- Instant Cash Revenue: ₹$instantCashRevenue');
      print('- Instant UPI Revenue: ₹$instantUpiRevenue');
      print('- Payment Collection Revenue: ₹$paymentCollectionRevenue');
      print('- Total Cash Revenue: ₹$totalCashRevenue');
      print('- Total UPI Revenue: ₹$totalUpiRevenue');
      print('- Total Revenue: ₹$totalRevenue');

      return {
        'totalRevenue': totalRevenue,
        'cashRevenue': totalCashRevenue,
        'upiRevenue': totalUpiRevenue,
        'instantCashRevenue': instantCashRevenue,
        'instantUpiRevenue': instantUpiRevenue,
        'paymentCollectionRevenue': paymentCollectionRevenue,
        'instantCashCount': instantCashSnapshot.docs.length,
        'instantUpiCount': instantUpiSnapshot.docs.length,
        'paymentCollectionCount': regularOrdersSnapshot.docs.length,
        'userPaymentCount': paymentsSnapshot.docs.length,
      };
    } catch (e) {
      print('Error fetching today revenue breakdown: $e');

      // Return default values if there's an error
      return {
        'totalRevenue': 0.0,
        'cashRevenue': 0.0,
        'upiRevenue': 0.0,
        'instantCashRevenue': 0.0,
        'instantUpiRevenue': 0.0,
        'paymentCollectionRevenue': 0.0,
        'instantCashCount': 0,
        'instantUpiCount': 0,
        'paymentCollectionCount': 0,
        'userPaymentCount': 0,
      };
    }
  }

  /// UPDATED: Enhanced getDashboardStats to use revenue breakdown
  static Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final todayEnd = todayStart.add(const Duration(days: 1));

      print('Fetching stats for date range: $todayStart to $todayEnd');

      // Get revenue breakdown
      final revenueBreakdown = await getTodayRevenueBreakdown();

      // Get today's total orders count (from all collections)
      final regularOrdersSnapshot = await _firestore
          .collection(_ordersCollection)
          .where('created_at', isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart))
          .where('created_at', isLessThan: Timestamp.fromDate(todayEnd))
          .get();

      final instantUpiSnapshot = await _firestore
          .collection(_instantOrdersUpiCollection)
          .where('created_at', isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart))
          .where('created_at', isLessThan: Timestamp.fromDate(todayEnd))
          .get();

      final instantCashSnapshot = await _firestore
          .collection(_instantOrdersCashCollection)
          .where('created_at', isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart))
          .where('created_at', isLessThan: Timestamp.fromDate(todayEnd))
          .get();

      final totalTodayOrders = regularOrdersSnapshot.docs.length +
          instantUpiSnapshot.docs.length +
          instantCashSnapshot.docs.length;

      // Count pending orders from regular orders only (instant orders are automatically served)
      int todayPendingCount = 0;
      for (final doc in regularOrdersSnapshot.docs) {
        final data = doc.data();
        final status = data['status']?.toString().toLowerCase() ?? 'pending';
        if (status == 'pending') {
          todayPendingCount++;
        }
      }

      // Get total items count from item collection
      final totalItemsSnapshot = await _firestore
          .collection(_itemsCollection)
          .get();
      
      final totalItemsCount = totalItemsSnapshot.docs.length;

      print('Statistics calculated:');
      print('- Today Orders: $totalTodayOrders');
      print('- Today Revenue: ₹${revenueBreakdown['totalRevenue']}');
      print('- Today Pending: $todayPendingCount');
      print('- Total Items: $totalItemsCount');

      return {
        'todayOrders': totalTodayOrders,
        'todayRevenue': revenueBreakdown['totalRevenue'],
        'pendingOrders': todayPendingCount,
        'availableItems': totalItemsCount,
        // Add revenue breakdown data
        'revenueBreakdown': revenueBreakdown,
      };
    } catch (e) {
      print('Error fetching dashboard stats: $e');
      
      // Return default values if there's an error
      return {
        'todayOrders': 0,
        'todayRevenue': 0.0,
        'pendingOrders': 0,
        'availableItems': 0,
        'revenueBreakdown': {
          'totalRevenue': 0.0,
          'cashRevenue': 0.0,
          'upiRevenue': 0.0,
          'instantCashRevenue': 0.0,
          'instantUpiRevenue': 0.0,
          'paymentCollectionRevenue': 0.0,
          'instantCashCount': 0,
          'instantUpiCount': 0,
          'paymentCollectionCount': 0,
          'userPaymentCount': 0,
        },
      };
    }
  }
}
