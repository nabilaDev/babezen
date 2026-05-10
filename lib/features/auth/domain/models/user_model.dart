// import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { maman, pediatre, admin }

class UserModel {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final DateTime createdAt;
  final String? subscription; // 'free' ou 'premium'
  final String? selectedPediatre; // Référence vers le pédiatre sélectionné
  final String? phone; // Téléphone
  final String? address; // Adresse
  final String? speciality; // Spécialité (pour pédiatres)
  final String? experience; // Années d'expérience (pour pédiatres)
  
  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.createdAt,
    this.subscription,
    this.selectedPediatre,
    this.phone,
    this.address,
    this.speciality,
    this.experience,
  });
  
  factory UserModel.fromFirestore(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'] ?? '',
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.toString().split('.').last == data['role'],
        orElse: () => UserRole.maman,
      ),
      createdAt: DateTime.parse(data['createdAt'] ?? DateTime.now().toIso8601String()),
      subscription: data['subscription'],
      selectedPediatre: data['selectedPediatre'],
      phone: data['phone'],
      address: data['address'],
      speciality: data['speciality'],
      experience: data['experience'],
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'] ?? '',
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.toString().split('.').last == data['role'],
        orElse: () => UserRole.maman,
      ),
      createdAt: DateTime.parse(data['createdAt'] ?? DateTime.now().toIso8601String()),
      subscription: data['subscription'],
      selectedPediatre: data['selectedPediatre'],
      phone: data['phone'],
      address: data['address'],
      speciality: data['speciality'],
      experience: data['experience'],
    );
  }
  
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'subscription': subscription,
      'selectedPediatre': selectedPediatre,
      'phone': phone,
      'address': address,
      'speciality': speciality,
      'experience': experience,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'subscription': subscription,
      'selectedPediatre': selectedPediatre,
      'phone': phone,
      'address': address,
      'speciality': speciality,
      'experience': experience,
    };
  }
  
  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    UserRole? role,
    DateTime? createdAt,
    String? subscription,
    String? selectedPediatre,
    String? phone,
    String? address,
    String? speciality,
    String? experience,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      subscription: subscription ?? this.subscription,
      selectedPediatre: selectedPediatre ?? this.selectedPediatre,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      speciality: speciality ?? this.speciality,
      experience: experience ?? this.experience,
    );
  }
}