import '../../../auth/domain/models/user_model.dart';

abstract class PediatreRepository {
  Stream<List<UserModel>> getPediatres();
  Future<UserModel?> getPediatreById(String pediatreId);
}
