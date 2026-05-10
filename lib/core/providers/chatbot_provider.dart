import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/chatbot/domain/models/chat_message_model.dart';
import '../../features/chatbot/domain/repositories/chatbot_repository.dart';
import '../../features/chatbot/data/repositories/chatbot_repository_impl.dart';
import 'auth_provider.dart';

final chatbotRepositoryProvider = Provider<ChatbotRepository>((ref) {
  return ChatbotRepositoryImpl();
});

final chatMessagesProvider = StreamProvider<List<ChatMessageModel>>((ref) {
  final chatbotRepository = ref.watch(chatbotRepositoryProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  if (currentUser != null) {
    return chatbotRepository.getChatMessages(currentUser.id);
  }
  return Stream.value([]);
});

final isGeneratingResponseProvider = StateProvider<bool>((ref) {
  return false;
});