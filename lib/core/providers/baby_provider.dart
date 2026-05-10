import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/baby/domain/models/baby_model.dart';
import '../../features/baby/domain/repositories/baby_repository.dart';
import '../../features/baby/data/repositories/baby_repository_impl.dart';
import 'auth_provider.dart';

final babyRepositoryProvider = Provider<BabyRepository>((ref) {
  return BabyRepositoryImpl();
});

final babiesProvider = StreamProvider<List<BabyModel>>((ref) {
  final babyRepository = ref.watch(babyRepositoryProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  if (currentUser != null) {
    try {
      return babyRepository.getBabiesByParentId(currentUser.id);
    } catch (e) {
      print('❌ Baby Provider Error: $e');
      return Stream.value([]);
    }
  }
  return Stream.value([]);
});

final selectedBabyProvider = StateProvider<BabyModel?>((ref) {
  return null;
});

final babiesByParentProvider = StreamProvider.family<List<BabyModel>, String>((ref, parentId) {
  final babyRepository = ref.watch(babyRepositoryProvider);
  
  try {
    return babyRepository.getBabiesByParentId(parentId);
  } catch (e) {
    print('❌ Baby Provider Error: $e');
    return Stream.value([]);
  }
});