import '../models/manual_menu_model.dart';

abstract class ManualMenuRepository {
  // Récupérer tous les menus manuels approuvés
  Future<List<ManualMenuModel>> getAllApprovedMenus();
  
  // Récupérer les menus manuels par âge
  Future<List<ManualMenuModel>> getMenusByAge(int ageInMonths);
  
  // Récupérer les menus manuels compatibles avec un bébé
  Future<List<ManualMenuModel>> getCompatibleMenus({
    required int ageInMonths,
    required double weight,
    required List<String> allergies,
    required List<String> restrictions,
  });
  
  // Récupérer un menu manuel par ID
  Future<ManualMenuModel?> getMenuById(String id);
  
  // Récupérer les menus manuels par nutritionniste
  Future<List<ManualMenuModel>> getMenusByNutritionist(String nutritionistId);
  
  // Récupérer les menus manuels par tags
  Future<List<ManualMenuModel>> getMenusByTags(List<String> tags);
  
  // Récupérer les menus manuels par difficulté
  Future<List<ManualMenuModel>> getMenusByDifficulty(String difficulty);
  
  // Récupérer les menus manuels par cuisine
  Future<List<ManualMenuModel>> getMenusByCuisine(String cuisine);
  
  // Rechercher des menus manuels
  Future<List<ManualMenuModel>> searchMenus(String query);
  
  // Incrémenter le compteur d'utilisation
  Future<void> incrementUsageCount(String menuId);
  
  // Ajouter une évaluation
  Future<void> addRating(String menuId, double rating);
  
  // Récupérer les menus les plus populaires
  Future<List<ManualMenuModel>> getPopularMenus({int limit = 10});
  
  // Récupérer les menus les mieux notés
  Future<List<ManualMenuModel>> getTopRatedMenus({int limit = 10});
  
  // Récupérer les menus récents
  Future<List<ManualMenuModel>> getRecentMenus({int limit = 10});
}
