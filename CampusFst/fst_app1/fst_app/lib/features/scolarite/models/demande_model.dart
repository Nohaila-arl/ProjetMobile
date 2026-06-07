class DemandeModel {
  final String id;
  final String type; // 'attestation', 'releve', 'autre'
  final String description;
  final String status; // 'en_attente', 'en_cours', 'termine'
  final DateTime createdAt;
  final DateTime? rdvDate;
  final String? reponse;

  const DemandeModel({
    required this.id,
    required this.type,
    required this.description,
    required this.status,
    required this.createdAt,
    this.rdvDate,
    this.reponse,
  });

  String get statusLabel {
    switch (status) {
      case 'en_attente': return 'En attente';
      case 'en_cours': return 'En cours';
      case 'termine': return 'Terminé';
      default: return status;
    }
  }
}