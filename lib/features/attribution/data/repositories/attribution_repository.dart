import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/attribution_model.dart';
import '../../../messages/data/repositories/message_repository_impl.dart';

abstract class AttributionRepository {
  // Côté maman
  Stream<List<AttributionModel>> getAttributionsByMaman(String mamanId);
  Stream<List<AttributionModel>> getAttributionsByBaby(String babyId);
  Future<AttributionModel?> getActiveAttributionByMaman(String mamanId);
  Future<AttributionModel?> getActiveAttributionByBaby(String babyId);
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
  });
  Future<void> cancelAttributionRequest(String attributionId);
  Future<void> deleteAttribution(String attributionId);
  
  // Côté pédiatre
  Stream<List<AttributionModel>> getAttributionsByPediatre(String pediatreId);
  Stream<List<AttributionModel>> getPendingAttributionsByPediatre(String pediatreId);
  Stream<List<AttributionModel>> getAcceptedAttributionsByPediatre(String pediatreId);
  Future<void> acceptAttribution(String attributionId);
  Future<void> rejectAttribution(String attributionId, {String? reason});
  
  // Utilitaires
  Future<bool> hasActiveAttribution(String mamanId);
  Future<bool> hasPendingAttributionForBaby(String babyId);
  Future<AttributionModel?> getAttributionById(String attributionId);
}

class AttributionRepositoryImpl implements AttributionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<AttributionModel>> getAttributionsByMaman(String mamanId) {
    try {
      if (kDebugMode) {
        print('🔍 Recherche des attributions pour maman: $mamanId');
      }
      return _firestore
          .collection('attributions')
          .where('mamanId', isEqualTo: mamanId)
          .snapshots()
          .map((snapshot) {
        if (kDebugMode) {
          print('📊 ${snapshot.docs.length} attributions trouvées pour maman $mamanId');
        }
        final attributions = snapshot.docs
            .map((doc) => AttributionModel.fromFirestore(doc.data(), doc.id))
            .toList();
        // Trier côté client pour éviter l'index
        attributions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return attributions;
      });
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting attributions by maman: $e');
      }
      return Stream.value([]);
    }
  }

  @override
  Future<AttributionModel?> getActiveAttributionByMaman(String mamanId) async {
    try {
      if (kDebugMode) {
        print('🔍 Recherche de l\'attribution active pour maman: $mamanId');
      }
      final snapshot = await _firestore
          .collection('attributions')
          .where('mamanId', isEqualTo: mamanId)
          .get();
      
      final acceptedAttributions = snapshot.docs
          .where((doc) => doc.data()['status'] == 'accepted')
          .toList();
      
      if (kDebugMode) {
        print('📊 ${snapshot.docs.length} attributions trouvées pour maman $mamanId');
        print('✅ ${acceptedAttributions.length} attributions acceptées');
      }
      
      if (acceptedAttributions.isNotEmpty) {
        return AttributionModel.fromFirestore(
          acceptedAttributions.first.data(), 
          acceptedAttributions.first.id
        );
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting active attribution by maman: $e');
      }
      return null;
    }
  }

  @override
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
    try {
      // Vérifier s'il n'y a pas déjà une demande en attente pour cet enfant
      final hasPending = await hasPendingAttributionForBaby(babyId);
      if (hasPending) {
        throw Exception('Une demande est déjà en attente pour cet enfant');
      }

      // Vérifier si cet enfant a déjà un pédiatre attribué
      final hasActive = await getActiveAttributionByBaby(babyId);
      if (hasActive != null) {
        throw Exception('Cet enfant a déjà un pédiatre attribué');
      }

      final attribution = AttributionModel(
        id: '', // Sera généré par Firestore
        mamanId: mamanId,
        mamanName: mamanName,
        mamanEmail: mamanEmail,
        babyId: babyId,
        babyName: babyName,
        pediatreId: pediatreId,
        pediatreName: pediatreName,
        pediatreEmail: pediatreEmail,
        status: AttributionStatus.pending,
        createdAt: DateTime.now(),
        message: message,
      );

      final docRef = await _firestore
          .collection('attributions')
          .add(attribution.toFirestore());
      
      if (kDebugMode) {
        print('✅ Attribution créée pour enfant $babyName avec ID: ${docRef.id}');
        print('📊 Données: ${attribution.toFirestore()}');
      }
      
      return docRef.id;
    } catch (e) {
      if (kDebugMode) {
        print('Error creating attribution request: $e');
      }
      rethrow;
    }
  }

  @override
  Future<void> cancelAttributionRequest(String attributionId) async {
    try {
      await _firestore
          .collection('attributions')
          .doc(attributionId)
          .delete();
    } catch (e) {
      if (kDebugMode) {
        print('Error canceling attribution request: $e');
      }
      rethrow;
    }
  }

  @override
  Future<void> deleteAttribution(String attributionId) async {
    try {
      if (kDebugMode) {
        print('🗑️ Suppression de l\'attribution: $attributionId');
      }
      
      await _firestore
          .collection('attributions')
          .doc(attributionId)
          .delete();
      
      if (kDebugMode) {
        print('✅ Attribution supprimée avec succès: $attributionId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error deleting attribution: $e');
      }
      rethrow;
    }
  }

  @override
  Stream<List<AttributionModel>> getAttributionsByPediatre(String pediatreId) {
    try {
      return _firestore
          .collection('attributions')
          .where('pediatreId', isEqualTo: pediatreId)
          .snapshots()
          .map((snapshot) {
        final attributions = snapshot.docs
            .map((doc) => AttributionModel.fromFirestore(doc.data(), doc.id))
            .toList();
        // Trier côté client pour éviter l'index
        attributions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return attributions;
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error getting attributions by pediatre: $e');
      }
      return Stream.value([]);
    }
  }

  @override
  Stream<List<AttributionModel>> getPendingAttributionsByPediatre(String pediatreId) {
    try {
      if (kDebugMode) {
        print('🔍 Recherche des demandes en attente pour pédiatre: $pediatreId');
      }
      return _firestore
          .collection('attributions')
          .where('pediatreId', isEqualTo: pediatreId)
          .snapshots()
          .map((snapshot) {
        if (kDebugMode) {
          print('📊 ${snapshot.docs.length} attributions trouvées pour pédiatre $pediatreId');
        }
        final attributions = snapshot.docs
            .where((doc) => doc.data()['status'] == 'pending')
            .map((doc) => AttributionModel.fromFirestore(doc.data(), doc.id))
            .toList();
        if (kDebugMode) {
          print('⏳ ${attributions.length} demandes en attente trouvées');
        }
        // Trier côté client pour éviter l'index
        attributions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return attributions;
      });
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting pending attributions by pediatre: $e');
      }
      return Stream.value([]);
    }
  }

  @override
  Stream<List<AttributionModel>> getAcceptedAttributionsByPediatre(String pediatreId) {
    try {
      return _firestore
          .collection('attributions')
          .where('pediatreId', isEqualTo: pediatreId)
          .snapshots()
          .map((snapshot) {
        final attributions = snapshot.docs
            .where((doc) => doc.data()['status'] == 'accepted')
            .map((doc) => AttributionModel.fromFirestore(doc.data(), doc.id))
            .toList();
        // Trier côté client pour éviter l'index
        attributions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return attributions;
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error getting accepted attributions by pediatre: $e');
      }
      return Stream.value([]);
    }
  }

  @override
  Future<void> acceptAttribution(String attributionId) async {
    try {
      if (kDebugMode) {
        print('✅ Acceptation de l\'attribution: $attributionId');
      }
      
      // Récupérer les données de l'attribution avant la mise à jour
      final attributionDoc = await _firestore
          .collection('attributions')
          .doc(attributionId)
          .get();
      
      if (!attributionDoc.exists) {
        throw Exception('Attribution not found');
      }
      
      final attributionData = attributionDoc.data()!;
      
      // Mettre à jour le statut de l'attribution
      await _firestore
          .collection('attributions')
          .doc(attributionId)
          .update({
        'status': 'accepted',
        'acceptedAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });
      
      // Créer automatiquement la conversation entre le pédiatre et le parent
      try {
        final messageRepository = MessageRepositoryImpl();
        final conversationId = await messageRepository.createConversation(
          attributionData['mamanId'] as String,
          attributionData['pediatreId'] as String,
          attributionData['babyId'] as String? ?? '',
        );
        
        if (kDebugMode) {
          print('💬 Conversation créée automatiquement: $conversationId');
        }
      } catch (e) {
        // Ne pas faire échouer l'acceptation si la création de conversation échoue
        if (kDebugMode) {
          print('⚠️ Erreur lors de la création de la conversation: $e');
        }
      }
      
      if (kDebugMode) {
        print('🎉 Attribution acceptée avec succès: $attributionId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error accepting attribution: $e');
      }
      rethrow;
    }
  }

  @override
  Future<void> rejectAttribution(String attributionId, {String? reason}) async {
    try {
      await _firestore
          .collection('attributions')
          .doc(attributionId)
          .update({
        'status': 'rejected',
        'rejectionReason': reason,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error rejecting attribution: $e');
      }
      rethrow;
    }
  }

  @override
  Future<bool> hasActiveAttribution(String mamanId) async {
    try {
      final snapshot = await _firestore
          .collection('attributions')
          .where('mamanId', isEqualTo: mamanId)
          .where('status', isEqualTo: 'accepted')
          .limit(1)
          .get();
      
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      if (kDebugMode) {
        print('Error checking active attribution: $e');
      }
      return false;
    }
  }

  @override
  Future<AttributionModel?> getAttributionById(String attributionId) async {
    try {
      final doc = await _firestore
          .collection('attributions')
          .doc(attributionId)
          .get();
      
      if (doc.exists) {
        return AttributionModel.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting attribution by ID: $e');
      }
      return null;
    }
  }

  @override
  Future<bool> hasPendingAttributionForBaby(String babyId) async {
    try {
      final snapshot = await _firestore
          .collection('attributions')
          .where('babyId', isEqualTo: babyId)
          .where('status', isEqualTo: 'pending')
          .limit(1)
          .get();
      
      if (kDebugMode) {
        print('🔍 Vérification demande en attente pour enfant $babyId: ${snapshot.docs.isNotEmpty}');
      }
      
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      if (kDebugMode) {
        print('Error checking pending attribution for baby: $e');
      }
      return false;
    }
  }

  @override
  Stream<List<AttributionModel>> getAttributionsByBaby(String babyId) {
    try {
      if (kDebugMode) {
        print('🔍 Recherche des attributions pour enfant: $babyId');
      }
      return _firestore
          .collection('attributions')
          .where('babyId', isEqualTo: babyId)
          .snapshots()
          .map((snapshot) {
        if (kDebugMode) {
          print('📊 ${snapshot.docs.length} attributions trouvées pour enfant $babyId');
        }
        final attributions = snapshot.docs
            .map((doc) => AttributionModel.fromFirestore(doc.data(), doc.id))
            .toList();
        // Trier côté client pour éviter l'index
        attributions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return attributions;
      });
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting attributions by baby: $e');
      }
      return Stream.value([]);
    }
  }

  @override
  Future<AttributionModel?> getActiveAttributionByBaby(String babyId) async {
    try {
      if (kDebugMode) {
        print('🔍 Recherche de l\'attribution active pour enfant: $babyId');
      }
      final snapshot = await _firestore
          .collection('attributions')
          .where('babyId', isEqualTo: babyId)
          .where('status', isEqualTo: 'accepted')
          .limit(1)
          .get();
      
      if (kDebugMode) {
        print('📊 Attribution active pour enfant $babyId: ${snapshot.docs.isNotEmpty}');
      }
      
      if (snapshot.docs.isNotEmpty) {
        return AttributionModel.fromFirestore(
          snapshot.docs.first.data(), 
          snapshot.docs.first.id
        );
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting active attribution by baby: $e');
      }
      return null;
    }
  }
}
