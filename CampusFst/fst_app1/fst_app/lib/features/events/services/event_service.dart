import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';
import '../../../core/services/api_client.dart';
import '../models/event_model.dart';

class EventService {
  EventService._();
  static final EventService instance = EventService._();

  final ValueNotifier<List<EventModel>> events =
      ValueNotifier<List<EventModel>>([]);
  final ValueNotifier<bool> loading = ValueNotifier(false);
  final ValueNotifier<String?> error = ValueNotifier(null);

  List<EventModel> get current => events.value;

  // GET ALL
  Future<void> init() async {
    loading.value = true;
    error.value = null;
    try {
      final response = await ApiClient.instance.dio.get('/events');
      final list = response.data as List;
      events.value = list
          .map((e) => EventModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      error.value = messageFromError(e);
      events.value = [];
    } finally {
      loading.value = false;
    }
  }

  // GET BY ID
  Future<EventModel> getById(String id) async {
    final response = await ApiClient.instance.dio.get('/events/$id');

    return EventModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  // CREATE
  Future<void> create({
    required String title,
    required String description,
    required DateTime date,
    required String location,
    required int maxParticipants,
    Uint8List? imageBytes,
  }) async {
    final formData = FormData();

    formData.fields
      ..add(MapEntry('title', title))
      ..add(MapEntry('description', description))
      ..add(MapEntry('date', date.toIso8601String()))
      ..add(MapEntry('location', location))
      ..add(MapEntry('max_participants', maxParticipants.toString()));

    if (imageBytes != null) {
      formData.files.add(MapEntry(
        'image',
        MultipartFile.fromBytes(
          imageBytes,
          filename: 'event_${DateTime.now().millisecondsSinceEpoch}.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      ));
    }

    final response = await ApiClient.instance.dio.post(
      '/events',
      data: formData,
      options: Options(headers: {'Accept': 'application/json'}),
    );

    final event = _parseEventFromResponse(response.data);

    events.value = [...events.value, event];
  }

  static EventModel _parseEventFromResponse(dynamic data) {
    if (data is! Map) {
      throw Exception('Réponse serveur invalide.');
    }
    final map = Map<String, dynamic>.from(data);
    final eventJson = map['event'];
    if (eventJson is! Map) {
      throw Exception('Événement introuvable dans la réponse.');
    }
    return EventModel.fromJson(Map<String, dynamic>.from(eventJson));
  }

  static String messageFromError(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      if (data is Map && data['errors'] is Map) {
        final errors = data['errors'] as Map;
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          return first.first.toString();
        }
      }
    }
    return e.toString().replaceFirst('Exception: ', '');
  }

  // UPDATE (Laravel: POST + _method=PUT)
  Future<void> update({
    required String id,
    required String title,
    required String description,
    required DateTime date,
    required String location,
    required int maxParticipants,
    Uint8List? imageBytes,
  }) async {
    final formData = FormData();

    formData.fields
      ..add(MapEntry('_method', 'PUT'))
      ..add(MapEntry('title', title))
      ..add(MapEntry('description', description))
      ..add(MapEntry('date', date.toIso8601String()))
      ..add(MapEntry('location', location))
      ..add(MapEntry('max_participants', maxParticipants.toString()));

    if (imageBytes != null) {
      formData.files.add(MapEntry(
        'image',
        MultipartFile.fromBytes(
          imageBytes,
          filename: 'event_${DateTime.now().millisecondsSinceEpoch}.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      ));
    }

    final response = await ApiClient.instance.dio.post(
      '/events/$id',
      data: formData,
      options: Options(headers: {'Accept': 'application/json'}),
    );

    final updated = _parseEventFromResponse(response.data);

    events.value =
        events.value.map((e) => e.id == updated.id ? updated : e).toList();
  }

  // DELETE
  Future<void> delete(String id) async {
    await ApiClient.instance.dio.delete('/events/$id');

    events.value = events.value.where((e) => e.id != id).toList();
  }

  // REGISTER
  Future<void> register(String id) async {
    final response = await ApiClient.instance.dio.post('/events/$id/register');

    final updated = _parseEventFromResponse(response.data);

    events.value =
        events.value.map((e) => e.id == updated.id ? updated : e).toList();
        await init(); // 🔥 recharge tout pour sync UI
  }

  // UNREGISTER
  Future<void> unregister(String id) async {
    final response =
        await ApiClient.instance.dio.delete('/events/$id/register');

    final updated = _parseEventFromResponse(response.data);

    events.value =
        events.value.map((e) => e.id == updated.id ? updated : e).toList();
         await init(); // 🔥 recharge tout
  }

  // FIND
  EventModel? findById(String id) {
    for (final e in events.value) {
      if (e.id == id) return e;
    }
    return null;
  }
}
