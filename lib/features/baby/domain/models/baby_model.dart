// import 'package:cloud_firestore/cloud_firestore.dart';

class BabyModel {
  final String id;
  final String parentId;
  final String name;
  final DateTime birthDate;
  final double weight;
  final List<String> allergies;
  final List<String> restrictions;
  final DateTime createdAt;
  
  const BabyModel({
    required this.id,
    required this.parentId,
    required this.name,
    required this.birthDate,
    required this.weight,
    required this.allergies,
    required this.restrictions,
    required this.createdAt,
  });
  
  factory BabyModel.fromFirestore(Map<String, dynamic> data) {
    return BabyModel(
      id: data['id'] ?? '',
      parentId: data['parentId'] ?? '',
      name: data['name'] ?? '',
      birthDate: DateTime.parse(data['birthDate'] ?? DateTime.now().toIso8601String()),
      weight: (data['weight'] ?? 0.0).toDouble(),
      allergies: List<String>.from(data['allergies'] ?? []),
      restrictions: List<String>.from(data['restrictions'] ?? []),
      createdAt: DateTime.parse(data['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
  
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'parentId': parentId,
      'name': name,
      'birthDate': birthDate.toIso8601String(),
      'weight': weight,
      'allergies': allergies,
      'restrictions': restrictions,
      'createdAt': createdAt.toIso8601String(),
    };
  }
  
  BabyModel copyWith({
    String? id,
    String? parentId,
    String? name,
    DateTime? birthDate,
    double? weight,
    List<String>? allergies,
    List<String>? restrictions,
    DateTime? createdAt,
  }) {
    return BabyModel(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      weight: weight ?? this.weight,
      allergies: allergies ?? this.allergies,
      restrictions: restrictions ?? this.restrictions,
      createdAt: createdAt ?? this.createdAt,
    );
  }
  
  // Calculer l'âge en mois
  int get ageInMonths {
    final now = DateTime.now();
    final age = now.difference(birthDate);
    return (age.inDays / 30.44).floor().toInt();
  }
  
  // Vérifier si le bébé est dans la tranche d'âge valide (6-36 mois)
  bool get isValidAge {
    final age = ageInMonths;
    return age >= 6 && age <= 36;
  }
}