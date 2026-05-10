import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/pediatre/domain/repositories/pediatre_repository.dart';
import '../../features/pediatre/data/repositories/pediatre_repository_impl.dart';
import '../../features/auth/domain/models/user_model.dart';

final pediatreRepositoryProvider = Provider<PediatreRepository>((ref) {
  return PediatreRepositoryImpl();
});

final pediatresProvider = StreamProvider<List<UserModel>>((ref) {
  final pediatreRepository = ref.watch(pediatreRepositoryProvider);
  
  try {
    return pediatreRepository.getPediatres();
  } catch (e) {
    print('❌ Pediatre Provider Error: $e');
    return Stream.value([]);
  }
});

final pediatreByIdProvider = FutureProvider.family<UserModel?, String>((ref, pediatreId) {
  final pediatreRepository = ref.watch(pediatreRepositoryProvider);
  
  try {
    return pediatreRepository.getPediatreById(pediatreId);
  } catch (e) {
    print('❌ Pediatre Provider Error: $e');
    return Future.value(null);
  }
});
