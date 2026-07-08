// lib/services/notification_service.dart

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notification.dart';
import '../models/cafe_item.dart';
import '../models/order.dart' as order_model;

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AudioPlayer _audioPlayer = AudioPlayer();

  StreamSubscription<QuerySnapshot>? _notificationsListener;
  StreamSubscription<QuerySnapshot>? _ordersListener;
  StreamSubscription<QuerySnapshot>? _itemsListener;

  Set<String> _processedOrderIds = {};
  Map<String, int> _lastKnownStock = {};
  Set<String> _lowStockAlertedItems = {}; // NEW: Track items already alerted
  bool _isFirstLoad = true;
  Set<String> _existingNotificationIds = {};

  // Silent mode functionality
  bool _isSilentMode = false;
  static const String _silentModeKey = 'notification_silent_mode';

  bool get isSilentMode => _isSilentMode;

  // Initialize silent mode from SharedPreferences
  Future<void> initializeSilentMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isSilentMode = prefs.getBool(_silentModeKey) ?? false;
      debugPrint('📱 Silent mode initialized: $_isSilentMode');
    } catch (e) {
      debugPrint('❌ Error initializing silent mode: $e');
      _isSilentMode = false;
    }
  }

  // Toggle silent mode
  Future<void> toggleSilentMode() async {
    try {
      _isSilentMode = !_isSilentMode;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_silentModeKey, _isSilentMode);
      debugPrint('🔔 Silent mode toggled to: $_isSilentMode');
    } catch (e) {
      debugPrint('❌ Error toggling silent mode: $e');
    }
  }

  // Start listening to real-time notifications
  void startListening() {
    debugPrint('🎧 Starting notification listeners...');
    initializeSilentMode();
    _startNotificationsListener();
    _startOrdersListener();
    _startItemsListener();
  }

  // Listen to notifications collection
  void _startNotificationsListener() {
    _notificationsListener = _firestore
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      if (_isFirstLoad) {
        // On first load, just store existing notification IDs
        _existingNotificationIds =
            snapshot.docs.map((doc) => doc.id).toSet();
        _isFirstLoad = false;
        debugPrint('📋 Loaded ${_existingNotificationIds.length} existing notifications');
      }
    }, onError: (error) {
      debugPrint('❌ Error in notifications listener: $error');
    });
  }

  // Listen to new orders in real-time (only pending status)
  void _startOrdersListener() {
    _ordersListener = _firestore
        .collection('orders')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .listen((snapshot) {
      if (_isFirstLoad) {
        // On first load, store existing order IDs to prevent notifications
        _processedOrderIds = snapshot.docs.map((doc) => doc.id).toSet();
        debugPrint('📦 Loaded ${_processedOrderIds.length} existing pending orders');
        return;
      }

      // Process new orders
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final orderId = change.doc.id;

          // Only notify if this is a genuinely new order
          if (!_processedOrderIds.contains(orderId)) {
            _processedOrderIds.add(orderId);
            final orderData = change.doc.data() as Map<String, dynamic>;
            _handleNewOrder(orderId, orderData);
          }
        }
      }
    }, onError: (error) {
      debugPrint('❌ Error in orders listener: $error');
    });
  }

  // Listen to item stock changes in real-time
  void _startItemsListener() {
    _itemsListener = _firestore
        .collection('item')
        .snapshots()
        .listen((snapshot) {
      if (_isFirstLoad) {
        // On first load, initialize stock levels without alerts
        for (var doc in snapshot.docs) {
          final item = CafeItem.fromFirestore(doc);
          _lastKnownStock[item.id] = item.quantity;
          
          // UPDATED: Check if item is already low on first load
          // Mark it as alerted to prevent notification on app start
          final lowStockThreshold = (item.quantity * 0.1).ceil();
          if (item.quantity <= lowStockThreshold) {
            _lowStockAlertedItems.add(item.id);
          }
        }
        debugPrint('📊 Initialized stock levels for ${_lastKnownStock.length} items');
        return;
      }

      // Monitor stock changes
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.modified) {
          final item = CafeItem.fromFirestore(change.doc);
          final previousStock = _lastKnownStock[item.id] ?? item.quantity;
          final currentStock = item.quantity;

          // UPDATED: Check if stock crossed the low threshold
          final lowStockThreshold = (item.quantity * 0.1).ceil();
          
          // Only alert if:
          // 1. Stock decreased
          // 2. Current stock is below threshold
          // 3. Previous stock was above threshold (crossing threshold for first time)
          // 4. Haven't already alerted for this item
          if (currentStock < previousStock && 
              currentStock <= lowStockThreshold && 
              previousStock > lowStockThreshold &&
              !_lowStockAlertedItems.contains(item.id)) {
            
            _lowStockAlertedItems.add(item.id); // Mark as alerted
            _handleLowStock(item);
          }
          
          // UPDATED: Reset alert when stock is replenished above threshold
          if (currentStock > lowStockThreshold && 
              _lowStockAlertedItems.contains(item.id)) {
            _lowStockAlertedItems.remove(item.id); // Allow future alerts
            debugPrint('✅ ${item.name} stock replenished, alert reset');
          }

          // Update last known stock
          _lastKnownStock[item.id] = currentStock;
        }
      }
    }, onError: (error) {
      debugPrint('❌ Error in items listener: $error');
    });
  }

  // Handle new order notification
  Future<void> _handleNewOrder(String orderId, Map<String, dynamic> orderData) async {
    try {
      final customerName = orderData['username'] ?? 'Customer';
      final totalAmount = (orderData['totalAmount'] ?? 0.0).toDouble();

      debugPrint('🔔 New order detected: $orderId from $customerName - ₹$totalAmount');

      // Create notification in Firebase
      await _createNotification(
        title: 'New Order Received! 🔔',
        message: 'Order $orderId from $customerName - ₹${totalAmount.toStringAsFixed(2)}',
        type: NotificationType.newOrder,
        data: {'orderId': orderId},
      );

      // PLAY SOUND & VIBRATE for new orders (unless silent mode)
      if (!_isSilentMode) {
        await _playNotificationSound();
        await _triggerVibration();
      }
    } catch (e) {
      debugPrint('❌ Error handling new order: $e');
    }
  }

  // UPDATED: Handle low stock alert (SILENT - no sound, no vibration)
  Future<void> _handleLowStock(CafeItem item) async {
    try {
      debugPrint('⚠️ Low stock detected for ${item.name}: ${item.quantity} left');

      // Create notification in Firebase (IN-APP ONLY)
      await _createNotification(
        title: 'Low Stock Alert! ⚠️',
        message: '${item.name} is running low (${item.quantity} left)',
        type: NotificationType.lowStock,
        data: {'itemId': item.id},
      );

      // NO SOUND, NO VIBRATION for low stock alerts
      debugPrint('📱 Low stock alert created (silent, in-app only)');
    } catch (e) {
      debugPrint('❌ Error handling low stock: $e');
    }
  }

  // Create notification in Firebase
  Future<void> _createNotification({
    required String title,
    required String message,
    required NotificationType type,
    Map<String, dynamic>? data,
  }) async {
    try {
      await _firestore.collection('notifications').add({
        'title': title,
        'message': message,
        'type': type.index,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
        'data': data,
      });
      debugPrint('✅ Notification created: $title');
    } catch (e) {
      debugPrint('❌ Error creating notification: $e');
    }
  }

  // Play notification sound
  Future<void> _playNotificationSound() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('sounds/notification.mp3'));
      debugPrint('🔊 Notification sound played');
    } catch (e) {
      debugPrint('❌ Error playing notification sound: $e');
    }
  }

  // Trigger haptic feedback (vibration)
  Future<void> _triggerVibration() async {
    try {
      await HapticFeedback.mediumImpact();
      debugPrint('📳 Vibration triggered');
    } catch (e) {
      debugPrint('❌ Error triggering vibration: $e');
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
      debugPrint('✅ Notification $notificationId marked as read');
    } catch (e) {
      debugPrint('❌ Error marking notification as read: $e');
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .delete();
      debugPrint('🗑️ Notification $notificationId deleted');
    } catch (e) {
      debugPrint('❌ Error deleting notification: $e');
    }
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    try {
      final snapshot = await _firestore.collection('notifications').get();
      final batch = _firestore.batch();

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      debugPrint('🗑️ All notifications cleared');
    } catch (e) {
      debugPrint('❌ Error clearing all notifications: $e');
    }
  }

  // Stop all listeners
  void dispose() {
    _notificationsListener?.cancel();
    _ordersListener?.cancel();
    _itemsListener?.cancel();
    _audioPlayer.dispose();
    debugPrint('🛑 Notification service disposed');
  }
}
