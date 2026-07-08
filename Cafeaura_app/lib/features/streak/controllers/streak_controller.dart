// lib/features/streak/controllers/streak_controller.dart
import 'package:flutter/material.dart';
import '../../../services/streak_service.dart';

class StreakController extends ChangeNotifier {
  final StreakService _streakService = StreakService();
  
  int _currentStreak = 0;
  bool _isLoading = false;
  
  int get currentStreak => _currentStreak;
  bool get isLoading => _isLoading;
  
  // Visual state getters for streak icon
  bool get hasStreak => _currentStreak > 0;
  bool get isStreakActive => _currentStreak > 0;
  
  Color get streakColor {
    if (_currentStreak == 0) return Colors.grey.shade400;
    if (_currentStreak < 3) return Colors.orange.shade400;
    if (_currentStreak < 7) return Colors.orange.shade500;
    return Colors.red.shade500; // Hot streak!
  }
  
  double get glowIntensity {
    if (_currentStreak == 0) return 0.1;
    if (_currentStreak < 3) return 0.3;
    if (_currentStreak < 7) return 0.5;
    return 0.8; // Maximum glow
  }
  
  Future<void> loadStreak() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _streakService.checkAndResetStreak();
      _currentStreak = await _streakService.getCurrentStreak();
    } catch (e) {
      print('Error loading streak: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  // This returns the new streak count and whether to show splash
  Future<Map<String, dynamic>> updateStreakAfterPurchase() async {
    try {
      final shouldShowSplash = await _streakService.shouldShowSplash();
      final newStreak = await _streakService.updateStreakAfterPurchase();
      
      _currentStreak = newStreak;
      notifyListeners();
      
      return {
        'streak': newStreak,
        'showSplash': shouldShowSplash,
      };
    } catch (e) {
      print('Error updating streak: $e');
      return {
        'streak': _currentStreak,
        'showSplash': false,
      };
    }
  }
  
  Future<void> markSplashShown() async {
    await _streakService.markSplashShownToday();
  }
}
