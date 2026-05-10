import 'package:flutter/material.dart';

class PediatreMessaging extends StatefulWidget {
  final bool isArabic;
  
  const PediatreMessaging({
    super.key,
    required this.isArabic,
  });

  @override
  State<PediatreMessaging> createState() => _PediatreMessagingState();
}

class _PediatreMessagingState extends State<PediatreMessaging> {
  final TextEditingController _messageController = TextEditingController();
  String _selectedRecipient = 'all';
  String _messageType = 'advice';

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avec options d'envoi
          _buildHeader(),
          
          const SizedBox(height: 20),
          
          // Liste des conversations
          _buildConversationsList(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.message,
                  color: Color(0xFF3B82F6),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.isArabic ? 'الرسائل والإشعارات' : 'Messages et Notifications',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Formulaire d'envoi de message
          _buildMessageForm(),
        ],
      ),
    );
  }

  Widget _buildMessageForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isArabic ? 'إرسال رسالة جماعية' : 'Envoyer un message groupé',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Sélecteurs
        Row(
          children: [
            Expanded(
              child: _buildRecipientSelector(),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildMessageTypeSelector(),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Zone de texte
        TextField(
          controller: _messageController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: widget.isArabic 
              ? 'اكتب رسالتك هنا...'
              : 'Tapez votre message ici...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Boutons d'action
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  _sendMessage();
                },
                icon: const Icon(Icons.send, size: 18),
                label: Text(widget.isArabic ? 'إرسال' : 'Envoyer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () {
                _showTemplates();
              },
              icon: const Icon(Icons.content_copy, size: 18),
              label: Text(widget.isArabic ? 'القوالب' : 'Modèles'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF3B82F6),
                side: const BorderSide(color: Color(0xFF3B82F6)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecipientSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isArabic ? 'المستقبل' : 'Destinataire',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedRecipient,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          items: [
            DropdownMenuItem(
              value: 'all',
              child: Text(widget.isArabic ? 'جميع الآباء' : 'Tous les parents'),
            ),
            DropdownMenuItem(
              value: 'ahmed_parent',
              child: Text(widget.isArabic ? 'والد أحمد' : 'Parent d\'Ahmed'),
            ),
            DropdownMenuItem(
              value: 'fatima_parent',
              child: Text(widget.isArabic ? 'والدة فاطمة' : 'Parent de Fatima'),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _selectedRecipient = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildMessageTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isArabic ? 'نوع الرسالة' : 'Type de message',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _messageType,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          items: [
            DropdownMenuItem(
              value: 'advice',
              child: Text(widget.isArabic ? 'نصيحة' : 'Conseil'),
            ),
            DropdownMenuItem(
              value: 'reminder',
              child: Text(widget.isArabic ? 'تذكير' : 'Rappel'),
            ),
            DropdownMenuItem(
              value: 'alert',
              child: Text(widget.isArabic ? 'تنبيه' : 'Alerte'),
            ),
            DropdownMenuItem(
              value: 'appointment',
              child: Text(widget.isArabic ? 'موعد' : 'Rendez-vous'),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _messageType = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildConversationsList() {
    // Données mockées pour la démonstration
    final conversations = [
      {
        'parentName': 'والدة أحمد',
        'parentAvatar': 'أ',
        'lastMessage': 'شكراً لك على النصيحة',
        'timestamp': 'منذ 2 ساعة',
        'unreadCount': 0,
        'isOnline': true,
      },
      {
        'parentName': 'والد فاطمة',
        'parentAvatar': 'ف',
        'lastMessage': 'هل يمكنني تغيير موعد الزيارة؟',
        'timestamp': 'منذ 4 ساعات',
        'unreadCount': 2,
        'isOnline': false,
      },
      {
        'parentName': 'والدة محمد',
        'parentAvatar': 'م',
        'lastMessage': 'طفلي لا يأكل جيداً',
        'timestamp': 'أمس',
        'unreadCount': 1,
        'isOnline': true,
      },
    ];

    return Column(
      children: conversations.map((conversation) => _buildConversationCard(conversation)).toList(),
    );
  }

  Widget _buildConversationCard(Map<String, dynamic> conversation) {
    final hasUnread = conversation['unreadCount'] > 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: hasUnread ? const Color(0xFF3B82F6).withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasUnread ? const Color(0xFF3B82F6).withOpacity(0.2) : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          // TODO: Ouvrir la conversation
        },
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            // Avatar avec indicateur en ligne
            Stack(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Center(
                    child: Text(
                      conversation['parentAvatar'],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3B82F6),
                      ),
                    ),
                  ),
                ),
                if (conversation['isOnline'])
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(width: 12),
            
            // Contenu de la conversation
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        conversation['parentName'],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w600,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        conversation['timestamp'],
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 4),
                  
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation['lastMessage'],
                          style: TextStyle(
                            fontSize: 14,
                            color: hasUnread ? const Color(0xFF1E293B) : Colors.grey[600],
                            fontWeight: hasUnread ? FontWeight.w500 : FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasUnread) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${conversation['unreadCount']}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            
            // Actions rapides
            Column(
              children: [
                IconButton(
                  onPressed: () {
                    // TODO: Marquer comme lu
                  },
                  icon: Icon(
                    hasUnread ? Icons.mark_email_read : Icons.mark_email_unread,
                    color: hasUnread ? const Color(0xFF3B82F6) : Colors.grey[400],
                    size: 20,
                  ),
                  tooltip: hasUnread 
                    ? (widget.isArabic ? 'تمييز كمقروء' : 'Marquer comme lu')
                    : (widget.isArabic ? 'تمييز كغير مقروء' : 'Marquer comme non lu'),
                ),
                IconButton(
                  onPressed: () {
                    // TODO: Répondre rapidement
                  },
                  icon: const Icon(
                    Icons.reply,
                    color: Color(0xFF10B981),
                    size: 20,
                  ),
                  tooltip: widget.isArabic ? 'رد سريع' : 'Réponse rapide',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isArabic ? 'يرجى كتابة رسالة' : 'Veuillez écrire un message',
          ),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
      return;
    }

    // TODO: Envoyer le message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isArabic ? 'تم إرسال الرسالة بنجاح' : 'Message envoyé avec succès',
        ),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
    
    _messageController.clear();
  }

  void _showTemplates() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          widget.isArabic ? 'قوالب الرسائل' : 'Modèles de messages',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTemplateItem(
                widget.isArabic ? 'تذكير بالزيارة' : 'Rappel de visite',
                widget.isArabic 
                  ? 'نذكركم بموعد الزيارة القادمة...'
                  : 'Nous vous rappelons votre prochain rendez-vous...',
              ),
              _buildTemplateItem(
                widget.isArabic ? 'نصيحة غذائية' : 'Conseil nutritionnel',
                widget.isArabic 
                  ? 'ننصحكم بإضافة المزيد من الخضار...'
                  : 'Nous vous conseillons d\'ajouter plus de légumes...',
              ),
              _buildTemplateItem(
                widget.isArabic ? 'تنبيه صحي' : 'Alerte santé',
                widget.isArabic 
                  ? 'يرجى مراجعة الطبيب في حالة...'
                  : 'Veuillez consulter un médecin en cas de...',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              widget.isArabic ? 'إغلاق' : 'Fermer',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateItem(String title, String content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: InkWell(
        onTap: () {
          _messageController.text = content;
          Navigator.pop(context);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              content,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
