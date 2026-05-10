import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../domain/models/message_model.dart';
import '../providers/message_provider.dart';
import '../widgets/chat_widget.dart';

class ConversationPage extends ConsumerStatefulWidget {
  final String conversationId;
  final String? pediatreName;
  final String? babyName;

  const ConversationPage({
    super.key,
    required this.conversationId,
    this.pediatreName,
    this.babyName,
  });

  @override
  ConsumerState<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends ConsumerState<ConversationPage> {
  String? _pediatreName;
  String? _babyName;

  @override
  void initState() {
    super.initState();
    _pediatreName = widget.pediatreName;
    _babyName = widget.babyName;
    _loadConversationInfo();
  }

  Future<void> _loadConversationInfo() async {
    // Si les noms ne sont pas fournis, on peut les récupérer depuis la base de données
    // Pour l'instant, on utilise des valeurs par défaut
    if (_pediatreName == null) {
      _pediatreName = 'Dr. Pédiatre';
    }
    if (_babyName == null) {
      _babyName = 'Bébé';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    final currentUser = ref.watch(currentUserProvider);
    
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
        ),
        title: Text(
          isArabic ? 'المحادثة' : 'Conversation',
          style: const TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Implémenter les options de conversation
            },
            icon: const Icon(Icons.more_vert, color: Color(0xFF1E293B)),
          ),
        ],
      ),
      body: ChatWidget(
        conversationId: widget.conversationId,
        pediatreName: _pediatreName ?? 'Dr. Pédiatre',
        babyName: _babyName ?? 'Bébé',
      ),
    );
  }
}
