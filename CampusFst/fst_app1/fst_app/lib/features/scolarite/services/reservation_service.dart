import 'package:dio/dio.dart';
import '../../../core/services/api_client.dart';
import '../models/reservation_model.dart';

class ReservationService {
  ReservationService._();
  static final ReservationService instance = ReservationService._();

  final _dio = ApiClient.instance.dio;

  Future<ReservationModel> create({
    required String typeDocument,
    String? filiere,
    String? annee,
    String? typeStage,
    String? semestre,
    String? commentaire,
  }) async {
    try {
      final response = await _dio.post('/reservations', data: {
        'type_document': typeDocument,
        if (filiere != null && filiere.isNotEmpty) 'filiere': filiere,
        if (annee != null && annee.isNotEmpty) 'annee': annee,
        if (typeStage != null && typeStage.isNotEmpty) 'type_stage': typeStage,
        if (semestre != null && semestre.isNotEmpty) 'semestre': semestre,
        if (commentaire != null && commentaire.isNotEmpty)
          'commentaire': commentaire,
      });
      final data = response.data as Map<String, dynamic>;
      return ReservationModel.fromJson(
          data['reservation'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _extractError(e, 'Impossible d\'envoyer la demande');
    }
  }

  Future<List<ReservationModel>> mesReservations() async {
    try {
      final response = await _dio.get('/reservations/mes');
      final list = response.data as List;
      return list
          .map((e) => ReservationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _extractError(e, 'Impossible de charger vos demandes');
    }
  }

  Future<List<ReservationModel>> allReservations() async {
    try {
      final response = await _dio.get('/reservations');
      final list = response.data as List;
      return list
          .map((e) => ReservationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _extractError(e, 'Impossible de charger les demandes');
    }
  }

  Future<ReservationModel> getById(int id) async {
    try {
      final response = await _dio.get('/reservations/$id');
      return ReservationModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _extractError(e, 'Demande introuvable');
    }
  }

  Future<ReservationModel> updateStatut({
    required int id,
    required String statut,
    String? dateRetrait,
    String? messageAdmin,
  }) async {
    try {
      final response = await _dio.put('/reservations/$id/statut', data: {
        'statut': statut,
        if (dateRetrait != null) 'date_retrait': dateRetrait,
        if (messageAdmin != null && messageAdmin.isNotEmpty)
          'message_admin': messageAdmin,
      });
      final data = response.data as Map<String, dynamic>;
      return ReservationModel.fromJson(
          data['reservation'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _extractError(e, 'Impossible de mettre à jour');
    }
  }

  Exception _extractError(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return Exception(data['message'] as String);
    }
    if (data is Map && data['errors'] is Map) {
      final errors = data['errors'] as Map;
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) {
        return Exception(first.first.toString());
      }
    }
    return Exception(fallback);
  }
}
