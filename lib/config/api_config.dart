import 'package:flutter/foundation.dart';

class ApiConfig {
  // ── Environment Handling ──────────────────────────────────────────────────
  // Dev environment → localhost
  // Prod environment → deployed URL
  
  static const String _devBaseUrl = 'http://10.0.2.2:8000'; // 10.0.2.2 for Android Emulator, localhost for iOS/Web
  static const String _prodBaseUrl = 'https://bitex99-api.onrender.com'; // Replace with your Render deployed URL

  static String get baseUrl {
    if (kReleaseMode) {
      return _prodBaseUrl;
    } else {
      return _devBaseUrl;
    }
  }

  // Example Endpoints
  static String get loginUrl => '$baseUrl/api/v1/auth/verify-otp';
  static String get kycUploadUrl => '$baseUrl/api/v1/delivery/kyc';
  static String get ordersUrl => '$baseUrl/api/v1/orders';
}
