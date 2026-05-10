import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/message_model.dart';
import '../../domain/repositories/message_repository.dart';

class MessageRepositoryImpl implements MessageRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<MessageModel>> getMessages(String conversationId) {
    try {
      return _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => MessageModel.fromFirestore({
                  'id': doc.id,
                  ...doc.data(),
                }))
            .toList();
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error getting messages: $e');
      }
      return Stream.value([]);
    }
  }

  @override
  Future<void> sendMessage(MessageModel message) async {
    try {
      // Créer l'ID de conversation basé sur les participants
      final conversationId = _getConversationId(message.senderId, message.receiverId);
      
      if (kDebugMode) {
        print('📤 Sending message - ConversationId: $conversationId, Sender: ${message.senderId}, Receiver: ${message.receiverId}');
      }
      
      // Vérifier que la conversation existe, sinon la créer
      final conversationDoc = await _firestore
          .collection('conversations')
          .doc(conversationId)
          .get();
      
      if (!conversationDoc.exists) {
        if (kDebugMode) {
          print('⚠️ Conversation does not exist, creating it...');
        }
        
        // Créer la conversation si elle n'existe pas
        // Récupérer les informations nécessaires
        final senderDoc = await _firestore.collection('users').doc(message.senderId).get();
        final receiverDoc = await _firestore.collection('users').doc(message.receiverId).get();
        
        if (!senderDoc.exists || !receiverDoc.exists) {
          throw Exception('Sender or receiver not found');
        }
        
        final senderData = senderDoc.data()!;
        final receiverData = receiverDoc.data()!;
        
        // Déterminer qui est le parent et qui est le pédiatre
        final isSenderParent = senderData['role'] == 'maman';
        final parentId = isSenderParent ? message.senderId : message.receiverId;
        final pediatreId = isSenderParent ? message.receiverId : message.senderId;
        
        // Essayer de récupérer le babyId depuis une attribution acceptée
        String babyId = '';
        String babyName = '';
        
        final attributionSnapshot = await _firestore
            .collection('attributions')
            .where('mamanId', isEqualTo: parentId)
            .where('pediatreId', isEqualTo: pediatreId)
            .where('status', isEqualTo: 'accepted')
            .limit(1)
            .get();
        
        if (attributionSnapshot.docs.isNotEmpty) {
          final attributionData = attributionSnapshot.docs.first.data();
          babyId = attributionData['babyId'] as String? ?? '';
          babyName = attributionData['babyName'] as String? ?? '';
        }
        
        // Créer la conversation
        await _firestore.collection('conversations').doc(conversationId).set({
          'id': conversationId,
          'parentId': parentId,
          'parentName': isSenderParent ? senderData['name'] ?? '' : receiverData['name'] ?? '',
          'pediatreId': pediatreId,
          'pediatreName': isSenderParent ? receiverData['name'] ?? '' : senderData['name'] ?? '',
          'babyId': babyId,
          'babyName': babyName,
          'participants': [message.senderId, message.receiverId],
          'unreadCount': 0,
          'lastActivity': Timestamp.fromDate(DateTime.now()),
          'isActive': true,
          'createdAt': Timestamp.fromDate(DateTime.now()),
        });
        
        if (kDebugMode) {
          print('✅ Conversation created: $conversationId');
        }
      }
      
      // Utiliser .doc().set() au lieu de .add() pour préserver l'ID du message
      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .doc(message.id)
          .set(message.toFirestore());

      if (kDebugMode) {
        print('✅ Message saved with ID: ${message.id}');
      }

      // Mettre à jour la conversation avec le dernier message
      await _updateConversation(conversationId, message);

      // Mettre à jour le statut du message directement
      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .doc(message.id)
          .update({
        'status': MessageStatus.delivered.name,
      });
      
      if (kDebugMode) {
        print('✅ Message status updated to delivered');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error sending message: $e');
      }
      rethrow;
    }
  }

  @override
  Future<void> markMessageAsRead(String messageId) async {
    try {
      // Trouver le message dans toutes les conversations
      final conversations = await _firestore.collection('conversations').get();
      
      for (final conversation in conversations.docs) {
        final messageDoc = await conversation.reference
            .collection('messages')
            .doc(messageId)
            .get();
        
        if (messageDoc.exists) {
          await messageDoc.reference.update({
            'status': MessageStatus.read.name,
            'readAt': Timestamp.fromDate(DateTime.now()),
          });
          break;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error marking message as read: $e');
      }
      rethrow;
    }
  }

  @override
  Future<void> markConversationAsRead(String conversationId, String userId) async {
    try {
      // Marquer tous les messages non lus comme lus
      final messages = await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .where('receiverId', isEqualTo: userId)
          .where('status', isEqualTo: MessageStatus.delivered.name)
          .get();

      final batch = _firestore.batch();
      for (final message in messages.docs) {
        batch.update(message.reference, {
          'status': MessageStatus.read.name,
          'readAt': Timestamp.fromDate(DateTime.now()),
        });
      }
      await batch.commit();

      // Mettre à jour le compteur de messages non lus dans la conversation
      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .update({
        'unreadCount': 0,
        'lastActivity': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error marking conversation as read: $e');
      }
      rethrow;
    }
  }

  @override
  Stream<List<ConversationModel>> getConversations(String userId) {
    try {
      return _firestore
          .collection('conversations')
          .where('participants', arrayContains: userId)
          .snapshots()
          .map((snapshot) {
        final conversations = snapshot.docs
            .map((doc) => ConversationModel.fromFirestore({
                  'id': doc.id,
                  ...doc.data(),
                }))
            .toList();
        
        // Trier côté client pour éviter l'index composite
        conversations.sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
        return conversations;
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error getting conversations: $e');
      }
      return Stream.value([]);
    }
  }

  @override
  Future<String> createConversation(String parentId, String pediatreId, String babyId) async {
    try {
      // Valider que les IDs ne sont pas vides
      if (parentId.isEmpty || pediatreId.isEmpty) {
        throw Exception('Parent ID and Pediatre ID must not be empty');
      }
      
      final conversationId = _getConversationId(parentId, pediatreId);
      
      // Vérifier si la conversation existe déjà
      final existingDoc = await _firestore
          .collection('conversations')
          .doc(conversationId)
          .get();

      if (existingDoc.exists) {
        return conversationId;
      }

      // Récupérer les informations des utilisateurs
      final parentDoc = await _firestore.collection('users').doc(parentId).get();
      final pediatreDoc = await _firestore.collection('users').doc(pediatreId).get();

      if (!parentDoc.exists || !pediatreDoc.exists) {
        throw Exception('Parent or pediatre not found');
      }

      final parentData = parentDoc.data()!;
      final pediatreData = pediatreDoc.data()!;

      // Récupérer les informations du bébé si babyId n'est pas vide
      String babyName = '';
      String finalBabyId = babyId;
      
      if (babyId.isNotEmpty) {
        final babyDoc = await _firestore.collection('babies').doc(babyId).get();
        if (babyDoc.exists) {
          final babyData = babyDoc.data()!;
          babyName = babyData['name'] ?? '';
        } else {
          // Si le bébé n'existe pas, essayer de récupérer le premier bébé du parent
          final babiesSnapshot = await _firestore
              .collection('babies')
              .where('parentId', isEqualTo: parentId)
              .limit(1)
              .get();
          
          if (babiesSnapshot.docs.isNotEmpty) {
            finalBabyId = babiesSnapshot.docs.first.id;
            final babyData = babiesSnapshot.docs.first.data();
            babyName = babyData['name'] ?? '';
          }
        }
      } else {
        // Si babyId est vide, essayer de récupérer le premier bébé du parent
        final babiesSnapshot = await _firestore
            .collection('babies')
            .where('parentId', isEqualTo: parentId)
            .limit(1)
            .get();
        
        if (babiesSnapshot.docs.isNotEmpty) {
          finalBabyId = babiesSnapshot.docs.first.id;
          final babyData = babiesSnapshot.docs.first.data();
          babyName = babyData['name'] ?? '';
        }
      }

      // Créer la conversation
      await _firestore.collection('conversations').doc(conversationId).set({
        'id': conversationId,
        'parentId': parentId,
        'parentName': parentData['name'] ?? '',
        'pediatreId': pediatreId,
        'pediatreName': pediatreData['name'] ?? '',
        'babyId': finalBabyId,
        'babyName': babyName,
        'participants': [parentId, pediatreId],
        'unreadCount': 0,
        'lastActivity': Timestamp.fromDate(DateTime.now()),
        'isActive': true,
        'createdAt': Timestamp.fromDate(DateTime.now()),
      });

      return conversationId;
    } catch (e) {
      if (kDebugMode) {
        print('Error creating conversation: $e');
      }
      rethrow;
    }
  }

  @override
  Future<void> updateMessageStatus(String messageId, MessageStatus status) async {
    try {
      // Trouver le message dans toutes les conversations
      final conversations = await _firestore.collection('conversations').get();
      
      for (final conversation in conversations.docs) {
        final messageDoc = await conversation.reference
            .collection('messages')
            .doc(messageId)
            .get();
        
        if (messageDoc.exists) {
          await messageDoc.reference.update({
            'status': status.name,
            'updatedAt': Timestamp.fromDate(DateTime.now()),
          });
          break;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating message status: $e');
      }
      rethrow;
    }
  }

  // Méthode privée pour générer un ID de conversation cohérent
  String _getConversationId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }

  // Méthode privée pour mettre à jour la conversation
  Future<void> _updateConversation(String conversationId, MessageModel message) async {
    try {
      await _firestore.collection('conversations').doc(conversationId).update({
        'lastMessage': message.toFirestore(),
        'lastActivity': Timestamp.fromDate(DateTime.now()),
        'unreadCount': FieldValue.increment(1),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error updating conversation: $e');
      }
    }
  }
}