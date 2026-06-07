import 'dart:typed_data';

import '../../../core/config/api_config.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String location;
  final String? imageUrl;
  final Uint8List? imageBytes;
  final int maxParticipants;
  final int currentParticipants;
  final bool isRegistered;
  final bool isFull;

  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.location,
    this.imageUrl,
    this.imageBytes,
    required this.maxParticipants,
    required this.currentParticipants,
    this.isRegistered = false,
    this.isFull = false,
  });

  static int _asInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? fallback;
    if (value is bool) return value ? 1 : 0;
    return fallback;
  }

  static bool _asBool(dynamic value, {bool fallback = false}) {
    if (value == null) return fallback;
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) {
      final v = value.trim().toLowerCase();
      if (v == 'true' || v == '1') return true;
      if (v == 'false' || v == '0') return false;
    }
    return fallback;
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.parse(value);
    throw FormatException('Date invalide: $value');
  }

  factory EventModel.fromJson(Map<String, dynamic> json) => EventModel(
        id: json['id'].toString(),
        title: json['title']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        date: _parseDate(json['date']),
        location: json['location']?.toString() ?? '',
        imageUrl: ApiConfig.resolveImageUrl(json['image_url']?.toString()),
        maxParticipants: _asInt(json['max_participants']),
        currentParticipants: _asInt(json['current_participants']),
        isRegistered: _asBool(json['is_registered']),
        isFull: _asBool(json['is_full']),
      );

  EventModel copyWith({
    String? title,
    String? description,
    DateTime? date,
    String? location,
    String? imageUrl,
    Uint8List? imageBytes,
    int? maxParticipants,
    int? currentParticipants,
    bool? isRegistered,
    bool? isFull,
  }) {
    return EventModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      imageBytes: imageBytes ?? this.imageBytes,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      currentParticipants: currentParticipants ?? this.currentParticipants,
      isRegistered: isRegistered ?? this.isRegistered,
      isFull: isFull ?? this.isFull,
    );
  }
}
