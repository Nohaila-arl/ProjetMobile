import 'package:dio/dio.dart';
import '../../../core/services/api_client.dart';

class RegistrationService {
  RegistrationService._();

  static final RegistrationService instance = RegistrationService._();

  Dio get _dio => ApiClient.instance.dio;

  /// MES INSCRIPTIONS (USER)
  Future<List<dynamic>> myRegistrations() async {
    final res = await _dio.get('/events/my-registrations');
    return List<dynamic>.from(res.data);
  }

  /// INSCRIPTIONS D'UN EVENT (ADMIN)
  Future<List<dynamic>> eventRegistrations(String eventId) async {
    final res = await _dio.get('/events/$eventId/registrations');
    return List<dynamic>.from(res.data);
  }

  /// APPROUVER
  Future<void> approve(String registrationId) async {
    await _dio.put('/registrations/$registrationId/approve');
  }

  /// REJETER
  Future<void> reject(String registrationId) async {
    await _dio.put('/registrations/$registrationId/reject');
  }
}