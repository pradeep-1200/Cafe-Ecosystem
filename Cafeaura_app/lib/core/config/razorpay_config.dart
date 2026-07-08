/// Razorpay Configuration for CafeAura
/// 
/// IMPORTANT: Only store PUBLIC KEY here
/// NEVER store SECRET KEY in client-side code
/// 
/// For production: 
/// - Use environment variables
/// - Store secret key on backend server only
/// - Use backend API for payment verification

class RazorpayConfig {
  // SECURITY: Never hardcode production keys
  // For production, use environment variables or secure key management
  static const String _testKeyId = 'rzp_test_jX6ztIo6CbZbcS';
  static const String _prodKeyId = 'PROD_KEY_FROM_ENVIRONMENT'; // Should be loaded from env
  
  // Get appropriate key based on environment
  static String get keyId {
    // In production, load from secure environment variables
    const isProduction = bool.fromEnvironment('dart.vm.product');
    if (isProduction) {
      // TODO: Load from secure environment variable or secret manager
      throw UnimplementedError(
        'Production Razorpay key must be configured via environment variables'
      );
    }
    return _testKeyId;
  }
  
  // Business details
  static const String businessName = 'CafeAura';
  static const String businessDescription = 'Premium Coffee & Food';
  
  // Theme configuration
  static const Map<String, dynamic> theme = {
    'color': '#6F4E37', // Your app's primary color
  };
  
  // Payment options
  static const Map<String, dynamic> options = {
    'timeout': 300, // 5 minutes
    'currency': 'INR',
  };
  
  // Prefill options
  static Map<String, dynamic> getPrefillData({
    required String name,
    required String email,
    required String contact,
  }) {
    return {
      'name': name,
      'email': email,
      'contact': contact,
    };
  }
}
