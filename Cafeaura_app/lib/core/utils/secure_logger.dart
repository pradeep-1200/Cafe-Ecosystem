/// Secure logging utility that prevents sensitive data leakage in production
/// and provides structured logging for development and debugging

import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error, critical }

class SecureLogger {
  // SECURITY: Disable all logging in production builds
  static const bool _loggingEnabled = kDebugMode;
  
  // List of patterns that should never be logged (case-insensitive)
  static final List<RegExp> _sensitivePatterns = [
    RegExp(r'password', caseSensitive: false),
    RegExp(r'token', caseSensitive: false),
    RegExp(r'key', caseSensitive: false),
    RegExp(r'secret', caseSensitive: false),
    RegExp(r'auth', caseSensitive: false),
    RegExp(r'bearer', caseSensitive: false),
    RegExp(r'api[_-]?key', caseSensitive: false),
    RegExp(r'credit[_-]?card', caseSensitive: false),
    RegExp(r'\d{4}[_\s-]*\d{4}[_\s-]*\d{4}[_\s-]*\d{4}'), // Card numbers
    RegExp(r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}'), // Email addresses
    RegExp(r'\+?1?[-.\s]?\(?\d{3}\)?[-.\s]?\d{3}[-.\s]?\d{4}'), // Phone numbers
  ];

  /// Log debug information (development only)
  static void debug(String message, [Object? error, StackTrace? stackTrace]) {
    if (_loggingEnabled) {
      _log(LogLevel.debug, _sanitizeMessage(message), error, stackTrace);
    }
  }

  /// Log informational messages
  static void info(String message, [Object? error, StackTrace? stackTrace]) {
    if (_loggingEnabled) {
      _log(LogLevel.info, _sanitizeMessage(message), error, stackTrace);
    }
  }

  /// Log warning messages
  static void warning(String message, [Object? error, StackTrace? stackTrace]) {
    if (_loggingEnabled) {
      _log(LogLevel.warning, _sanitizeMessage(message), error, stackTrace);
    }
  }

  /// Log error messages (always logged, even in production for crash reports)
  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    _log(LogLevel.error, _sanitizeMessage(message), error, stackTrace);
  }

  /// Log critical security or system errors (always logged)
  static void critical(String message, [Object? error, StackTrace? stackTrace]) {
    _log(LogLevel.critical, _sanitizeMessage(message), error, stackTrace);
  }

  /// Sanitize message to remove sensitive information
  static String _sanitizeMessage(String message) {
    String sanitized = message;
    
    for (final pattern in _sensitivePatterns) {
      sanitized = sanitized.replaceAll(pattern, '[REDACTED]');
    }
    
    return sanitized;
  }

  /// Internal logging method
  static void _log(LogLevel level, String message, [Object? error, StackTrace? stackTrace]) {
    final timestamp = DateTime.now().toIso8601String();
    final levelStr = level.toString().split('.').last.toUpperCase();
    
    String logMessage = '[$timestamp] [$levelStr] $message';
    
    if (error != null) {
      logMessage += '\nError: ${_sanitizeMessage(error.toString())}';
    }
    
    if (stackTrace != null && (level == LogLevel.error || level == LogLevel.critical)) {
      logMessage += '\nStackTrace: ${_sanitizeStackTrace(stackTrace)}';
    }
    
    // In production, only log errors and critical messages
    if (!kDebugMode && (level == LogLevel.debug || level == LogLevel.info)) {
      return;
    }
    
    // Use debugPrint for development, but in production, you might want to
    // send critical logs to a crash reporting service like Firebase Crashlytics
    if (kDebugMode) {
      debugPrint(logMessage);
    } else if (level == LogLevel.critical || level == LogLevel.error) {
      // TODO: In production, send to crash reporting service
      // FirebaseCrashlytics.instance.recordError(message, error, stackTrace);
      debugPrint('PRODUCTION ERROR: $message');
    }
  }

  /// Sanitize stack traces to remove file paths that might contain sensitive info
  static String _sanitizeStackTrace(StackTrace stackTrace) {
    String trace = stackTrace.toString();
    
    // Remove file system paths
    trace = trace.replaceAll(RegExp(r'file:///[^)]+'), 'file://[REDACTED]');
    trace = trace.replaceAll(RegExp(r'/[^/\s]+/[^/\s]+/[^/\s]+/'), '/[REDACTED]/');
    
    return trace;
  }

  /// Log authentication events (with extra security)
  static void logAuthEvent(String event, {String? userId, bool success = true}) {
    if (!kDebugMode) return; // Never log auth events in production
    
    final sanitizedUserId = userId?.replaceAll(RegExp(r'.{4}$'), '****');
    final status = success ? 'SUCCESS' : 'FAILURE';
    info('AUTH_EVENT: $event - User: ${sanitizedUserId ?? 'anonymous'} - Status: $status');
  }

  /// Log payment events (with extra security)
  static void logPaymentEvent(String event, {String? orderId, double? amount}) {
    if (!kDebugMode) return; // Never log payment events in production
    
    final sanitizedOrderId = orderId?.replaceAll(RegExp(r'.{4}$'), '****');
    final sanitizedAmount = amount != null ? 'Rs.${amount.toStringAsFixed(2)}' : 'N/A';
    info('PAYMENT_EVENT: $event - Order: ${sanitizedOrderId ?? 'N/A'} - Amount: $sanitizedAmount');
  }

  /// Log network requests (development only, with sanitization)
  static void logNetworkRequest(String method, String url, {int? statusCode, Object? error}) {
    if (!kDebugMode) return;
    
    final sanitizedUrl = url.replaceAll(RegExp(r'([?&])(key|token|auth)=[^&]*'), r'$1$2=[REDACTED]');
    String message = 'NETWORK: $method $sanitizedUrl';
    
    if (statusCode != null) {
      message += ' - Status: $statusCode';
    }
    
    if (error != null) {
      message += ' - Error: ${_sanitizeMessage(error.toString())}';
    }
    
    debug(message);
  }
}
