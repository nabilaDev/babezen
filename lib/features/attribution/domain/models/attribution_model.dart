import 'package:cloud_firestore/cloud_firestore.dart';

enum AttributionStatus {
  pending,
  accepted,
  rejected,
}

class AttributionModel {
  final String id;
  final String mamanId;
  final String mamanName;
  final String mamanEmail;
  final String babyId; // ID de l'enfant concerné
  final String babyName; // Nom de l'enfant
  final String pediatreId;
  final String pediatreName;
  final String pediatreEmail;
  final AttributionStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? acceptedAt; // Date d'acceptation
  final String? message; // Message optionnel de la maman
  final String? rejectionReason; // Raison du refus si applicable

  AttributionModel({
    required this.id,
    required this.mamanId,
    required this.mamanName,
    required this.mamanEmail,
    required this.babyId,
    required this.babyName,
    required this.pediatreId,
    required this.pediatreName,
    required this.pediatreEmail,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.acceptedAt,
    this.message,
    this.rejectionReason,
  });

  factory AttributionModel.fromFirestore(Map<String, dynamic> data, String id) {
    return AttributionModel(
      id: id,
      mamanId: data['mamanId'] as String,
      mamanName: data['mamanName'] as String,
      mamanEmail: data['mamanEmail'] as String,
      babyId: data['babyId'] as String? ?? '', // Compatibilité avec anciennes données
      babyName: data['babyName'] as String? ?? '', // Compatibilité avec anciennes données
      pediatreId: data['pediatreId'] as String,
      pediatreName: data['pediatreName'] as String,
      pediatreEmail: data['pediatreEmail'] as String,
      status: AttributionStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => AttributionStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null 
          ? (data['updatedAt'] as Timestamp).toDate() 
          : null,
      acceptedAt: data['acceptedAt'] != null 
          ? (data['acceptedAt'] as Timestamp).toDate() 
          : null,
      message: data['message'] as String?,
      rejectionReason: data['rejectionReason'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'mamanId': mamanId,
      'mamanName': mamanName,
      'mamanEmail': mamanEmail,
      'babyId': babyId,
      'babyName': babyName,
      'pediatreId': pediatreId,
      'pediatreName': pediatreName,
      'pediatreEmail': pediatreEmail,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'acceptedAt': acceptedAt != null ? Timestamp.fromDate(acceptedAt!) : null,
      'message': message,
      'rejectionReason': rejectionReason,
    };
  }

  AttributionModel copyWith({
    String? id,
    String? mamanId,
    String? mamanName,
    String? mamanEmail,
    String? babyId,
    String? babyName,
    String? pediatreId,
    String? pediatreName,
    String? pediatreEmail,
    AttributionStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? acceptedAt,
    String? message,
    String? rejectionReason,
  }) {
    return AttributionModel(
      id: id ?? this.id,
      mamanId: mamanId ?? this.mamanId,
      mamanName: mamanName ?? this.mamanName,
      mamanEmail: mamanEmail ?? this.mamanEmail,
      babyId: babyId ?? this.babyId,
      babyName: babyName ?? this.babyName,
      pediatreId: pediatreId ?? this.pediatreId,
      pediatreName: pediatreName ?? this.pediatreName,
      pediatreEmail: pediatreEmail ?? this.pediatreEmail,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      message: message ?? this.message,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  String get statusText {
    switch (status) {
      case AttributionStatus.pending:
        return 'En attente';
      case AttributionStatus.accepted:
        return 'Acceptée';
      case AttributionStatus.rejected:
        return 'Refusée';
    }
  }

  bool get isPending => status == AttributionStatus.pending;
  bool get isAccepted => status == AttributionStatus.accepted;
  bool get isRejected => status == AttributionStatus.rejected;
}
