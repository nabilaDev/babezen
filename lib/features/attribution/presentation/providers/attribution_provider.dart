import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/attribution_repository.dart';
import '../../domain/models/attribution_model.dart';

// Provider pour le repository
final attributionRepositoryProvider = Provider<AttributionRepository>((ref) {
  return AttributionRepositoryImpl();
});

// Provider pour les attributions d'une maman
final attributionsByMamanProvider = StreamProvider.family<List<AttributionModel>, String>((ref, mamanId) {
  final repository = ref.watch(attributionRepositoryProvider);
  return repository.getAttributionsByMaman(mamanId);
});

// Provider pour l'attribution active d'une maman (Stream pour mise à jour automatique)
final activeAttributionByMamanProvider = StreamProvider.family<AttributionModel?, String>((ref, mamanId) {
  final repository = ref.watch(attributionRepositoryProvider);
  return repository.getAttributionsByMaman(mamanId).map((attributions) {
    final acceptedAttributions = attributions.where((a) => a.isAccepted).toList();
    return acceptedAttributions.isNotEmpty ? acceptedAttributions.first : null;
  });
});

// Provider pour vérifier si une maman a une attribution active
final hasActiveAttributionProvider = FutureProvider.family<bool, String>((ref, mamanId) {
  final repository = ref.watch(attributionRepositoryProvider);
  return repository.hasActiveAttribution(mamanId);
});

// Provider pour les attributions d'un pédiatre
final attributionsByPediatreProvider = StreamProvider.family<List<AttributionModel>, String>((ref, pediatreId) {
  final repository = ref.watch(attributionRepositoryProvider);
  return repository.getAttributionsByPediatre(pediatreId);
});

// Provider pour les demandes en attente d'un pédiatre
final pendingAttributionsByPediatreProvider = StreamProvider.family<List<AttributionModel>, String>((ref, pediatreId) {
  final repository = ref.watch(attributionRepositoryProvider);
  return repository.getPendingAttributionsByPediatre(pediatreId);
});

// Provider pour les attributions acceptées d'un pédiatre
final acceptedAttributionsByPediatreProvider = StreamProvider.family<List<AttributionModel>, String>((ref, pediatreId) {
  final repository = ref.watch(attributionRepositoryProvider);
  return repository.getAcceptedAttributionsByPediatre(pediatreId);
});

// Provider pour une attribution spécifique
final attributionByIdProvider = FutureProvider.family<AttributionModel?, String>((ref, attributionId) {
  final repository = ref.watch(attributionRepositoryProvider);
  return repository.getAttributionById(attributionId);
});

// Provider pour les statistiques d'attribution d'un pédiatre
final attributionStatsByPediatreProvider = StreamProvider.family<Map<String, int>, String>((ref, pediatreId) {
  return ref.watch(attributionsByPediatreProvider(pediatreId)).when(
    data: (attributions) {
      final pending = attributions.where((a) => a.isPending).length;
      final accepted = attributions.where((a) => a.isAccepted).length;
      final rejected = attributions.where((a) => a.isRejected).length;
      
      return Stream.value({
        'total': attributions.length,
        'pending': pending,
        'accepted': accepted,
        'rejected': rejected,
      });
    },
    loading: () => Stream.value({
      'total': 0,
      'pending': 0,
      'accepted': 0,
      'rejected': 0,
    }),
    error: (_, __) => Stream.value({
      'total': 0,
      'pending': 0,
      'accepted': 0,
      'rejected': 0,
    }),
  );
});

// Provider pour les actions d'attribution
final attributionActionsProvider = Provider<AttributionActions>((ref) {
  final repository = ref.watch(attributionRepositoryProvider);
  return AttributionActions(repository);
});

class AttributionActions {
  final AttributionRepository _repository;

  AttributionActions(this._repository);

  // Côté maman
  Future<String> createAttributionRequest({
    required String mamanId,
    required String mamanName,
    required String mamanEmail,
    required String babyId,
    required String babyName,
    required String pediatreId,
    required String pediatreName,
    required String pediatreEmail,
    String? message,
  }) async {
    return await _repository.createAttributionRequest(
      mamanId: mamanId,
      mamanName: mamanName,
      mamanEmail: mamanEmail,
      babyId: babyId,
      babyName: babyName,
      pediatreId: pediatreId,
      pediatreName: pediatreName,
      pediatreEmail: pediatreEmail,
      message: message,
    );
  }

  Future<void> cancelAttributionRequest(String attributionId) async {
    await _repository.cancelAttributionRequest(attributionId);
  }

  Future<void> deleteAttribution(String attributionId) async {
    await _repository.deleteAttribution(attributionId);
  }

  // Côté pédiatre
  Future<void> acceptAttribution(String attributionId) async {
    await _repository.acceptAttribution(attributionId);
  }

  Future<void> rejectAttribution(String attributionId, {String? reason}) async {
    await _repository.rejectAttribution(attributionId, reason: reason);
  }
}
