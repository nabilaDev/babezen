import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../domain/models/user_model.dart';
import '../../domain/repositories/pediatre_repository.dart';
import '../../../../firebase_options.dart';

class PediatreRepositoryImpl implements PediatreRepository {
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
        Future<UserModel?> registerPediatre({
          required String email,
          required String password,
          required String name,
          required String phone,
          required String address,
          required String speciality,
          required String experience,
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
              
              // Créer le modèle utilisateur
              final userModel = UserModel(
                id: user.uid,
                email: email,
                name: name,
                role: UserRole.pediatre,
                subscription: 'free',
                createdAt: DateTime.now(),
                phone: phone,
                address: address,
                speciality: speciality,
                experience: experience,
              );

              // Sauvegarder dans Firestore
              await _firestore
                  .collection('users')
                  .doc(user.uid)
                  .set(userModel.toMap());

              print('✅ Firebase Firestore: Données sauvegardées');
              print('📧 Email: $email');
              print('👤 Nom: $name');
              print('🏥 Spécialité: $speciality');
              print('📱 Téléphone: $phone');
              print('📍 Adresse: $address');
              print('⏰ Expérience: $experience ans');

              return userModel;
            }
            return null;
          } on FirebaseAuthException catch (e) {
            print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
            String errorMessage = 'Erreur d\'authentification';
            
            switch (e.code) {
              case 'weak-password':
                errorMessage = 'Le mot de passe est trop faible';
                break;
              case 'email-already-in-use':
                errorMessage = 'Cet email est déjà utilisé';
                break;
              case 'invalid-email':
                errorMessage = 'Email invalide';
                break;
              case 'configuration-not-found':
                errorMessage = 'Configuration Firebase non trouvée. Veuillez vérifier la configuration.';
                break;
              default:
                errorMessage = 'Erreur d\'authentification: ${e.message}';
            }
            
            throw Exception(errorMessage);
          } on FirebaseException catch (e) {
            print('❌ Firebase Error: ${e.code} - ${e.message}');
            throw Exception('Erreur Firebase: ${e.message}');
          } catch (e) {
            print('❌ General Error: $e');
            
            // Si c'est une erreur de configuration Firebase sur le web
            if (kIsWeb && e.toString().contains('configuration-not-found')) {
              print('🌐 Firebase Web: Configuration non trouvée, utilisation des mocks');
              
              // Retourner un mock utilisateur pour le développement
              final mockUser = UserModel(
                id: 'mock_${DateTime.now().millisecondsSinceEpoch}',
                email: email,
                name: name,
                role: UserRole.pediatre,
                subscription: 'free',
                createdAt: DateTime.now(),
                phone: phone,
                address: address,
                speciality: speciality,
                experience: experience,
              );
              
              print('✅ Mock User: Utilisateur mock créé');
              return mockUser;
            }
            
            throw Exception('Erreur lors de l\'inscription: $e');
          }
        }

  Future<UserModel?> _registerPediatreMock({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String address,
    required String speciality,
    required String experience,
  }) async {
    // Simulation d'un délai réseau
    await Future.delayed(const Duration(seconds: 2));
    
    // Mock de création d'utilisateur
    final userModel = UserModel(
      id: 'mock_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      name: name,
      role: UserRole.pediatre,
      subscription: 'free',
      createdAt: DateTime.now(),
      phone: phone,
      address: address,
      speciality: speciality,
      experience: experience,
    );

    // Simulation de sauvegarde réussie
    print('🔥 Firebase Mock: Utilisateur créé avec succès');
    print('📧 Email: $email');
    print('👤 Nom: $name');
    print('🏥 Spécialité: $speciality');
    print('📱 Téléphone: $phone');
    print('📍 Adresse: $address');
    print('⏰ Expérience: $experience ans');

    return userModel;
  }

  @override
  Future<UserModel?> loginPediatre({
    required String email,
    required String password,
  }) async {
    try {
      await _ensureInitialized();
      print('🔥 Firebase: Début de la connexion pour $email');
      
      // Forcer l'utilisation de Firebase même sur le web
      if (_auth == null || _firestore == null) {
        print('❌ Firebase: Services non disponibles');
        throw Exception('Firebase Auth ou Firestore non initialisé');
      }
      
      final UserCredential userCredential = await _auth!.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final user = userCredential.user!;
        print('✅ Firebase Auth: Connexion réussie pour UID: ${user.uid}');
        
        // Récupérer les données utilisateur depuis Firestore
        final doc = await _firestore!.collection('users').doc(user.uid).get();
        
        if (doc.exists) {
          final userData = doc.data()!;
          print('✅ Firebase Firestore: Données utilisateur récupérées');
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

  Future<UserModel?> _loginPediatreMock({
    required String email,
    required String password,
  }) async {
    // Simulation d'un délai réseau
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock de connexion
    print('🔥 Firebase Mock: Connexion réussie');
    print('📧 Email: $email');
    
    // Retourner un utilisateur mock
    return UserModel(
      id: 'mock_user_123',
      email: email,
      name: 'Dr. Mock Pédiatre',
      role: UserRole.pediatre,
      subscription: 'premium',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      phone: '+33 1 23 45 67 89',
      address: '123 Rue de la Santé, Paris',
      speciality: 'Pédiatrie Générale',
      experience: '5',
    );
  }

  @override
  Future<void> logout() async {
    try {
      await _ensureInitialized();
      
      if (_auth != null) {
        await _auth!.signOut();
        print('✅ Firebase Auth: Déconnexion réussie');
      } else {
        print('🌐 Mode Web: Déconnexion mock');
      }
    } catch (e) {
      print('❌ Firebase Auth Error lors de la déconnexion: $e');
      if (kIsWeb) {
        print('🌐 Mode Web: Déconnexion mock en cas d\'erreur');
      } else {
        throw Exception('Erreur lors de la déconnexion: $e');
      }
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      await _ensureInitialized();
      
      if (_auth != null && _firestore != null) {
        final user = _auth!.currentUser;
        if (user != null) {
          print('✅ Firebase Auth: Utilisateur actuel trouvé: ${user.uid}');
          
          final doc = await _firestore!.collection('users').doc(user.uid).get();
          if (doc.exists) {
            final userData = doc.data()!;
            print('✅ Firebase Firestore: Données utilisateur actuel récupérées');
            return UserModel.fromMap(userData);
          }
        }
        print('ℹ️ Firebase: Aucun utilisateur connecté');
        return null;
      } else {
        print('🌐 Mode Web: Aucun utilisateur connecté (mock)');
        return null;
      }
    } catch (e) {
      print('❌ Firebase Error lors de la récupération: $e');
      if (kIsWeb) {
        print('🌐 Mode Web: Aucun utilisateur connecté (mock)');
        return null;
      }
      return null;
    }
  }

  @override
  Future<UserModel?> updateProfile({
    required String userId,
    String? phone,
    String? address,
    String? speciality,
    String? experience,
  }) async {
    try {
      await _ensureInitialized();
      if (kDebugMode) {
        print('🔥 Firebase: Mise à jour du profil pour $userId');
      }
      
      // Préparer les données à mettre à jour
      final updateData = <String, dynamic>{};
      if (phone != null) updateData['phone'] = phone;
      if (address != null) updateData['address'] = address;
      if (speciality != null) updateData['speciality'] = speciality;
      if (experience != null) updateData['experience'] = experience;
      
      if (updateData.isEmpty) {
        if (kDebugMode) {
          print('⚠️ Aucune donnée à mettre à jour');
        }
        return null;
      }
      
      // Mettre à jour dans Firestore
      await _firestore
          .collection('users')
          .doc(userId)
          .update(updateData);
      
      if (kDebugMode) {
        print('✅ Firebase Firestore: Profil mis à jour avec succès');
        print('📝 Données mises à jour: $updateData');
      }
      
      // Récupérer l'utilisateur mis à jour
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;
        return UserModel.fromFirestore(data);
      }
      
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Firebase Error: Erreur lors de la mise à jour du profil: $e');
      }
      rethrow;
    }
  }
}
