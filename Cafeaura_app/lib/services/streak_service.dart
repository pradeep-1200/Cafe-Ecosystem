// lib/services/streak_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class StreakService {
  static const String _currentStreakKey = 'current_streak';
  static const String _lastPurchaseDateKey = 'last_purchase_date';
  static const String _splashShownTodayKey = 'splash_shown_today';
  
  Future<int> getCurrentStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_currentStreakKey) ?? 0;
  }
  
  Future<void> setCurrentStreak(int streak) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentStreakKey, streak);
  }
  
  Future<String?> getLastPurchaseDate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastPurchaseDateKey);
  }
  
  Future<void> setLastPurchaseDate(String date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastPurchaseDateKey, date);
  }
  
  Future<bool> wasSplashShownToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0];
    final lastSplashDate = prefs.getString(_splashShownTodayKey);
    return lastSplashDate == today;
  }
  
  Future<void> markSplashShownToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0];
    await prefs.setString(_splashShownTodayKey, today);
  }
  
  Future<void> checkAndResetStreak() async {
    final lastPurchaseDate = await getLastPurchaseDate();
    if (lastPurchaseDate == null) return;
    
    final today = DateTime.now();
    final lastPurchase = DateTime.parse(lastPurchaseDate);
    final daysDifference = today.difference(lastPurchase).inDays;
    
    // If more than 1 day gap, reset streak
    if (daysDifference > 1) {
      await setCurrentStreak(0);
    }
  }
  
  // This is called after successful payment
  Future<int> updateStreakAfterPurchase() async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final lastPurchaseDate = await getLastPurchaseDate();
    final currentStreak = await getCurrentStreak();
    
    // Check if user already made a purchase today
    if (lastPurchaseDate == today) {
      // Already purchased today, don't increment streak
      return currentStreak;
    }
    
    if (lastPurchaseDate == null) {
      // First ever purchase
      await setCurrentStreak(1);
      await setLastPurchaseDate(today);
      return 1;
    }
    
    final lastPurchase = DateTime.parse(lastPurchaseDate);
    final todayDate = DateTime.parse(today);
    final daysDifference = todayDate.difference(lastPurchase).inDays;
    
    if (daysDifference == 1) {
      // Consecutive day purchase - increment streak
      final newStreak = currentStreak + 1;
      await setCurrentStreak(newStreak);
      await setLastPurchaseDate(today);
      return newStreak;
    } else if (daysDifference > 1) {
      // Missed days - reset streak to 1
      await setCurrentStreak(1);
      await setLastPurchaseDate(today);
      return 1;
    } else {
      // Same day purchase (shouldn't happen due to check above)
      return currentStreak;
    }
  }
  
  Future<bool> shouldShowSplash() async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final lastPurchaseDate = await getLastPurchaseDate();
    final splashShownToday = await wasSplashShownToday();
    
    // Show splash if:
    // 1. Haven't shown splash today AND
    // 2. This is not the same day as last purchase (first purchase of new day)
    return !splashShownToday && lastPurchaseDate != today;
  }
}
