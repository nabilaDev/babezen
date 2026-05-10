class MenuModel {
  final String id;
  final String babyId;
  final String parentId;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final MenuPeriod period;
  final List<MealType> mealTypes;
  final List<String> allergies;
  final List<String> intolerances;
  final List<String> foodsToAvoid;
  final DietType dietType;
  final NutritionGoal nutritionGoal;
  final CookingPreferences? cookingPreferences;
  final List<DayMenu> days;
  final DateTime createdAt;
  final bool isFavorite;
  final String? aiNotes;
  
  // Propriétés de compatibilité pour les widgets existants
  final DateTime? date;
  final int? totalCalories;
  final bool? generatedBy;
  final List<String>? conseilsDuJour;
  final Meal? petitDejeuner;
  final Meal? dejeuner;
  final Meal? gouter;
  final Meal? diner;

  const MenuModel({
    required this.id,
    required this.babyId,
    required this.parentId,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.period,
    required this.mealTypes,
    required this.allergies,
    required this.intolerances,
    required this.foodsToAvoid,
    required this.dietType,
    required this.nutritionGoal,
    this.cookingPreferences,
    required this.days,
    required this.createdAt,
    this.isFavorite = false,
    this.aiNotes,
    this.date,
    this.totalCalories,
    this.generatedBy,
    this.conseilsDuJour,
    this.petitDejeuner,
    this.dejeuner,
    this.gouter,
    this.diner,
  });

  factory MenuModel.fromFirestore(Map<String, dynamic> data) {
    return MenuModel(
      id: data['id'] ?? '',
      babyId: data['babyId'] ?? '',
      parentId: data['parentId'] ?? '',
      name: data['name'] ?? '',
      startDate: DateTime.parse(data['startDate'] ?? DateTime.now().toIso8601String()),
      endDate: DateTime.parse(data['endDate'] ?? DateTime.now().toIso8601String()),
      period: MenuPeriod.values.firstWhere(
        (e) => e.name == data['period'],
        orElse: () => MenuPeriod.oneWeek,
      ),
      mealTypes: (data['mealTypes'] as List<dynamic>?)
          ?.map((e) => MealType.values.firstWhere(
                (type) => type.name == e,
                orElse: () => MealType.breakfast,
              ))
          .toList() ?? [MealType.breakfast, MealType.lunch],
      allergies: List<String>.from(data['allergies'] ?? []),
      intolerances: List<String>.from(data['intolerances'] ?? []),
      foodsToAvoid: List<String>.from(data['foodsToAvoid'] ?? []),
      dietType: DietType.values.firstWhere(
        (e) => e.name == data['dietType'],
        orElse: () => DietType.omnivore,
      ),
      nutritionGoal: NutritionGoal.values.firstWhere(
        (e) => e.name == data['nutritionGoal'],
        orElse: () => NutritionGoal.balanced,
      ),
      cookingPreferences: data['cookingPreferences'] != null
          ? CookingPreferences.fromMap(data['cookingPreferences'])
          : null,
      days: (data['days'] as List<dynamic>?)
          ?.map((e) => DayMenu.fromMap(e))
          .toList() ?? [],
      createdAt: DateTime.parse(data['createdAt'] ?? DateTime.now().toIso8601String()),
      isFavorite: data['isFavorite'] ?? false,
      aiNotes: data['aiNotes'],
      date: data['date'] != null ? DateTime.parse(data['date']) : null,
      totalCalories: data['totalCalories'],
      generatedBy: data['generatedBy'],
      conseilsDuJour: data['conseilsDuJour'] != null ? List<String>.from(data['conseilsDuJour']) : null,
      petitDejeuner: data['petitDejeuner'] != null ? Meal.fromMap(data['petitDejeuner']) : null,
      dejeuner: data['dejeuner'] != null ? Meal.fromMap(data['dejeuner']) : null,
      gouter: data['gouter'] != null ? Meal.fromMap(data['gouter']) : null,
      diner: data['diner'] != null ? Meal.fromMap(data['diner']) : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'babyId': babyId,
      'parentId': parentId,
      'name': name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'period': period.name,
      'mealTypes': mealTypes.map((e) => e.name).toList(),
      'allergies': allergies,
      'intolerances': intolerances,
      'foodsToAvoid': foodsToAvoid,
      'dietType': dietType.name,
      'nutritionGoal': nutritionGoal.name,
      'cookingPreferences': cookingPreferences?.toMap(),
      'days': days.map((e) => e.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'isFavorite': isFavorite,
      'aiNotes': aiNotes,
      'date': date?.toIso8601String(),
      'totalCalories': totalCalories,
      'generatedBy': generatedBy,
      'conseilsDuJour': conseilsDuJour,
      'petitDejeuner': petitDejeuner?.toMap(),
      'dejeuner': dejeuner?.toMap(),
      'gouter': gouter?.toMap(),
      'diner': diner?.toMap(),
    };
  }

  MenuModel copyWith({
    String? id,
    String? babyId,
    String? parentId,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    MenuPeriod? period,
    List<MealType>? mealTypes,
    List<String>? allergies,
    List<String>? intolerances,
    List<String>? foodsToAvoid,
    DietType? dietType,
    NutritionGoal? nutritionGoal,
    CookingPreferences? cookingPreferences,
    List<DayMenu>? days,
    DateTime? createdAt,
    bool? isFavorite,
    String? aiNotes,
    DateTime? date,
    int? totalCalories,
    bool? generatedBy,
    List<String>? conseilsDuJour,
    Meal? petitDejeuner,
    Meal? dejeuner,
    Meal? gouter,
    Meal? diner,
  }) {
    return MenuModel(
      id: id ?? this.id,
      babyId: babyId ?? this.babyId,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      period: period ?? this.period,
      mealTypes: mealTypes ?? this.mealTypes,
      allergies: allergies ?? this.allergies,
      intolerances: intolerances ?? this.intolerances,
      foodsToAvoid: foodsToAvoid ?? this.foodsToAvoid,
      dietType: dietType ?? this.dietType,
      nutritionGoal: nutritionGoal ?? this.nutritionGoal,
      cookingPreferences: cookingPreferences ?? this.cookingPreferences,
      days: days ?? this.days,
      createdAt: createdAt ?? this.createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
      aiNotes: aiNotes ?? this.aiNotes,
      date: date ?? this.date,
      totalCalories: totalCalories ?? this.totalCalories,
      generatedBy: generatedBy ?? this.generatedBy,
      conseilsDuJour: conseilsDuJour ?? this.conseilsDuJour,
      petitDejeuner: petitDejeuner ?? this.petitDejeuner,
      dejeuner: dejeuner ?? this.dejeuner,
      gouter: gouter ?? this.gouter,
      diner: diner ?? this.diner,
    );
  }
}

enum MenuPeriod { oneWeek, twoWeeks, oneMonth }

enum MealType { breakfast, lunch, snack, dinner, collation }

enum DietType { omnivore, vegetarian, vegan, glutenFree, lactoseFree }

enum NutritionGoal { 
  weightGain, 
  weightLoss, 
  maintenance, 
  balanced, 
  immuneBoost, 
  digestion 
}

class CookingPreferences {
  final int maxPrepTime; // en minutes
  final DifficultyLevel difficulty;
  final List<CuisineType> cuisines;

  const CookingPreferences({
    required this.maxPrepTime,
    required this.difficulty,
    required this.cuisines,
  });

  factory CookingPreferences.fromMap(Map<String, dynamic> data) {
    return CookingPreferences(
      maxPrepTime: data['maxPrepTime'] ?? 30,
      difficulty: DifficultyLevel.values.firstWhere(
        (e) => e.name == data['difficulty'],
        orElse: () => DifficultyLevel.easy,
      ),
      cuisines: (data['cuisines'] as List<dynamic>?)
          ?.map((e) => CuisineType.values.firstWhere(
                (type) => type.name == e,
                orElse: () => CuisineType.french,
              ))
          .toList() ?? [CuisineType.french],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'maxPrepTime': maxPrepTime,
      'difficulty': difficulty.name,
      'cuisines': cuisines.map((e) => e.name).toList(),
    };
  }
}

enum DifficultyLevel { easy, medium, advanced }

enum CuisineType { french, italian, asian, all }

class DayMenu {
  final DateTime date;
  final List<Meal> meals;

  const DayMenu({
    required this.date,
    required this.meals,
  });

  factory DayMenu.fromMap(Map<String, dynamic> data) {
    return DayMenu(
      date: DateTime.parse(data['date']),
      meals: (data['meals'] as List<dynamic>?)
          ?.map((e) => Meal.fromMap(e))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'meals': meals.map((e) => e.toMap()).toList(),
    };
  }
}

class Meal {
  final String id;
  final MealType type;
  final String name;
  final String description;
  final String imageUrl;
  final int calories;
  final int prepTime; // en minutes
  final double aiRating; // note de l'IA (1-5)
  final List<String> ingredients;
  final List<String> instructions;
  final NutritionInfo nutritionInfo;

  const Meal({
    required this.id,
    required this.type,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.calories,
    required this.prepTime,
    required this.aiRating,
    required this.ingredients,
    required this.instructions,
    required this.nutritionInfo,
  });

  factory Meal.fromMap(Map<String, dynamic> data) {
    return Meal(
      id: data['id'] ?? '',
      type: MealType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => MealType.breakfast,
      ),
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      calories: data['calories'] ?? 0,
      prepTime: data['prepTime'] ?? 0,
      aiRating: (data['aiRating'] ?? 0.0).toDouble(),
      ingredients: List<String>.from(data['ingredients'] ?? []),
      instructions: List<String>.from(data['instructions'] ?? []),
      nutritionInfo: NutritionInfo.fromMap(data['nutritionInfo'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'calories': calories,
      'prepTime': prepTime,
      'aiRating': aiRating,
      'ingredients': ingredients,
      'instructions': instructions,
      'nutritionInfo': nutritionInfo.toMap(),
    };
  }
}

class NutritionInfo {
  final double proteins; // en grammes
  final double carbohydrates; // en grammes
  final double fats; // en grammes
  final double fiber; // en grammes
  final double sugar; // en grammes
  final double sodium; // en mg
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

  factory NutritionInfo.fromMap(Map<String, dynamic> data) {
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

  Map<String, dynamic> toMap() {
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