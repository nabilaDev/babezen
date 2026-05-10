import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/language_provider.dart';
import 'quick_responses_widget.dart';
import 'compact_parent_info.dart';

class ConversationWidget extends ConsumerStatefulWidget {
  final String parentId;
  final String parentName;
  final String childName;
  
  const ConversationWidget({
    super.key,
    required this.parentId,
    required this.parentName,
    required this.childName,
  });

  @override
  ConsumerState<ConversationWidget> createState() => _ConversationWidgetState();
}

class _ConversationWidgetState extends ConsumerState<ConversationWidget> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _showQuickResponses = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    
    return Container(
      color: const Color(0xFFF8FAFC),
      child: Column(
        children: [
          // Informations du parent (panneau latéral)
          CompactParentInfo(
            parentId: widget.parentId,
            parentName: widget.parentName,
            childName: widget.childName,
            onScheduleAppointment: () {
              // TODO: Planifier un RDV
            },
            onViewProfile: () {
              // TODO: Voir le profil complet
            },
          ),
          
          // Zone de conversation
          Expanded(
            child: Container(
              color: Colors.white,
              child: Column(
                children: [
                  // Messages
                  Expanded(
                    child: _buildMessagesList(isArabic),
                  ),
                  
                  // Réponses rapides
                  if (_showQuickResponses) 
                    QuickResponsesWidget(
                      onResponseSelected: (response) {
                        _messageController.text = response;
                        setState(() {
                          _isTyping = true;
                          _showQuickResponses = false;
                        });
                      },
                    ),
                  
                  // Zone de saisie
                  _buildMessageInput(isArabic),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList(bool isArabic) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _getMessages().length,
      itemBuilder: (context, index) {
        final message = _getMessages()[index];
        return _buildMessageBubble(message, isArabic);
      },
    );
  }

  Widget _buildMessageBubble(MessageItem message, bool isArabic) {
    final isFromParent = message.isFromParent;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isFromParent ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (isFromParent) ...[
            // Avatar du parent
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF42A5F5).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  widget.parentName[0],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF42A5F5),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          
          // Bulle de message
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isFromParent 
                  ? const Color(0xFFF1F5F9)
                  : const Color(0xFF42A5F5),
                borderRadius: BorderRadius.circular(16).copyWith(
                  bottomLeft: isFromParent ? const Radius.circular(4) : const Radius.circular(16),
                  bottomRight: isFromParent ? const Radius.circular(16) : const Radius.circular(4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.content,
                    style: TextStyle(
                      fontSize: 14,
                      color: isFromParent ? const Color(0xFF1E293B) : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        message.time,
                        style: TextStyle(
                          fontSize: 11,
                          color: isFromParent ? Colors.grey[500] : Colors.white70,
                        ),
                      ),
                      if (!isFromParent) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.isRead ? Icons.done_all : Icons.done,
                          size: 12,
                          color: message.isRead ? Colors.white : Colors.white70,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          if (!isFromParent) ...[
            const SizedBox(width: 8),
            // Avatar du médecin
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.medical_services,
                size: 16,
                color: Color(0xFF10B981),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageInput(bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Row(
        children: [
          // Bouton pièce jointe
          IconButton(
            onPressed: () {
              _showAttachmentOptions(isArabic);
            },
            icon: const Icon(Icons.attach_file, color: Color(0xFF64748B)),
          ),
          
          // Zone de saisie
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: isArabic ? 'اكتب رسالتك...' : 'Tapez votre message...',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                maxLines: null,
                onChanged: (value) {
                  setState(() {
                    _isTyping = value.isNotEmpty;
                  });
                },
              ),
            ),
          ),
          
          const SizedBox(width: 8),
          
          // Bouton réponses rapides
          IconButton(
            onPressed: () {
              setState(() {
                _showQuickResponses = !_showQuickResponses;
              });
            },
            icon: Icon(
              _showQuickResponses ? Icons.close : Icons.smart_toy,
              color: _showQuickResponses ? const Color(0xFFEF4444) : const Color(0xFF64748B),
            ),
          ),
          
          // Bouton d'émojis
          IconButton(
            onPressed: () {
              _showEmojiPicker(isArabic);
            },
            icon: const Icon(Icons.emoji_emotions, color: Color(0xFF64748B)),
          ),
          
          // Bouton d'envoi
          Container(
            decoration: BoxDecoration(
              color: _isTyping ? const Color(0xFF42A5F5) : Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              onPressed: _isTyping ? _sendMessage : null,
              icon: const Icon(Icons.send, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  List<MessageItem> _getMessages() {
    return [
      MessageItem(
        content: 'Bonjour docteur, mon fils Ahmed a de la fièvre depuis hier soir. Il a 38.5°C et ne mange pas bien.',
        time: '10:30',
        isFromParent: true,
        isRead: true,
      ),
      MessageItem(
        content: 'Bonjour Mme. Fatima, merci pour votre message. Une fièvre de 38.5°C chez un enfant de 6 ans nécessite une attention particulière.',
        time: '10:35',
        isFromParent: false,
        isRead: true,
      ),
      MessageItem(
        content: 'Pouvez-vous me dire depuis combien de temps exactement il a cette fièvre ? Et a-t-il d\'autres symptômes comme de la toux ou des vomissements ?',
        time: '10:36',
        isFromParent: false,
        isRead: true,
      ),
      MessageItem(
        content: 'Il a commencé hier vers 20h. Il tousse un peu et se plaint de maux de tête. Il n\'a pas vomi.',
        time: '10:40',
        isFromParent: true,
        isRead: true,
      ),
      MessageItem(
        content: 'Merci pour ces précisions. Je vous recommande de :\n1. Lui donner du paracétamol (15mg/kg)\n2. Le faire boire régulièrement\n3. Surveiller sa température\n\nSi la fièvre persiste au-delà de 48h ou dépasse 39°C, contactez-moi immédiatement.',
        time: '10:42',
        isFromParent: false,
        isRead: true,
      ),
      MessageItem(
        content: 'D\'accord docteur, je vais suivre vos conseils. Puis-je avoir un RDV demain matin pour être sûr ?',
        time: '10:45',
        isFromParent: true,
        isRead: false,
      ),
    ];
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    
    // TODO: Envoyer le message
    _messageController.clear();
    setState(() {
      _isTyping = false;
    });
    
    // Scroll vers le bas
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _showAttachmentOptions(bool isArabic) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isArabic ? 'إضافة مرفق' : 'Ajouter une pièce jointe',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildAttachmentOption(
                    icon: Icons.photo,
                    label: isArabic ? 'صورة' : 'Photo',
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildAttachmentOption(
                    icon: Icons.description,
                    label: isArabic ? 'مستند' : 'Document',
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF42A5F5), size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEmojiPicker(bool isArabic) {
    // TODO: Implémenter le sélecteur d'émojis
  }
}

class MessageItem {
  final String content;
  final String time;
  final bool isFromParent;
  final bool isRead;

  MessageItem({
    required this.content,
    required this.time,
    required this.isFromParent,
    required this.isRead,
  });
}
