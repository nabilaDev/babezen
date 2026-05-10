import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:firebase_auth/firebase_auth.dart';

import '../../features/auth/domain/models/user_model.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl();
});

// Simple state management for mock authentication
final authStateProvider = StateProvider<bool>((ref) => false);

final currentUserProvider = StateProvider<UserModel?>((ref) => null);

// Provider to handle login
final authServiceProvider = Provider<AuthService>((ref) => AuthService(ref));

class AuthService {
  final Ref _ref;
  AuthService(this._ref);

  Future<void> signIn(String email, String password) async {
    // Simulate login delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Determine role based on email or context
    UserRole userRole = UserRole.maman; // Default
    
    if (email.contains('admin') || email.contains('admin@')) {
      userRole = UserRole.admin;
      print('🔐 Détection rôle ADMIN pour email: $email');
    } else if (email.contains('pediatre') || email.contains('doctor') || email.contains('medecin')) {
      userRole = UserRole.pediatre;
      print('🩺 Détection rôle PEDIATRE pour email: $email');
    } else {
      print('👩‍👧‍👦 Détection rôle MAMAN pour email: $email');
    }
    
    // Set user as logged in
    _ref.read(authStateProvider.notifier).state = true;
    _ref.read(currentUserProvider.notifier).state = UserModel(
      id: 'mock-user-id',
      email: email,
      name: userRole == UserRole.admin ? 'Administrateur' : 
            userRole == UserRole.pediatre ? 'Dr. Pédiatre' : 'Maman Test',
      role: userRole,
      createdAt: DateTime.now(),
    );
    
    print('✅ Utilisateur connecté avec rôle: ${userRole.name}');
  }

  Future<void> signOut() async {
    _ref.read(authStateProvider.notifier).state = false;
    _ref.read(currentUserProvider.notifier).state = null;
  }
}