import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorPatientModel {
  final String id;
  final String babyId;
  final String babyName;
  final int babyAgeInMonths;
  final double babyWeight;
  final String parentId;
  final String parentName;
  final String parentEmail;
  final String parentPhone;
  final DateTime lastAppointment;
  final DateTime? nextAppointment;
  final bool hasUnreadMessages;
  final int unreadMessagesCount;
  final String status; // 'accepted', 'pending', 'rejected'
  final DateTime acceptedAt;
  final String? notes;
  final List<String> allergies;
  final List<String> medicalHistory;

  const DoctorPatientModel({
    required this.id,
    required this.babyId,
    required this.babyName,
    required this.babyAgeInMonths,
    required this.babyWeight,
    required this.parentId,
    required this.parentName,
    required this.parentEmail,
    required this.parentPhone,
    required this.lastAppointment,
    this.nextAppointment,
    required this.hasUnreadMessages,
    required this.unreadMessagesCount,
    required this.status,
    required this.acceptedAt,
    this.notes,
    required this.allergies,
    required this.medicalHistory,
  });

  factory DoctorPatientModel.fromFirestore(Map<String, dynamic> data) {
    return DoctorPatientModel(
      id: data['id'] ?? '',
      babyId: data['babyId'] ?? '',
      babyName: data['babyName'] ?? '',
      babyAgeInMonths: data['babyAgeInMonths'] ?? 0,
      babyWeight: (data['babyWeight'] ?? 0.0).toDouble(),
      parentId: data['parentId'] ?? '',
      parentName: data['parentName'] ?? '',
      parentEmail: data['parentEmail'] ?? '',
      parentPhone: data['parentPhone'] ?? '',
      lastAppointment: (data['lastAppointment'] as Timestamp?)?.toDate() ?? DateTime.now(),
      nextAppointment: (data['nextAppointment'] as Timestamp?)?.toDate(),
      hasUnreadMessages: data['hasUnreadMessages'] ?? false,
      unreadMessagesCount: data['unreadMessagesCount'] ?? 0,
      status: data['status'] ?? 'pending',
      acceptedAt: (data['acceptedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: data['notes'],
      allergies: List<String>.from(data['allergies'] ?? []),
      medicalHistory: List<String>.from(data['medicalHistory'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'babyId': babyId,
      'babyName': babyName,
      'babyAgeInMonths': babyAgeInMonths,
      'babyWeight': babyWeight,
      'parentId': parentId,
      'parentName': parentName,
      'parentEmail': parentEmail,
      'parentPhone': parentPhone,
      'lastAppointment': Timestamp.fromDate(lastAppointment),
      'nextAppointment': nextAppointment != null ? Timestamp.fromDate(nextAppointment!) : null,
      'hasUnreadMessages': hasUnreadMessages,
      'unreadMessagesCount': unreadMessagesCount,
      'status': status,
      'acceptedAt': Timestamp.fromDate(acceptedAt),
      'notes': notes,
      'allergies': allergies,
      'medicalHistory': medicalHistory,
    };
  }

  DoctorPatientModel copyWith({
    String? id,
    String? babyId,
    String? babyName,
    int? babyAgeInMonths,
    double? babyWeight,
    String? parentId,
    String? parentName,
    String? parentEmail,
    String? parentPhone,
    DateTime? lastAppointment,
    DateTime? nextAppointment,
    bool? hasUnreadMessages,
    int? unreadMessagesCount,
    String? status,
    DateTime? acceptedAt,
    String? notes,
    List<String>? allergies,
    List<String>? medicalHistory,
  }) {
    return DoctorPatientModel(
      id: id ?? this.id,
      babyId: babyId ?? this.babyId,
      babyName: babyName ?? this.babyName,
      babyAgeInMonths: babyAgeInMonths ?? this.babyAgeInMonths,
      babyWeight: babyWeight ?? this.babyWeight,
      parentId: parentId ?? this.parentId,
      parentName: parentName ?? this.parentName,
      parentEmail: parentEmail ?? this.parentEmail,
      parentPhone: parentPhone ?? this.parentPhone,
      lastAppointment: lastAppointment ?? this.lastAppointment,
      nextAppointment: nextAppointment ?? this.nextAppointment,
      hasUnreadMessages: hasUnreadMessages ?? this.hasUnreadMessages,
      unreadMessagesCount: unreadMessagesCount ?? this.unreadMessagesCount,
      status: status ?? this.status,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      notes: notes ?? this.notes,
      allergies: allergies ?? this.allergies,
      medicalHistory: medicalHistory ?? this.medicalHistory,
    );
  }

  // Méthode pour calculer l'âge en années
  double get ageInYears => babyAgeInMonths / 12.0;

  // Méthode pour formater l'âge
  String get formattedAge {
    if (babyAgeInMonths < 12) {
      return '$babyAgeInMonths mois';
    } else {
      final years = (babyAgeInMonths / 12).floor();
      final months = babyAgeInMonths % 12;
      if (months == 0) {
        return '$years ans';
      } else {
        return '$years ans $months mois';
      }
    }
  }

  // Méthode pour formater la date
  String formatDate(DateTime date) {
    final months = [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun',
      'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String get formattedLastAppointment => formatDate(lastAppointment);
  String get formattedNextAppointment => nextAppointment != null ? formatDate(nextAppointment!) : 'Non planifié';
}
