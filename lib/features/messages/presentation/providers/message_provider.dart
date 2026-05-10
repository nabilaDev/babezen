import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/message_repository.dart';
import '../../data/repositories/message_repository_impl.dart';
import '../../domain/models/message_model.dart';

// Provider pour le repository
final messageRepositoryProvider = Provider<MessageRepository>((ref) {
  return MessageRepositoryImpl();
});

// Provider pour les messages d'une conversation
final messagesProvider = StreamProvider.family<List<MessageModel>, String>((ref, conversationId) {
  final repository = ref.watch(messageRepositoryProvider);
  return repository.getMessages(conversationId);
});

// Provider pour les conversations d'un utilisateur
final conversationsProvider = StreamProvider.family<List<ConversationModel>, String>((ref, userId) {
  final repository = ref.watch(messageRepositoryProvider);
  return repository.getConversations(userId);
});

// Provider pour créer une conversation
final createConversationProvider = FutureProvider.family<String, CreateConversationParams>((ref, params) {
  final repository = ref.watch(messageRepositoryProvider);
  return repository.createConversation(params.parentId, params.pediatreId, params.babyId);
});

// Provider pour envoyer un message
final sendMessageProvider = FutureProvider.family<void, MessageModel>((ref, message) {
  final repository = ref.watch(messageRepositoryProvider);
  return repository.sendMessage(message);
});

// Provider pour marquer une conversation comme lue
final markConversationAsReadProvider = FutureProvider.family<void, MarkAsReadParams>((ref, params) {
  final repository = ref.watch(messageRepositoryProvider);
  return repository.markConversationAsRead(params.conversationId, params.userId);
});

// Provider pour les statistiques des messages
final messageStatsProvider = StreamProvider.family<Map<String, int>, String>((ref, userId) {
  return ref.watch(conversationsProvider(userId)).when(
    data: (conversations) {
      final totalConversations = conversations.length;
      final unreadConversations = conversations.where((c) => c.unreadCount > 0).length;
      final totalUnreadMessages = conversations.fold(0, (sum, c) => sum + c.unreadCount);
      final activeConversations = conversations.where((c) => c.isActive).length;

      return Stream.value({
        'totalConversations': totalConversations,
        'unreadConversations': unreadConversations,
        'totalUnreadMessages': totalUnreadMessages,
        'activeConversations': activeConversations,
      });
    },
    loading: () => Stream.value({
      'totalConversations': 0,
      'unreadConversations': 0,
      'totalUnreadMessages': 0,
      'activeConversations': 0,
    }),
    error: (_, __) => Stream.value({
      'totalConversations': 0,
      'unreadConversations': 0,
      'totalUnreadMessages': 0,
      'activeConversations': 0,
    }),
  );
});

// Classes pour les paramètres
class CreateConversationParams {
  final String parentId;
  final String pediatreId;
  final String babyId;

  CreateConversationParams({
    required this.parentId,
    required this.pediatreId,
    required this.babyId,
  });
}

class MarkAsReadParams {
  final String conversationId;
  final String userId;

  MarkAsReadParams({
    required this.conversationId,
    required this.userId,
  });
}
