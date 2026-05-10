import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../domain/models/user_model.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../firebase_options.dart';

class AuthRepositoryImpl implements AuthRepository {
  // Utilisation directe des instances Firebase
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  Future<void> _ensureInitialized() async {
    try {
      print('🔥 Firebase: Vérification de l\'initialisation...');
      print('🌐 Plateforme: ${kIsWeb ? 'Web' : 'Mobile'}');
      
      // Firebase est déjà initialisé dans main.dart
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

  @override
  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _ensureInitialized();
      print('🔥 Firebase: Début de la connexion pour $email');
      
      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final user = userCredential.user!;
        print('✅ Firebase Auth: Connexion réussie pour UID: ${user.uid}');
        
        // Récupérer les données utilisateur depuis Firestore
        final doc = await _firestore.collection('users').doc(user.uid).get();
        
        if (doc.exists) {
          final userData = doc.data()!;
          print('✅ Firebase Firestore: Données utilisateur récupérées');
          print('👤 Rôle: ${userData['role']}');
          print('📧 Email: ${userData['email']}');
          print('👤 Nom: ${userData['name']}');
          
          return UserModel.fromMap(userData);
        } else {
          print('❌ Firebase Firestore: Aucune donnée utilisateur trouvée');
          return null;
        }
      }
      return null;
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      String errorMessage = 'Erreur de connexion';
      
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'Aucun utilisateur trouvé avec cet email';
          break;
        case 'wrong-password':
          errorMessage = 'Mot de passe incorrect';
          break;
        case 'invalid-email':
          errorMessage = 'Email invalide';
          break;
        case 'user-disabled':
          errorMessage = 'Ce compte a été désactivé';
          break;
        case 'configuration-not-found':
          errorMessage = 'Configuration Firebase non trouvée. Veuillez vérifier la configuration.';
          break;
        default:
          errorMessage = 'Erreur de connexion: ${e.message}';
      }
      
      throw Exception(errorMessage);
    } on FirebaseException catch (e) {
      print('❌ Firebase Error: ${e.code} - ${e.message}');
      throw Exception('Erreur Firebase: ${e.message}');
    } catch (e) {
      print('❌ General Error: $e');
      throw Exception('Erreur lors de la connexion: $e');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _ensureInitialized();
      
      await _auth.signOut();
      print('✅ Firebase Auth: Déconnexion réussie');
    } catch (e) {
      print('❌ Firebase Auth Error lors de la déconnexion: $e');
      throw Exception('Erreur lors de la déconnexion: $e');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      await _ensureInitialized();
      
      final user = _auth.currentUser;
      if (user != null) {
        print('✅ Firebase Auth: Utilisateur actuel trouvé: ${user.uid}');
        
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final userData = doc.data()!;
          print('✅ Firebase Firestore: Données utilisateur actuel récupérées');
          return UserModel.fromMap(userData);
        }
      }
      print('ℹ️ Firebase: Aucun utilisateur connecté');
      return null;
    } catch (e) {
      print('❌ Firebase Error lors de la récupération: $e');
      return null;
    }
  }
}