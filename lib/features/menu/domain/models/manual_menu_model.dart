import 'package:cloud_firestore/cloud_firestore.dart';

class ManualMenuModel {
  final String id;
  final String title;
  final String description;
  final int minAgeMonths;
  final int maxAgeMonths;
  final double minWeight;
  final double maxWeight;
  final List<String> allergies;
  final List<String> restrictions;
  final List<String> mealTypes;
  final List<DayMenu> days;
  final String nutritionistId;
  final String nutritionistName;
  final String nutritionistSpecialty;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isApproved;
  final String approvalNotes;
  final double rating;
  final int usageCount;
  final List<String> tags;
  final String difficulty;
  final int prepTime;
  final String cuisine;
  final List<String> benefits;
  final String imageUrl;

  const ManualMenuModel({
    required this.id,
    required this.title,
    required this.description,
    required this.minAgeMonths,
    required this.maxAgeMonths,
    required this.minWeight,
    required this.maxWeight,
    required this.allergies,
    required this.restrictions,
    required this.mealTypes,
    required this.days,
    required this.nutritionistId,
    required this.nutritionistName,
    required this.nutritionistSpecialty,
    required this.createdAt,
    required this.updatedAt,
    required this.isApproved,
    required this.approvalNotes,
    required this.rating,
    required this.usageCount,
    required this.tags,
    required this.difficulty,
    required this.prepTime,
    required this.cuisine,
    required this.benefits,
    required this.imageUrl,
  });

  factory ManualMenuModel.fromFirestore(Map<String, dynamic> data) {
    return ManualMenuModel(
      id: data['id'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      minAgeMonths: data['minAgeMonths'] ?? 0,
      maxAgeMonths: data['maxAgeMonths'] ?? 12,
      minWeight: (data['minWeight'] ?? 0.0).toDouble(),
      maxWeight: (data['maxWeight'] ?? 20.0).toDouble(),
      allergies: List<String>.from(data['allergies'] ?? []),
      restrictions: List<String>.from(data['restrictions'] ?? []),
      mealTypes: List<String>.from(data['mealTypes'] ?? []),
      days: (data['days'] as List<dynamic>?)
          ?.map((day) => DayMenu.fromFirestore(day as Map<String, dynamic>))
          .toList() ?? [],
      nutritionistId: data['nutritionistId'] ?? '',
      nutritionistName: data['nutritionistName'] ?? '',
      nutritionistSpecialty: data['nutritionistSpecialty'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isApproved: data['isApproved'] ?? false,
      approvalNotes: data['approvalNotes'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      usageCount: data['usageCount'] ?? 0,
      tags: List<String>.from(data['tags'] ?? []),
      difficulty: data['difficulty'] ?? 'Facile',
      prepTime: data['prepTime'] ?? 30,
      cuisine: data['cuisine'] ?? 'Internationale',
      benefits: List<String>.from(data['benefits'] ?? []),
      imageUrl: data['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'minAgeMonths': minAgeMonths,
      'maxAgeMonths': maxAgeMonths,
      'minWeight': minWeight,
      'maxWeight': maxWeight,
      'allergies': allergies,
      'restrictions': restrictions,
      'mealTypes': mealTypes,
      'days': days.map((day) => day.toFirestore()).toList(),
      'nutritionistId': nutritionistId,
      'nutritionistName': nutritionistName,
      'nutritionistSpecialty': nutritionistSpecialty,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isApproved': isApproved,
      'approvalNotes': approvalNotes,
      'rating': rating,
      'usageCount': usageCount,
      'tags': tags,
      'difficulty': difficulty,
      'prepTime': prepTime,
      'cuisine': cuisine,
      'benefits': benefits,
      'imageUrl': imageUrl,
    };
  }

  ManualMenuModel copyWith({
    String? id,
    String? title,
    String? description,
    int? minAgeMonths,
    int? maxAgeMonths,
    double? minWeight,
    double? maxWeight,
    List<String>? allergies,
    List<String>? restrictions,
    List<String>? mealTypes,
    List<DayMenu>? days,
    String? nutritionistId,
    String? nutritionistName,
    String? nutritionistSpecialty,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isApproved,
    String? approvalNotes,
    double? rating,
    int? usageCount,
    List<String>? tags,
    String? difficulty,
    int? prepTime,
    String? cuisine,
    List<String>? benefits,
    String? imageUrl,
  }) {
    return ManualMenuModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      minAgeMonths: minAgeMonths ?? this.minAgeMonths,
      maxAgeMonths: maxAgeMonths ?? this.maxAgeMonths,
      minWeight: minWeight ?? this.minWeight,
      maxWeight: maxWeight ?? this.maxWeight,
      allergies: allergies ?? this.allergies,
      restrictions: restrictions ?? this.restrictions,
      mealTypes: mealTypes ?? this.mealTypes,
      days: days ?? this.days,
      nutritionistId: nutritionistId ?? this.nutritionistId,
      nutritionistName: nutritionistName ?? this.nutritionistName,
      nutritionistSpecialty: nutritionistSpecialty ?? this.nutritionistSpecialty,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isApproved: isApproved ?? this.isApproved,
      approvalNotes: approvalNotes ?? this.approvalNotes,
      rating: rating ?? this.rating,
      usageCount: usageCount ?? this.usageCount,
      tags: tags ?? this.tags,
      difficulty: difficulty ?? this.difficulty,
      prepTime: prepTime ?? this.prepTime,
      cuisine: cuisine ?? this.cuisine,
      benefits: benefits ?? this.benefits,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  // Méthode pour vérifier la compatibilité avec un bébé
  bool isCompatibleWithBaby({
    required int ageInMonths,
    required double weight,
    required List<String> babyAllergies,
    required List<String> babyRestrictions,
  }) {
    // Vérifier l'âge
    if (ageInMonths < minAgeMonths || ageInMonths > maxAgeMonths) {
      return false;
    }

    // Vérifier le poids
    if (weight < minWeight || weight > maxWeight) {
      return false;
    }

    // Vérifier les allergies
    for (String allergy in babyAllergies) {
      if (allergies.contains(allergy)) {
        return false;
      }
    }

    // Vérifier les restrictions
    for (String restriction in babyRestrictions) {
      if (restrictions.contains(restriction)) {
        return false;
      }
    }

    return true;
  }

  // Méthode pour obtenir le niveau de compatibilité (0-100)
  int getCompatibilityScore({
    required int ageInMonths,
    required double weight,
    required List<String> babyAllergies,
    required List<String> babyRestrictions,
  }) {
    int score = 100;

    // Pénalité pour l'âge (si proche des limites)
    if (ageInMonths < minAgeMonths + 2 || ageInMonths > maxAgeMonths - 2) {
      score -= 20;
    }

    // Pénalité pour le poids (si proche des limites)
    if (weight < minWeight + 0.5 || weight > maxWeight - 0.5) {
      score -= 15;
    }

    // Pénalité pour les allergies partielles
    for (String allergy in babyAllergies) {
      if (allergies.contains(allergy)) {
        score -= 50; // Incompatible
      }
    }

    // Pénalité pour les restrictions partielles
    for (String restriction in babyRestrictions) {
      if (restrictions.contains(restriction)) {
        score -= 30; // Incompatible
      }
    }

    return score.clamp(0, 100);
  }
}

class DayMenu {
  final DateTime date;
  final List<Meal> meals;
  final String notes;

  const DayMenu({
    required this.date,
    required this.meals,
    required this.notes,
  });

  factory DayMenu.fromFirestore(Map<String, dynamic> data) {
    return DayMenu(
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      meals: (data['meals'] as List<dynamic>?)
          ?.map((meal) => Meal.fromFirestore(meal as Map<String, dynamic>))
          .toList() ?? [],
      notes: data['notes'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'meals': meals.map((meal) => meal.toFirestore()).toList(),
      'notes': notes,
    };
  }
}

class Meal {
  final String id;
  final String type;
  final String name;
  final String description;
  final String imageUrl;
  final int calories;
  final int prepTime;
  final double rating;
  final List<String> ingredients;
  final List<String> instructions;
  final NutritionInfo nutritionInfo;
  final List<String> benefits;
  final String tips;

  const Meal({
    required this.id,
    required this.type,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.calories,
    required this.prepTime,
    required this.rating,
    required this.ingredients,
    required this.instructions,
    required this.nutritionInfo,
    required this.benefits,
    required this.tips,
  });

  factory Meal.fromFirestore(Map<String, dynamic> data) {
    return Meal(
      id: data['id'] ?? '',
      type: data['type'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      calories: data['calories'] ?? 0,
      prepTime: data['prepTime'] ?? 0,
      rating: (data['rating'] ?? 0.0).toDouble(),
      ingredients: List<String>.from(data['ingredients'] ?? []),
      instructions: List<String>.from(data['instructions'] ?? []),
      nutritionInfo: NutritionInfo.fromFirestore(data['nutritionInfo'] as Map<String, dynamic>? ?? {}),
      benefits: List<String>.from(data['benefits'] ?? []),
      tips: data['tips'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'type': type,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'calories': calories,
      'prepTime': prepTime,
      'rating': rating,
      'ingredients': ingredients,
      'instructions': instructions,
      'nutritionInfo': nutritionInfo.toFirestore(),
      'benefits': benefits,
      'tips': tips,
    };
  }
}

class NutritionInfo {
  final double proteins;
  final double carbohydrates;
  final double fats;
  final double fiber;
  final double sugar;
  final double sodium;
  final List<String> vitamins;
  final List<String> minerals;

  const NutritionInfo({
    required this.proteins,
    required this.carbohydrates,
    required this.fats,
    required this.fiber,
    required this.sugar,
    required this.sodium,
    required this.vitamins,
    required this.minerals,
  });

  factory NutritionInfo.fromFirestore(Map<String, dynamic> data) {
    return NutritionInfo(
      proteins: (data['proteins'] ?? 0.0).toDouble(),
      carbohydrates: (data['carbohydrates'] ?? 0.0).toDouble(),
      fats: (data['fats'] ?? 0.0).toDouble(),
      fiber: (data['fiber'] ?? 0.0).toDouble(),
      sugar: (data['sugar'] ?? 0.0).toDouble(),
      sodium: (data['sodium'] ?? 0.0).toDouble(),
      vitamins: List<String>.from(data['vitamins'] ?? []),
      minerals: List<String>.from(data['minerals'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'proteins': proteins,
      'carbohydrates': carbohydrates,
      'fats': fats,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
      'vitamins': vitamins,
      'minerals': minerals,
    };
  }
}
