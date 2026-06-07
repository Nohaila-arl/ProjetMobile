import 'package:flutter/foundation.dart';

class ApiConfig {
  static const int port = 8000;

  static const String? physicalDeviceHost = '127.0.0.1';

  static String get baseUrl {
    if (physicalDeviceHost != null) {
      return 'http://$physicalDeviceHost:$port/api';
    }
    if (kIsWeb) {
      return 'http://localhost:$port/api';
    }
    return 'http://127.0.0.1:$port/api';
  }

  /// ✅ AJOUT IMPORTANT
  static String? resolveImageUrl(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final v = value.trim();

    if (v.startsWith('http')) return v;

    return '$baseUrl/events/images/${v.split('/').last}';
  }
}