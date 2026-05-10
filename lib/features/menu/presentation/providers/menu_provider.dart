import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/menu_repository_impl.dart';
import '../../domain/models/menu_model.dart';

// Provider pour le repository
final menuRepositoryProvider = Provider<MenuRepositoryImpl>((ref) {
  return MenuRepositoryImpl();
});

// Provider pour les menus d'un parent
final menusByParentProvider = StreamProvider.family<List<MenuModel>, String>((ref, parentId) {
  final repository = ref.read(menuRepositoryProvider);
  return repository.getMenusByParentId(parentId);
});

// Provider pour les menus d'un bébé
final menusByBabyProvider = FutureProvider.family<List<MenuModel>, String>((ref, babyId) async {
  final repository = ref.read(menuRepositoryProvider);
  return await repository.getMenusByBabyId(babyId);
});

// Provider pour un menu spécifique
final menuByIdProvider = FutureProvider.family<MenuModel?, String>((ref, menuId) async {
  final repository = ref.read(menuRepositoryProvider);
  return await repository.getMenuById(menuId);
});

// Provider pour les menus favoris
final favoriteMenusProvider = FutureProvider.family<List<MenuModel>, String>((ref, parentId) async {
  final repository = ref.read(menuRepositoryProvider);
  return await repository.getFavoriteMenus(parentId);
});

// Provider pour les menus d'un pédiatre
final menusByPediatreProvider = FutureProvider.family<List<MenuModel>, String>((ref, pediatreId) async {
  final repository = ref.read(menuRepositoryProvider);
  return await repository.getMenusByPediatreId(pediatreId);
});

// Provider pour la recherche de menus
final searchMenusProvider = FutureProvider.family<List<MenuModel>, Map<String, String>>((ref, params) async {
  final repository = ref.read(menuRepositoryProvider);
  final parentId = params['parentId']!;
  final query = params['query']!;
  return await repository.searchMenus(parentId, query);
});

// Provider pour sauvegarder un menu
final saveMenuProvider = FutureProvider.family<String, MenuModel>((ref, menu) async {
  final repository = ref.read(menuRepositoryProvider);
  return await repository.saveMenu(menu);
});

// Provider pour mettre à jour un menu
final updateMenuProvider = FutureProvider.family<void, MenuModel>((ref, menu) async {
  final repository = ref.read(menuRepositoryProvider);
  return await repository.updateMenu(menu);
});

// Provider pour supprimer un menu
final deleteMenuProvider = FutureProvider.family<void, String>((ref, menuId) async {
  final repository = ref.read(menuRepositoryProvider);
  return await repository.deleteMenu(menuId);
});

// Provider pour basculer le statut favori
final toggleFavoriteProvider = FutureProvider.family<void, Map<String, dynamic>>((ref, params) async {
  final repository = ref.read(menuRepositoryProvider);
  final menuId = params['menuId'] as String;
  final isFavorite = params['isFavorite'] as bool;
  return await repository.toggleMenuFavorite(menuId, isFavorite);
});
