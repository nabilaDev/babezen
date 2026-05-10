import '../models/menu_model.dart';

abstract class MenuRepository {
  Future<void> _ensureInitialized();
  
  Stream<List<MenuModel>> getMenusByParentId(String parentId);
  Future<List<MenuModel>> getMenusByBabyId(String babyId);
  Future<MenuModel?> getMenuById(String menuId);
  Future<String> saveMenu(MenuModel menu);
  Future<void> updateMenu(MenuModel menu);
  Future<void> deleteMenu(String menuId);
  Future<List<MenuModel>> getFavoriteMenus(String parentId);
  Future<void> toggleMenuFavorite(String menuId, bool isFavorite);
  Future<List<MenuModel>> getMenusByPediatreId(String pediatreId);
  Future<List<MenuModel>> searchMenus(String parentId, String query);
  Future<List<MenuModel>> getMenuByDateRange(DateTime startDate, DateTime endDate);
  Future<List<MenuModel>> getMenuHistory();
}