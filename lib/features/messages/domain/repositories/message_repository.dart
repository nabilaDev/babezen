import '../../domain/models/message_model.dart';

abstract class MessageRepository {
  Stream<List<MessageModel>> getMessages(String conversationId);
  Future<void> sendMessage(MessageModel message);
  Future<void> markMessageAsRead(String messageId);
  Future<void> markConversationAsRead(String conversationId, String userId);
  Stream<List<ConversationModel>> getConversations(String userId);
  Future<String> createConversation(String parentId, String pediatreId, String babyId);
  Future<void> updateMessageStatus(String messageId, MessageStatus status);
}