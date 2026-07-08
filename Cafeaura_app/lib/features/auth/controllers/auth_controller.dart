import 'package:cafeaura/features/auth/screens/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/utils/secure_logger.dart';

class AuthController extends ChangeNotifier {
  bool _isLoading = true;
  String? _errorMessage;
  bool _isLoggedIn = false;
  String? _userEmail;
  String? _userName;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _isLoggedIn;
  String? get userEmail => _userEmail;
  String? get userName => _userName;

  AuthController() {
    initializeAuth();
  }

  Future<void> initializeAuth() async {
    try {
      // Check if user is currently signed in with Firebase
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _isLoggedIn = true;
        _userEmail = user.email;
        _userName = user.displayName;
        
        // Also store in SharedPreferences for consistency
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userEmail', user.email ?? '');
        await prefs.setString('userName', user.displayName ?? '');
      } else {
        final prefs = await SharedPreferences.getInstance();
        _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
        _userEmail = prefs.getString('userEmail');
        _userName = prefs.getString('userName');
      }
    } catch (e) {
      SecureLogger.error('Error initializing auth state', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  /// Email/password login method
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Input validation
      if (!_isValidEmail(email)) {
        _errorMessage = 'Please enter a valid email address';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (password.length < 8) {
        _errorMessage = 'Password must be at least 8 characters';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Use Firebase Authentication for secure login
      final FirebaseAuth auth = FirebaseAuth.instance;
      final UserCredential userCredential = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        // Store auth state securely
        final prefs = await SharedPreferences.getInstance();
        String userId = await getStoredUserIdByEmail(user.email);
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userEmail', user.email ?? '');
        await prefs.setString('userName', user.displayName ?? user.email?.split('@')[0] ?? 'User');
        await prefs.setString('user_Id', userId);
        print("userId"+userId);
        
        _isLoggedIn = true;
        _userEmail = user.email;
        _userName = user.displayName ?? user.email?.split('@')[0] ?? 'User';
        
        // Log successful authentication event
        SecureLogger.logAuthEvent('Login successful', userId: user.uid, success: true);
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Authentication failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Login failed. Please try again.';
      
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email address.';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password. Please try again.';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled.';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many failed attempts. Please try again later.';
          break;
        case 'invalid-email':
          errorMessage = 'Please enter a valid email address.';
          break;
        case 'network-request-failed':
          errorMessage = 'Network error. Please check your connection.';
          break;
      }
      
      _errorMessage = errorMessage;
      _isLoading = false;
      notifyListeners();
      
      // Log failed authentication event
      SecureLogger.logAuthEvent('Login failed', success: false);
      return false;
    } catch (e) {
      SecureLogger.error('Unexpected error during login', e);
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _isLoading = false;
      notifyListeners();
      
      // Log failed authentication event
      SecureLogger.logAuthEvent('Login failed - unexpected error', success: false);
      return false;
    }
  }

   Future<String> getStoredUserIdByEmail(String? email) async {
    final CollectionReference userCollection = FirebaseFirestore.instance.collection('users');
    try {
      DocumentSnapshot doc = await userCollection.doc(email).get();
      if (!doc.exists) {
        throw Exception('Document does not exist for the given email.');
      }
      return doc['user_id'];
    } catch (e) {
      print(e);
      return '';
    }
  }

  Future<bool> signup(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Input validation
      if (name.trim().length < 2) {
        _errorMessage = 'Name must be at least 2 characters';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (!_isValidEmail(email)) {
        _errorMessage = 'Please enter a valid email address';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (password.length < 8) {
        _errorMessage = 'Password must be at least 8 characters';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (!_isStrongPassword(password)) {
        _errorMessage = 'Password must contain uppercase, lowercase, number and special character';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Use Firebase Authentication for secure signup
      final FirebaseAuth auth = FirebaseAuth.instance;
      final UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        // Update user profile with display name
        await user.updateDisplayName(name.trim());
        
        // Store auth state securely
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userEmail', user.email ?? '');
        await prefs.setString('userName', name.trim());
        await prefs.setString('userId', user.uid);
        
        _isLoggedIn = true;
        _userEmail = user.email;
        _userName = name.trim();
        
        // Log successful authentication event
        SecureLogger.logAuthEvent('Signup successful', userId: user.uid, success: true);
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Signup failed. Please try again.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Signup failed. Please try again.';
      
      switch (e.code) {
        case 'weak-password':
          errorMessage = 'The password provided is too weak.';
          break;
        case 'email-already-in-use':
          errorMessage = 'An account already exists with this email address.';
          break;
        case 'invalid-email':
          errorMessage = 'Please enter a valid email address.';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Email/password accounts are not enabled.';
          break;
        case 'network-request-failed':
          errorMessage = 'Network error. Please check your connection.';
          break;
      }
      
      _errorMessage = errorMessage;
      _isLoading = false;
      notifyListeners();
      
      // Log failed authentication event
      SecureLogger.logAuthEvent('Signup failed', success: false);
      return false;
    } catch (e) {
      SecureLogger.error('Unexpected error during signup', e);
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _isLoading = false;
      notifyListeners();
      
      // Log failed authentication event
      SecureLogger.logAuthEvent('Signup failed - unexpected error', success: false);
      return false;
    }
  }

  Future<void> logout() async {
    try {
      // Sign out from Firebase
      await FirebaseAuth.instance.signOut();
      
      // Clear local storage
      final prefs = await SharedPreferences.getInstance();
      print("user_Id"+prefs.getString('user_Id').toString());
      await prefs.remove('isLoggedIn');
      await prefs.remove('userEmail');
      await prefs.remove('userName');
      await prefs.remove('user_Id');
      
      _isLoggedIn = false;
      _userEmail = null;
      _userName = null;
      
      // Log logout event
      SecureLogger.logAuthEvent('Logout successful', success: true);
      LoginScreen();
      notifyListeners();
    } catch (e) {
      SecureLogger.error('Error during logout', e);
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Email validation method
  bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email);
  }

  // Password strength validation
  bool _isStrongPassword(String password) {
    // At least 8 characters, 1 uppercase, 1 lowercase, 1 number, 1 special character
    return RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]').hasMatch(password);
  }
}
