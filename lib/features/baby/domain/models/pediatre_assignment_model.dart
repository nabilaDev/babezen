class PediatreAssignmentModel {
  final String id;
  final String babyId;
  final String parentId;
  final String pediatreId;
  final String status; // 'pending', 'accepted', 'rejected'
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? message; // Message du parent lors de la demande
  final String? pediatreResponse; // Réponse du pédiatre

  const PediatreAssignmentModel({
    required this.id,
    required this.babyId,
    required this.parentId,
    required this.pediatreId,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.message,
    this.pediatreResponse,
  });

  factory PediatreAssignmentModel.fromFirestore(Map<String, dynamic> data) {
    return PediatreAssignmentModel(
      id: data['id'] ?? '',
      babyId: data['babyId'] ?? '',
      parentId: data['parentId'] ?? '',
      pediatreId: data['pediatreId'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: DateTime.parse(data['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: data['updatedAt'] != null 
        ? DateTime.parse(data['updatedAt']) 
        : null,
      message: data['message'],
      pediatreResponse: data['pediatreResponse'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'babyId': babyId,
      'parentId': parentId,
      'pediatreId': pediatreId,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'message': message,
      'pediatreResponse': pediatreResponse,
    };
  }

  PediatreAssignmentModel copyWith({
    String? id,
    String? babyId,
    String? parentId,
    String? pediatreId,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? message,
    String? pediatreResponse,
  }) {
    return PediatreAssignmentModel(
      id: id ?? this.id,
      babyId: babyId ?? this.babyId,
      parentId: parentId ?? this.parentId,
      pediatreId: pediatreId ?? this.pediatreId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      message: message ?? this.message,
      pediatreResponse: pediatreResponse ?? this.pediatreResponse,
    );
  }

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';
}
