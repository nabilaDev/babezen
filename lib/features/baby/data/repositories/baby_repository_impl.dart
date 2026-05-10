import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/baby_model.dart';
import '../../domain/repositories/baby_repository.dart';

class BabyRepositoryImpl implements BabyRepository {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  Future<void> _ensureInitialized() async {
    try {
      print('🔥 Firebase: Vérification de l\'initialisation...');
      print('🌐 Plateforme: ${kIsWeb ? 'Web' : 'Mobile'}');
      
      final apps = Firebase.apps;
      if (apps.isNotEmpty) {
        print('✅ Firebase: App initialisée: ${apps.first.name}');
        print('✅ Firebase Firestore: ${_firestore.app.name}');
      } else {
        print('❌ Firebase: Aucune app initialisée');
        throw Exception('Firebase non initialisé');
      }
      
    } catch (e) {
      print('❌ Firebase: Erreur d\'initialisation: $e');
      print('❌ Firebase: Type d\'erreur: ${e.runtimeType}');
      rethrow;
    }
  }

  @override
  Stream<List<BabyModel>> getBabiesByParentId(String parentId) {
    try {
      return _firestore
          .collection('babies')
          .where('parentId', isEqualTo: parentId)
          .snapshots()
          .map((snapshot) {
        final babies = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return BabyModel.fromFirestore(data);
        }).toList();
        
        // Trier par date de création (plus récent en premier)
        babies.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return babies;
      });
    } catch (e) {
      print('❌ Firebase Error: Erreur lors de la récupération des bébés: $e');
      return Stream.value([]);
    }
  }

  @override
  Future<void> addBaby({
    required String parentId,
    required String name,
    required DateTime birthDate,
    required double weight,
    required List<String> allergies,
    required List<String> restrictions,
  }) async {
    try {
      await _ensureInitialized();
      print('🔥 Firebase: Début de l\'ajout du bébé $name pour le parent $parentId');
      
      final babyData = {
        'parentId': parentId,
        'name': name,
        'birthDate': birthDate.toIso8601String(),
        'weight': weight,
        'allergies': allergies,
        'restrictions': restrictions,
        'createdAt': DateTime.now().toIso8601String(),
      };

      await _firestore.collection('babies').add(babyData);
      print('✅ Firebase Firestore: Bébé $name ajouté avec succès');
    } catch (e) {
      print('❌ Firebase Error: Erreur lors de l\'ajout du bébé: $e');
      throw Exception('Erreur lors de l\'ajout du bébé: $e');
    }
  }

  @override
  Future<void> updateBaby({
    required String babyId,
    required String name,
    required DateTime birthDate,
    required double weight,
    required List<String> allergies,
    required List<String> restrictions,
  }) async {
    try {
      await _ensureInitialized();
      print('🔥 Firebase: Début de la mise à jour du bébé $babyId');
      
      final babyData = {
        'name': name,
        'birthDate': birthDate.toIso8601String(),
        'weight': weight,
        'allergies': allergies,
        'restrictions': restrictions,
      };

      await _firestore.collection('babies').doc(babyId).update(babyData);
      print('✅ Firebase Firestore: Bébé $babyId mis à jour avec succès');
    } catch (e) {
      print('❌ Firebase Error: Erreur lors de la mise à jour du bébé: $e');
      throw Exception('Erreur lors de la mise à jour du bébé: $e');
    }
  }

  @override
  Future<void> deleteBaby(String babyId) async {
    try {
      await _ensureInitialized();
      print('🔥 Firebase: Début de la suppression du bébé $babyId');
      
      await _firestore.collection('babies').doc(babyId).delete();
      print('✅ Firebase Firestore: Bébé $babyId supprimé avec succès');
    } catch (e) {
      print('❌ Firebase Error: Erreur lors de la suppression du bébé: $e');
      throw Exception('Erreur lors de la suppression du bébé: $e');
    }
  }

  @override
  Future<BabyModel?> getBabyById(String babyId) async {
    try {
      await _ensureInitialized();
      print('🔥 Firebase: Récupération du bébé $babyId');
      
      final doc = await _firestore.collection('babies').doc(babyId).get();
      
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;
        print('✅ Firebase Firestore: Bébé $babyId récupéré avec succès');
        return BabyModel.fromFirestore(data);
      } else {
        print('❌ Firebase Firestore: Bébé $babyId non trouvé');
        return null;
      }
    } catch (e) {
      print('❌ Firebase Error: Erreur lors de la récupération du bébé: $e');
      return null;
    }
  }
}