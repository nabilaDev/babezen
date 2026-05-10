// import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/chat_message_model.dart';
import '../../domain/repositories/chatbot_repository.dart';
import '../../../../core/mocks/firebase_mocks.dart';

class ChatbotRepositoryImpl implements ChatbotRepository {
  // final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<ChatMessageModel>> getChatMessages(String userId) {
    // Mock implementation
    return Stream.value([]);
  }

  @override
  Future<void> addMessage({
    required String userId,
    required String content,
    required bool isUser,
  }) async {
    // Mock implementation
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<String> generateAIResponse(String userMessage) async {
    // Mock implementation
    await Future.delayed(const Duration(seconds: 1));
    return await MockOpenAIService.generateChatResponse(userMessage);
  }

  @override
  Future<void> clearChat(String userId) async {
    // Mock implementation
    await Future.delayed(const Duration(milliseconds: 300));
  }
}