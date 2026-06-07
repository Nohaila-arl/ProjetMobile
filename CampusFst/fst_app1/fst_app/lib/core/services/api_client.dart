import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  static const _tokenKey = 'access_token';
  final _storage = const FlutterSecureStorage();

  late final Dio dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    responseType: ResponseType.plain,
  ))..interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: _tokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          if (options.data is FormData) {
            options.headers.remove('Content-Type');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          final raw = response.data;
          if (raw is String) {
            final trimmed = raw.trim();
            if (trimmed.isEmpty) {
              response.data = null;
            } else {
              try {
                response.data = jsonDecode(_sanitizeJsonBody(trimmed));
              } catch (e) {
                handler.reject(
                  DioException(
                    requestOptions: response.requestOptions,
                    response: response,
                    error: e,
                    message: 'Réponse serveur invalide (JSON).',
                    type: DioExceptionType.badResponse,
                  ),
                );
                return;
              }
            }
          }
          handler.next(response);
        },
        onError: (error, handler) {
          final raw = error.response?.data;
          if (raw is String) {
            final trimmed = raw.trim();
            if (trimmed.isNotEmpty) {
              try {
                error.response?.data = jsonDecode(_sanitizeJsonBody(trimmed));
              } catch (_) {}
            }
          }
          handler.next(error);
        },
      ));

  /// Garde le premier objet JSON si Laravel renvoie deux réponses collées.
  static String _sanitizeJsonBody(String raw) {
    final idx = raw.indexOf('}{');
    if (idx >= 0) {
      return raw.substring(0, idx + 1);
    }
    return raw;
  }

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<void> clearToken() => _storage.delete(key: _tokenKey);

  Future<bool> hasToken() async {
    final t = await getToken();
    return t != null && t.isNotEmpty;
  }
}
