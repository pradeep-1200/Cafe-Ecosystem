// lib/screens/dashboard/dashboard_controller.dart

import 'package:flutter/material.dart';

class DashboardController extends ChangeNotifier {
  int _currentIndex = 0;
  final List<int> _navigationHistory = [0]; // Start with home tab
  
  // Getters
  int get currentIndex => _currentIndex;
  List<int> get navigationHistory => List.unmodifiable(_navigationHistory);
  bool get canGoBack => _navigationHistory.length > 1;

  void changeTab(int index) {
    if (_currentIndex != index) {
      // Remove the index if it already exists in history
      _navigationHistory.remove(index);
      // Add the new index to the end of history
      _navigationHistory.add(index);
      
      _currentIndex = index;
      debugPrint('Dashboard tab changed to: $index');
      debugPrint('Navigation history: $_navigationHistory');
      notifyListeners();
    }
  }

  bool goBack() {
    if (canGoBack) {
      // Remove current tab from history
      _navigationHistory.removeLast();
      // Get the previous tab
      _currentIndex = _navigationHistory.last;
      debugPrint('Navigated back to tab: $_currentIndex');
      debugPrint('Navigation history: $_navigationHistory');
      notifyListeners();
      return true;
    }
    return false;
  }

  void clearHistory() {
    _navigationHistory.clear();
    _navigationHistory.add(0); // Reset to home
    _currentIndex = 0;
    debugPrint('Navigation history cleared');
    notifyListeners();
  }

  @override
  void dispose() {
    debugPrint('Disposing Dashboard Controller');
    super.dispose();
  }
}
