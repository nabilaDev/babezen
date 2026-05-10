import '../models/baby_model.dart';

abstract class BabyRepository {
  Stream<List<BabyModel>> getBabiesByParentId(String parentId);
  Future<void> addBaby({
    required String parentId,
    required String name,
    required DateTime birthDate,
    required double weight,
    required List<String> allergies,
    required List<String> restrictions,
  });
  Future<void> updateBaby({
    required String babyId,
    required String name,
    required DateTime birthDate,
    required double weight,
    required List<String> allergies,
    required List<String> restrictions,
  });
  Future<void> deleteBaby(String babyId);
}