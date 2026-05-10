import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/widgets/custom_button.dart';
import '../widgets/quick_responses_widget.dart';
import '../widgets/compact_parent_info.dart';
import 'parent_profile_page.dart';
import '../../../messages/presentation/providers/message_provider.dart';
import '../../../messages/domain/models/message_model.dart';
import '../../../messages/data/repositories/message_repository_impl.dart';

class ConversationPage extends ConsumerStatefulWidget {
  final String parentId;
  final String parentName;
  final String childName;
  final bool isFromDashboard;
  
  const ConversationPage({
    super.key,
    required this.parentId,
    required this.parentName,
    required this.childName,
    this.isFromDashboard = false,
  });

  @override
  ConsumerState<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends ConsumerState<ConversationPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _showQuickResponses = false;
  bool _isSending = false;
  
  // Obtenir l'ID de conversation
  String _getConversationId() {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return '';
    
    final sortedIds = [widget.parentId, currentUser.id]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    
    if (widget.isFromDashboard) {
      // Si appelée depuis le dashboard, pas de Scaffold
      return _buildConversationContent(isArabic);
    }
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
        ),
        title: Row(
          children: [
            // Avatar du parent
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF42A5F5).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  widget.parentName[0],
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF42A5F5),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.parentName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    '(${widget.childName})',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Statut en ligne
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF10B981),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isArabic ? 'متصل' : 'En ligne',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          
          // Menu d'actions
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF64748B)),
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  _showParentProfile();
                  break;
                case 'appointment':
                  _scheduleAppointment();
                  break;
                case 'archive':
                  _archiveConversation();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.person, size: 18),
                    const SizedBox(width: 8),
                    Text(isArabic ? 'الملف الشخصي' : 'Profil parent'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'appointment',
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 18),
                    const SizedBox(width: 8),
                    Text(isArabic ? 'حجز موعد' : 'Planifier RDV'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'archive',
                child: Row(
                  children: [
                    const Icon(Icons.archive, size: 18),
                    const SizedBox(width: 8),
                    Text(isArabic ? 'أرشفة' : 'Archiver'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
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
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ParentProfilePage(
                    parentId: widget.parentId,
                    parentName: widget.parentName,
                    childName: widget.childName,
                  ),
                ),
              );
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
    final currentUser = ref.watch(currentUserProvider);
    if (currentUser == null) {
      return const Center(child: CircularProgressIndicator());
    }
    
    final conversationId = _getConversationId();
    if (conversationId.isEmpty) {
      return Center(
        child: Text(
          isArabic ? 'خطأ في تحميل المحادثة' : 'Erreur de chargement de la conversation',
        ),
      );
    }
    
    final messagesAsync = ref.watch(messagesProvider(conversationId));
    
    return messagesAsync.when(
      data: (messages) {
        if (messages.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  isArabic ? 'لا توجد رسائل' : 'Aucun message',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isArabic 
                    ? 'ابدأ المحادثة'
                    : 'Commencez la conversation',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }
        
        // Scroll vers le bas après le chargement
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
        
        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            final isFromParent = message.senderId == widget.parentId;
            return _buildMessageBubbleFromModel(message, isFromParent, isArabic);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text(
          isArabic 
            ? 'خطأ في تحميل الرسائل: $error'
            : 'Erreur de chargement: $error',
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildMessageBubbleFromModel(MessageModel message, bool isFromParent, bool isArabic) {
    final timeStr = _formatTime(message.timestamp);
    final isRead = message.status == MessageStatus.read;
    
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
                  widget.parentName.isNotEmpty ? widget.parentName[0].toUpperCase() : 'P',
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
                    message.text,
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
                        timeStr,
                        style: TextStyle(
                          fontSize: 11,
                          color: isFromParent ? Colors.grey[500] : Colors.white70,
                        ),
                      ),
                      if (!isFromParent) ...[
                        const SizedBox(width: 4),
                        Icon(
                          isRead ? Icons.done_all : Icons.done,
                          size: 12,
                          color: isRead ? Colors.white : Colors.white70,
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
  
  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inDays == 0) {
      // Aujourd'hui - afficher l'heure
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Hier';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}j';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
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
                onChanged: (value) {
                  setState(() {
                    _isTyping = value.trim().isNotEmpty;
                  });
                },
                decoration: InputDecoration(
                  hintText: isArabic ? 'اكتب رسالتك...' : 'Tapez votre message...',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                maxLines: null,
                textInputAction: TextInputAction.send,
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty && !_isSending) {
                    _sendMessage();
                  }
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
              color: (_isTyping && !_isSending) ? const Color(0xFF42A5F5) : Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              onPressed: (_isTyping && !_isSending) ? _sendMessage : null,
              icon: _isSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.send, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;
    
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      if (kDebugMode) {
        print('❌ Current user is null');
      }
      return;
    }
    
    final conversationId = _getConversationId();
    if (conversationId.isEmpty) {
      if (kDebugMode) {
        print('❌ ConversationId is empty');
      }
      return;
    }
    
    if (kDebugMode) {
      print('📤 Sending message - ConversationId: $conversationId, Sender: ${currentUser.id}, Parent: ${widget.parentId}');
    }
    
    setState(() {
      _isSending = true;
      _isTyping = false;
    });
    
    try {
      // Déterminer le receiverId
      // Le receiverId est toujours l'autre participant (pas le sender)
      final receiverId = currentUser.id == widget.parentId 
          ? conversationId.split('_').first == widget.parentId
              ? conversationId.split('_').last
              : conversationId.split('_').first
          : widget.parentId;
      
      if (kDebugMode) {
        print('📤 Message details - Sender: ${currentUser.id}, Receiver: $receiverId, Text: $text');
      }
      
      final message = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        senderId: currentUser.id,
        receiverId: receiverId,
        text: text,
        timestamp: DateTime.now(),
        status: MessageStatus.sent,
        type: MessageType.text,
      );
      
      // Envoyer le message via le provider
      await ref.read(sendMessageProvider(message).future);
      
      if (kDebugMode) {
        print('✅ Message sent successfully');
      }
      
      _messageController.clear();
      
      // Scroll vers le bas
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error sending message: $e');
      }
      if (mounted) {
        final isArabic = ref.read(languageProvider) == 'ar';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic 
                ? 'خطأ في إرسال الرسالة: $e'
                : 'Erreur lors de l\'envoi: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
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

  void _showParentProfile() {
    // TODO: Afficher le profil du parent
  }

  void _scheduleAppointment() {
    // TODO: Planifier un RDV
  }

  void _archiveConversation() {
    // TODO: Archiver la conversation
  }

  Widget _buildConversationContent(bool isArabic) {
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
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ParentProfilePage(
                    parentId: widget.parentId,
                    parentName: widget.parentName,
                    childName: widget.childName,
                  ),
                ),
              );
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
