import '../models/user_model.dart';

abstract class PediatreRepository {
  Future<UserModel?> registerPediatre({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String address,
    required String speciality,
    required String experience,
  });

  Future<UserModel?> loginPediatre({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<UserModel?> getCurrentUser();
  
  Future<UserModel?> updateProfile({
    required String userId,
    String? phone,
    String? address,
    String? speciality,
    String? experience,
  });
}
