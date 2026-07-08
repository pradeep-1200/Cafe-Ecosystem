// lib/providers/notification_provider.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<AppNotification> _notifications = [];
  bool _isLoading = false;
  String? _error;
  bool _isSilentMode = false;

  // Getters
  List<AppNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isSilentMode => _isSilentMode;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // Get notifications for today
  List<AppNotification> get todaysNotifications {
    final today = DateTime.now();
    return _notifications.where((n) {
      return n.createdAt.day == today.day &&
          n.createdAt.month == today.month &&
          n.createdAt.year == today.year;
    }).toList();
  }

  // Start listening to notifications
  void startListening() {
    _isLoading = true;
    notifyListeners();

    // Start notification service
    _notificationService.startListening();
    
    // Initialize silent mode
    _notificationService.initializeSilentMode().then((_) {
      _isSilentMode = _notificationService.isSilentMode;
      notifyListeners();
    });

    // Listen to notifications from Firestore
    _firestore
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        _notifications = snapshot.docs
            .map((doc) => AppNotification.fromFirestore(doc))
            .toList();
        _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = 'Failed to load notifications: $error';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  // Toggle silent mode
  Future<void> toggleSilentMode() async {
    try {
      await _notificationService.toggleSilentMode();
      _isSilentMode = _notificationService.isSilentMode;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to toggle silent mode: $e';
      notifyListeners();
    }
  }

  // Stop listening
  void stopListening() {
    _notificationService.dispose();
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _notificationService.markAsRead(notificationId);
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        final updatedNotification = AppNotification(
          id: _notifications[index].id,
          title: _notifications[index].title,
          message: _notifications[index].message,
          type: _notifications[index].type,
          createdAt: _notifications[index].createdAt,
          isRead: true,
          data: _notifications[index].data,
        );
        _notifications[index] = updatedNotification;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to mark notification as read: $e';
      notifyListeners();
    }
  }

  // Mark all as read
  Future<void> markAllAsRead() async {
    try {
      // Update all unread notifications in Firebase
      final batch = _firestore.batch();
      for (var notification in _notifications.where((n) => !n.isRead)) {
        batch.update(
          _firestore.collection('notifications').doc(notification.id),
          {'isRead': true},
        );
      }
      await batch.commit();

      // Update local state
      _notifications = _notifications.map((n) {
        return AppNotification(
          id: n.id,
          title: n.title,
          message: n.message,
          type: n.type,
          createdAt: n.createdAt,
          isRead: true,
          data: n.data,
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to mark all notifications as read: $e';
      notifyListeners();
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _notificationService.deleteNotification(notificationId);
      _notifications.removeWhere((n) => n.id == notificationId);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete notification: $e';
      notifyListeners();
    }
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    try {
      await _notificationService.clearAllNotifications();
      _notifications.clear();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear notifications: $e';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }
}
