import 'package:dio/dio.dart';
import '../../features/auth/models/user_model.dart';
import '../../features/events/services/event_service.dart';
import 'api_client.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _client = ApiClient.instance;
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  bool get isAdmin => _currentUser?.role == 'admin';

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.dio.post('/login', data: {
        'email': email,
        'password': password,
      });
      final data = response.data as Map<String, dynamic>;
      await _client.saveToken(data['access_token'] as String);
      _currentUser = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      await EventService.instance.init();
      return _currentUser!;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        throw Exception(
          'Serveur inaccessible. Lancez « php artisan serve » sur le backend '
          'et vérifiez l\'URL (${e.requestOptions.baseUrl}).',
        );
      }
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        throw Exception(data['message'] as String);
      }
      if (data is Map && data['errors'] is Map) {
        final errors = data['errors'] as Map;
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          throw Exception(first.first.toString());
        }
      }
      throw Exception(
        e.response?.statusCode == 401
            ? 'Email ou mot de passe incorrect'
            : 'Erreur de connexion (${e.response?.statusCode ?? e.type.name})',
      );
    }
  }

  Future<void> loadSession() async {
    if (!await _client.hasToken()) return;
    try {
      final response = await _client.dio.get('/me');
      _currentUser = UserModel.fromJson(response.data as Map<String, dynamic>);
    } catch (_) {
      await logout();
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post('/logout');
    } catch (_) {}
    await _client.clearToken();
    _currentUser = null;
  }
}
