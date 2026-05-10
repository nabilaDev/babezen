import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/manual_menu_repository_impl.dart';
import '../../domain/models/manual_menu_model.dart';
import '../../domain/repositories/manual_menu_repository.dart';

// Provider pour le repository
final manualMenuRepositoryProvider = Provider<ManualMenuRepository>((ref) {
  return ManualMenuRepositoryImpl();
});

// Provider pour tous les menus approuvés
final allApprovedMenusProvider = FutureProvider<List<ManualMenuModel>>((ref) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  return await repository.getAllApprovedMenus();
});

// Provider pour les menus par âge
final menusByAgeProvider = FutureProvider.family<List<ManualMenuModel>, int>((ref, ageInMonths) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  return await repository.getMenusByAge(ageInMonths);
});

// Provider pour les menus compatibles
final compatibleMenusProvider = FutureProvider.family<List<ManualMenuModel>, Map<String, dynamic>>((ref, params) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  return await repository.getCompatibleMenus(
    ageInMonths: params['ageInMonths'] as int,
    weight: params['weight'] as double,
    allergies: List<String>.from(params['allergies'] ?? []),
    restrictions: List<String>.from(params['restrictions'] ?? []),
  );
});

// Provider pour un menu spécifique
final manualMenuByIdProvider = FutureProvider.family<ManualMenuModel?, String>((ref, id) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  return await repository.getMenuById(id);
});

// Provider pour les menus par nutritionniste
final menusByNutritionistProvider = FutureProvider.family<List<ManualMenuModel>, String>((ref, nutritionistId) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  return await repository.getMenusByNutritionist(nutritionistId);
});

// Provider pour les menus par tags
final menusByTagsProvider = FutureProvider.family<List<ManualMenuModel>, List<String>>((ref, tags) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  return await repository.getMenusByTags(tags);
});

// Provider pour les menus par difficulté
final menusByDifficultyProvider = FutureProvider.family<List<ManualMenuModel>, String>((ref, difficulty) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  return await repository.getMenusByDifficulty(difficulty);
});

// Provider pour les menus par cuisine
final menusByCuisineProvider = FutureProvider.family<List<ManualMenuModel>, String>((ref, cuisine) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  return await repository.getMenusByCuisine(cuisine);
});

// Provider pour la recherche de menus
final searchMenusProvider = FutureProvider.family<List<ManualMenuModel>, String>((ref, query) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  return await repository.searchMenus(query);
});

// Provider pour les menus populaires
final popularMenusProvider = FutureProvider.family<List<ManualMenuModel>, int>((ref, limit) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  return await repository.getPopularMenus(limit: limit);
});

// Provider pour les menus les mieux notés
final topRatedMenusProvider = FutureProvider.family<List<ManualMenuModel>, int>((ref, limit) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  return await repository.getTopRatedMenus(limit: limit);
});

// Provider pour les menus récents
final recentMenusProvider = FutureProvider.family<List<ManualMenuModel>, int>((ref, limit) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  return await repository.getRecentMenus(limit: limit);
});

// Provider pour incrémenter le compteur d'utilisation
final incrementUsageProvider = FutureProvider.family<void, String>((ref, menuId) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  await repository.incrementUsageCount(menuId);
});

// Provider pour ajouter une évaluation
final addRatingProvider = FutureProvider.family<void, Map<String, dynamic>>((ref, params) async {
  final repository = ref.read(manualMenuRepositoryProvider);
  await repository.addRating(
    params['menuId'] as String,
    params['rating'] as double,
  );
});
