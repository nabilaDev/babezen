import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/menu_model.dart';
import '../../domain/repositories/menu_repository.dart';

class MenuRepositoryImpl implements MenuRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<void> _ensureInitialized() async {
    if (!kIsWeb) {
      await Firebase.initializeApp();
    }
  }

  @override
  Stream<List<MenuModel>> getMenusByParentId(String parentId) {
    try {
      return _firestore
          .collection('menus')
          .where('parentId', isEqualTo: parentId)
          .snapshots()
          .map((snapshot) {
        // Trier localement pour éviter le besoin d'index
        final menus = snapshot.docs
            .map((doc) => MenuModel.fromFirestore(doc.data()))
            .toList();
        
        // Trier par date de création (plus récent en premier)
        menus.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        
        return menus;
      });
    } catch (e) {
      debugPrint('Error getting menus by parent ID: $e');
      return Stream.value([]);
    }
  }

  @override
  Future<List<MenuModel>> getMenusByBabyId(String babyId) async {
    try {
      await _ensureInitialized();
      
      final querySnapshot = await _firestore
          .collection('menus')
          .where('babyId', isEqualTo: babyId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => MenuModel.fromFirestore(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error getting menus by baby ID: $e');
      return [];
    }
  }

  @override
  Future<MenuModel?> getMenuById(String menuId) async {
    try {
      await _ensureInitialized();
      
      final doc = await _firestore.collection('menus').doc(menuId).get();
      
      if (doc.exists) {
        return MenuModel.fromFirestore(doc.data()!);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting menu by ID: $e');
      return null;
    }
  }

  @override
  Future<String> saveMenu(MenuModel menu) async {
    try {
      await _ensureInitialized();
      print('🔄 Sauvegarde du menu: ${menu.name}');
      print('🔄 Données à sauvegarder: ${menu.toFirestore()}');
      
      final docRef = await _firestore.collection('menus').add(menu.toFirestore());
      print('✅ Menu sauvegardé avec succès, ID: ${docRef.id}');
      
      // Mettre à jour le menu avec l'ID généré
      await _firestore.collection('menus').doc(docRef.id).update({
        'id': docRef.id,
      });
      print('✅ ID mis à jour dans le document');
      
      return docRef.id;
    } catch (e) {
      print('❌ Erreur lors de la sauvegarde: $e');
      debugPrint('Error saving menu: $e');
      rethrow;
    }
  }

  @override
  Future<void> updateMenu(MenuModel menu) async {
    try {
      await _ensureInitialized();
      
      await _firestore
          .collection('menus')
          .doc(menu.id)
          .update(menu.toFirestore());
    } catch (e) {
      debugPrint('Error updating menu: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteMenu(String menuId) async {
    try {
      await _ensureInitialized();
      
      await _firestore.collection('menus').doc(menuId).delete();
    } catch (e) {
      debugPrint('Error deleting menu: $e');
      rethrow;
    }
  }

  @override
  Future<List<MenuModel>> getFavoriteMenus(String parentId) async {
    try {
      await _ensureInitialized();
      
      final querySnapshot = await _firestore
          .collection('menus')
          .where('parentId', isEqualTo: parentId)
          .where('isFavorite', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => MenuModel.fromFirestore(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error getting favorite menus: $e');
      return [];
    }
  }

  @override
  Future<void> toggleMenuFavorite(String menuId, bool isFavorite) async {
    try {
      await _ensureInitialized();
      
      await _firestore
          .collection('menus')
          .doc(menuId)
          .update({'isFavorite': isFavorite});
    } catch (e) {
      debugPrint('Error toggling menu favorite: $e');
      rethrow;
    }
  }

  @override
  Future<List<MenuModel>> getMenusByPediatreId(String pediatreId) async {
    try {
      await _ensureInitialized();
      
      final querySnapshot = await _firestore
          .collection('menus')
          .where('pediatreId', isEqualTo: pediatreId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => MenuModel.fromFirestore(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error getting menus by pediatre ID: $e');
      return [];
    }
  }

  @override
  Future<List<MenuModel>> searchMenus(String parentId, String query) async {
    try {
      await _ensureInitialized();
      
      final querySnapshot = await _firestore
          .collection('menus')
          .where('parentId', isEqualTo: parentId)
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThan: query + 'z')
          .orderBy('name')
          .get();

      return querySnapshot.docs
          .map((doc) => MenuModel.fromFirestore(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error searching menus: $e');
      return [];
    }
  }

  @override
  Future<List<MenuModel>> getMenuByDateRange(DateTime startDate, DateTime endDate) async {
    try {
      await _ensureInitialized();
      
      final querySnapshot = await _firestore
          .collection('menus')
          .where('startDate', isGreaterThanOrEqualTo: startDate)
          .where('startDate', isLessThanOrEqualTo: endDate)
          .orderBy('startDate')
          .get();

      return querySnapshot.docs
          .map((doc) => MenuModel.fromFirestore(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error getting menus by date range: $e');
      return [];
    }
  }

  @override
  Future<List<MenuModel>> getMenuHistory() async {
    try {
      await _ensureInitialized();
      
      final querySnapshot = await _firestore
          .collection('menus')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      return querySnapshot.docs
          .map((doc) => MenuModel.fromFirestore(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error getting menu history: $e');
      return [];
    }
  }
}