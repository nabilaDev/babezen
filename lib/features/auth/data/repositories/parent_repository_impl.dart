import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../domain/models/user_model.dart';

class ParentRepositoryImpl {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  Future<void> _ensureInitialized() async {
    try {
      print('🔥 Firebase: Vérification de l\'initialisation...');
      print('🌐 Plateforme: ${kIsWeb ? 'Web' : 'Mobile'}');
      
      final apps = Firebase.apps;
      if (apps.isNotEmpty) {
        print('✅ Firebase: App initialisée: ${apps.first.name}');
        print('✅ Firebase Auth: ${_auth.app.name}');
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

  Future<UserModel?> registerParent({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required String street,
    required String city,
    required String postalCode,
    String? selectedPediatre,
  }) async {
    try {
      await _ensureInitialized();
      print('🔥 Firebase: Début de l\'inscription pour $email');
      
      // Créer l'utilisateur avec Firebase Auth
      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final user = userCredential.user!;
        print('✅ Firebase Auth: Utilisateur créé avec UID: ${user.uid}');
        
        // Préparer les données pour Firestore
        final fullName = '$firstName $lastName';
        final fullAddress = '$street, $city $postalCode';
        
        final userData = {
          'id': user.uid,
          'email': email,
          'name': fullName,
          'role': 'maman',
          'createdAt': DateTime.now().toIso8601String(),
          'subscription': 'free',
          'selectedPediatre': selectedPediatre,
          'phone': phone,
          'address': fullAddress,
        };

        // Sauvegarder dans Firestore
        await _firestore.collection('users').doc(user.uid).set(userData);
        print('✅ Firebase Firestore: Données parent sauvegardées');
        
        // Retourner le modèle utilisateur
        return UserModel.fromMap(userData);
      }
      
      return null;
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      String errorMessage = 'Erreur lors de l\'inscription';
      
      switch (e.code) {
        case 'email-already-in-use':
          errorMessage = 'Cette adresse email est déjà utilisée';
          break;
        case 'invalid-email':
          errorMessage = 'Adresse email invalide';
          break;
        case 'weak-password':
          errorMessage = 'Le mot de passe est trop faible';
          break;
        case 'configuration-not-found':
          errorMessage = 'Configuration Firebase non trouvée. Veuillez vérifier la configuration.';
          break;
        default:
          errorMessage = 'Erreur d\'inscription: ${e.message}';
      }
      
      throw Exception(errorMessage);
    } on FirebaseException catch (e) {
      print('❌ Firebase Error: ${e.code} - ${e.message}');
      throw Exception('Erreur Firebase: ${e.message}');
    } catch (e) {
      print('❌ General Error: $e');
      throw Exception('Erreur lors de l\'inscription: $e');
    }
  }
}
