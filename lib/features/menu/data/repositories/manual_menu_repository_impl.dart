import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/manual_menu_model.dart';
import '../../domain/repositories/manual_menu_repository.dart';

class ManualMenuRepositoryImpl implements ManualMenuRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _ensureInitialized() async {
    if (!kIsWeb) {
      await Firebase.initializeApp();
    }
  }

  @override
  Future<List<ManualMenuModel>> getAllApprovedMenus() async {
    try {
      await _ensureInitialized();
      
      // Récupérer tous les menus et filtrer côté client pour éviter les index
      final snapshot = await _firestore
          .collection('manual_menus')
          .get();

      final allMenus = snapshot.docs
          .map((doc) => ManualMenuModel.fromFirestore(doc.data()))
          .toList();

      // Filtrer les menus approuvés et trier côté client
      final approvedMenus = allMenus
          .where((menu) => menu.isApproved)
          .toList();
      
      // Trier par note (décroissant)
      approvedMenus.sort((a, b) => b.rating.compareTo(a.rating));
      
      return approvedMenus;
    } catch (e) {
      debugPrint('Error getting all approved menus: $e');
      return [];
    }
  }

  @override
  Future<List<ManualMenuModel>> getMenusByAge(int ageInMonths) async {
    try {
      await _ensureInitialized();
      
      // Récupérer tous les menus approuvés et filtrer côté client
      final allApprovedMenus = await getAllApprovedMenus();
      
      // Filtrer par âge
      final ageCompatibleMenus = allApprovedMenus.where((menu) {
        return ageInMonths >= menu.minAgeMonths && ageInMonths <= menu.maxAgeMonths;
      }).toList();
      
      return ageCompatibleMenus;
    } catch (e) {
      debugPrint('Error getting menus by age: $e');
      return [];
    }
  }

  @override
  Future<List<ManualMenuModel>> getCompatibleMenus({
    required int ageInMonths,
    required double weight,
    required List<String> allergies,
    required List<String> restrictions,
  }) async {
    try {
      await _ensureInitialized();
      
      // Récupérer tous les menus approuvés
      final allMenus = await getAllApprovedMenus();
      
      // Filtrer par compatibilité
      final compatibleMenus = allMenus.where((menu) {
        return menu.isCompatibleWithBaby(
          ageInMonths: ageInMonths,
          weight: weight,
          babyAllergies: allergies,
          babyRestrictions: restrictions,
        );
      }).toList();

      // Trier par score de compatibilité
      compatibleMenus.sort((a, b) {
        final scoreA = a.getCompatibilityScore(
          ageInMonths: ageInMonths,
          weight: weight,
          babyAllergies: allergies,
          babyRestrictions: restrictions,
        );
        final scoreB = b.getCompatibilityScore(
          ageInMonths: ageInMonths,
          weight: weight,
          babyAllergies: allergies,
          babyRestrictions: restrictions,
        );
        return scoreB.compareTo(scoreA);
      });

      return compatibleMenus;
    } catch (e) {
      debugPrint('Error getting compatible menus: $e');
      return [];
    }
  }

  @override
  Future<ManualMenuModel?> getMenuById(String id) async {
    try {
      await _ensureInitialized();
      
      final doc = await _firestore
          .collection('manual_menus')
          .doc(id)
          .get();

      if (doc.exists) {
        return ManualMenuModel.fromFirestore(doc.data()!);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting menu by ID: $e');
      return null;
    }
  }

  @override
  Future<List<ManualMenuModel>> getMenusByNutritionist(String nutritionistId) async {
    try {
      await _ensureInitialized();
      
      // Récupérer tous les menus approuvés et filtrer côté client
      final allApprovedMenus = await getAllApprovedMenus();
      
      // Filtrer par nutritionniste
      final nutritionistMenus = allApprovedMenus
          .where((menu) => menu.nutritionistId == nutritionistId)
          .toList();
      
      // Trier par date de création (décroissant)
      nutritionistMenus.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return nutritionistMenus;
    } catch (e) {
      debugPrint('Error getting menus by nutritionist: $e');
      return [];
    }
  }

  @override
  Future<List<ManualMenuModel>> getMenusByTags(List<String> tags) async {
    try {
      await _ensureInitialized();
      
      // Récupérer tous les menus approuvés et filtrer côté client
      final allApprovedMenus = await getAllApprovedMenus();
      
      // Filtrer par tags
      final taggedMenus = allApprovedMenus.where((menu) {
        return tags.any((tag) => menu.tags.contains(tag));
      }).toList();
      
      return taggedMenus;
    } catch (e) {
      debugPrint('Error getting menus by tags: $e');
      return [];
    }
  }

  @override
  Future<List<ManualMenuModel>> getMenusByDifficulty(String difficulty) async {
    try {
      await _ensureInitialized();
      
      // Récupérer tous les menus approuvés et filtrer côté client
      final allApprovedMenus = await getAllApprovedMenus();
      
      // Filtrer par difficulté
      final difficultyMenus = allApprovedMenus
          .where((menu) => menu.difficulty == difficulty)
          .toList();
      
      return difficultyMenus;
    } catch (e) {
      debugPrint('Error getting menus by difficulty: $e');
      return [];
    }
  }

  @override
  Future<List<ManualMenuModel>> getMenusByCuisine(String cuisine) async {
    try {
      await _ensureInitialized();
      
      // Récupérer tous les menus approuvés et filtrer côté client
      final allApprovedMenus = await getAllApprovedMenus();
      
      // Filtrer par cuisine
      final cuisineMenus = allApprovedMenus
          .where((menu) => menu.cuisine == cuisine)
          .toList();
      
      return cuisineMenus;
    } catch (e) {
      debugPrint('Error getting menus by cuisine: $e');
      return [];
    }
  }

  @override
  Future<List<ManualMenuModel>> searchMenus(String query) async {
    try {
      await _ensureInitialized();
      
      // Récupérer tous les menus approuvés et filtrer côté client
      final allApprovedMenus = await getAllApprovedMenus();

      // Filtrer par recherche textuelle
      final searchResults = allApprovedMenus.where((menu) {
        final searchText = query.toLowerCase();
        return menu.title.toLowerCase().contains(searchText) ||
               menu.description.toLowerCase().contains(searchText) ||
               menu.tags.any((tag) => tag.toLowerCase().contains(searchText)) ||
               menu.nutritionistName.toLowerCase().contains(searchText);
      }).toList();

      return searchResults;
    } catch (e) {
      debugPrint('Error searching menus: $e');
      return [];
    }
  }

  @override
  Future<void> incrementUsageCount(String menuId) async {
    try {
      await _ensureInitialized();
      
      await _firestore
          .collection('manual_menus')
          .doc(menuId)
          .update({
        'usageCount': FieldValue.increment(1),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      debugPrint('Error incrementing usage count: $e');
    }
  }

  @override
  Future<void> addRating(String menuId, double rating) async {
    try {
      await _ensureInitialized();
      
      // Récupérer le menu actuel
      final doc = await _firestore
          .collection('manual_menus')
          .doc(menuId)
          .get();

      if (doc.exists) {
        final currentData = doc.data()!;
        final currentRating = (currentData['rating'] ?? 0.0).toDouble();
        final currentCount = (currentData['ratingCount'] ?? 0).toInt();
        
        // Calculer la nouvelle moyenne
        final newCount = currentCount + 1;
        final newRating = ((currentRating * currentCount) + rating) / newCount;
        
        await _firestore
            .collection('manual_menus')
            .doc(menuId)
            .update({
          'rating': newRating,
          'ratingCount': newCount,
          'updatedAt': Timestamp.now(),
        });
      }
    } catch (e) {
      debugPrint('Error adding rating: $e');
    }
  }

  @override
  Future<List<ManualMenuModel>> getPopularMenus({int limit = 10}) async {
    try {
      await _ensureInitialized();
      
      // Récupérer tous les menus approuvés et filtrer côté client
      final allApprovedMenus = await getAllApprovedMenus();
      
      // Trier par nombre d'utilisations (décroissant)
      allApprovedMenus.sort((a, b) => b.usageCount.compareTo(a.usageCount));
      
      // Limiter le nombre de résultats
      return allApprovedMenus.take(limit).toList();
    } catch (e) {
      debugPrint('Error getting popular menus: $e');
      return [];
    }
  }

  @override
  Future<List<ManualMenuModel>> getTopRatedMenus({int limit = 10}) async {
    try {
      await _ensureInitialized();
      
      // Récupérer tous les menus approuvés et filtrer côté client
      final allApprovedMenus = await getAllApprovedMenus();
      
      // Trier par note (décroissant)
      allApprovedMenus.sort((a, b) => b.rating.compareTo(a.rating));
      
      // Limiter le nombre de résultats
      return allApprovedMenus.take(limit).toList();
    } catch (e) {
      debugPrint('Error getting top rated menus: $e');
      return [];
    }
  }

  @override
  Future<List<ManualMenuModel>> getRecentMenus({int limit = 10}) async {
    try {
      await _ensureInitialized();
      
      // Récupérer tous les menus approuvés et filtrer côté client
      final allApprovedMenus = await getAllApprovedMenus();
      
      // Trier par date de création (décroissant)
      allApprovedMenus.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      // Limiter le nombre de résultats
      return allApprovedMenus.take(limit).toList();
    } catch (e) {
      debugPrint('Error getting recent menus: $e');
      return [];
    }
  }
}
