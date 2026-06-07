class ReservationModel {
  final int id;
  final int? userId;
  final String typeDocument;
  final String? filiere;
  final String? annee;
  final String? typeStage;
  final String? semestre;
  final String? commentaire;
  final String statut;
  final String? dateRetrait;
  final String? messageAdmin;
  final DateTime createdAt;
  final String? userName;

  const ReservationModel({
    required this.id,
    this.userId,
    required this.typeDocument,
    this.filiere,
    this.annee,
    this.typeStage,
    this.semestre,
    this.commentaire,
    required this.statut,
    this.dateRetrait,
    this.messageAdmin,
    required this.createdAt,
    this.userName,
  });

  static const documentLabels = {
    'attestation_scolarite': 'Attestation de scolarité',
    'carte_etudiant': 'Carte étudiant',
    'convention_stage': 'Convention de stage',
    'demande_stage': 'Demande de stage',
    'attestation_reussite': 'Attestation de réussite',
    'releve_notes': 'Relevé de notes',
    'diplome': 'Diplôme',
  };

  String get typeLabel =>
      documentLabels[typeDocument] ?? typeDocument;

  String get statusLabel {
    switch (statut) {
      case 'en_attente':
        return 'En attente';
      case 'en_cours':
        return 'En cours';
      case 'termine':
        return 'Terminé';
      default:
        return statut;
    }
  }

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    return ReservationModel(
      id: _asInt(json['id']),
      userId: _asNullableInt(json['user_id']),
      typeDocument: json['type_document'] as String,
      filiere: json['filiere'] as String?,
      annee: json['annee'] as String?,
      typeStage: json['type_stage'] as String?,
      semestre: json['semestre'] as String?,
      commentaire: json['commentaire'] as String?,
      statut: json['statut'] as String,
      dateRetrait: json['date_retrait'] as String?,
      messageAdmin: json['message_admin'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      userName: user is Map ? user['name'] as String? : null,
    );
  }

  static int _asInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? fallback;
    return fallback;
  }

  static int? _asNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  Map<String, dynamic> toCreateJson() => {
        'type_document': typeDocument,
        if (filiere != null && filiere!.isNotEmpty) 'filiere': filiere,
        if (annee != null && annee!.isNotEmpty) 'annee': annee,
        if (typeStage != null && typeStage!.isNotEmpty) 'type_stage': typeStage,
        if (semestre != null && semestre!.isNotEmpty) 'semestre': semestre,
        if (commentaire != null && commentaire!.isNotEmpty)
          'commentaire': commentaire,
      };
}
