import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../auth/domain/models/user_model.dart';
import '../../domain/repositories/pediatre_repository.dart';

class PediatreRepositoryImpl implements PediatreRepository {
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
  Stream<List<UserModel>> getPediatres() {
    try {
      return _firestore
          .collection('users')
          .where('role', isEqualTo: 'pediatre')
          .snapshots()
          .map((snapshot) {
        final pediatres = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return UserModel.fromFirestore(data);
        }).toList();
        
        // Trier par nom
        pediatres.sort((a, b) => a.name.compareTo(b.name));
        return pediatres;
      });
    } catch (e) {
      print('❌ Firebase Error: Erreur lors de la récupération des pédiatres: $e');
      return Stream.value([]);
    }
  }

  @override
  Future<UserModel?> getPediatreById(String pediatreId) async {
    try {
      await _ensureInitialized();
      print('🔥 Firebase: Récupération du pédiatre $pediatreId');
      
      final doc = await _firestore.collection('users').doc(pediatreId).get();
      
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;
        print('✅ Firebase Firestore: Pédiatre $pediatreId récupéré avec succès');
        return UserModel.fromFirestore(data);
      } else {
        print('❌ Firebase Firestore: Pédiatre $pediatreId non trouvé');
        return null;
      }
    } catch (e) {
      print('❌ Firebase Error: Erreur lors de la récupération du pédiatre: $e');
      return null;
    }
  }
}
