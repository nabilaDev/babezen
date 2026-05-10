import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../data/repositories/pediatre_repository.dart';

// Provider pour le repository des pédiatres
final pediatreRepositoryProvider = Provider<PediatreRepository>((ref) {
  return PediatreRepositoryImpl();
});

// Provider pour la liste des pédiatres
final pediatresProvider = StreamProvider<List<UserModel>>((ref) {
  final repository = ref.watch(pediatreRepositoryProvider);
  return repository.getPediatres();
});

// Provider pour un pédiatre spécifique
final pediatreProvider = FutureProvider.family<UserModel?, String>((ref, id) {
  final repository = ref.watch(pediatreRepositoryProvider);
  return repository.getPediatreById(id);
});

// Provider pour la recherche de pédiatres
final searchPediatresProvider = FutureProvider.family<List<UserModel>, String>((ref, query) {
  final repository = ref.watch(pediatreRepositoryProvider);
  return repository.searchPediatres(query);
});
