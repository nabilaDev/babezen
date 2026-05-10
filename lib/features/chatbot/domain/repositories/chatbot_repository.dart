import '../models/chat_message_model.dart';

abstract class ChatbotRepository {
  Stream<List<ChatMessageModel>> getChatMessages(String userId);
  Future<void> addMessage({
    required String userId,
    required String content,
    required bool isUser,
  });
  Future<String> generateAIResponse(String userMessage);
  Future<void> clearChat(String userId);
}