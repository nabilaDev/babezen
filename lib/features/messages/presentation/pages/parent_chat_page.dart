import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import '../../../../core/providers/language_provider.dart';
import '../providers/message_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../domain/models/message_model.dart';
import '../../../../features/auth/domain/models/user_model.dart';

class ParentChatPage extends ConsumerStatefulWidget {
  final String pediatreId;
  final String pediatreName;
  final String? babyName;
  
  const ParentChatPage({
    super.key,
    required this.pediatreId,
    required this.pediatreName,
    this.babyName,
  });

  @override
  ConsumerState<ParentChatPage> createState() => _ParentChatPageState();
}

class _ParentChatPageState extends ConsumerState<ParentChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  List<MessageModel> _messages = [];

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadMessages() {
    // Charger les messages mockés pour ce pédiatre
    final mockMessages = [
      MessageModel(
        id: 'msg1',
        senderId: 'user1',
        receiverId: widget.pediatreId,
        text: 'Bonjour Dr. Sarah, mon bébé a 6 mois et je me demande s\'il peut commencer les légumes verts ?',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        status: MessageStatus.read,
        type: MessageType.text,
      ),
      MessageModel(
        id: 'msg2',
        senderId: widget.pediatreId,
        receiverId: 'user1',
        text: 'Bonjour ! Oui, à 6 mois c\'est le bon moment pour introduire les légumes verts. Commencez par les carottes et les haricots verts, bien cuits et mixés.',
        timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
        status: MessageStatus.read,
        type: MessageType.text,
      ),
      MessageModel(
        id: 'msg3',
        senderId: 'user1',
        receiverId: widget.pediatreId,
        text: 'Merci ! Et pour les quantités, combien de cuillères à soupe par repas ?',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        status: MessageStatus.read,
        type: MessageType.text,
      ),
      MessageModel(
        id: 'msg4',
        senderId: widget.pediatreId,
        receiverId: 'user1',
        text: 'Commencez par 2-3 cuillères à soupe, une fois par jour. Augmentez progressivement selon l\'appétit de votre bébé.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
        status: MessageStatus.read,
        type: MessageType.text,
      ),
    ];
    
    setState(() {
      _messages = mockMessages;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    final messages = ref.watch(messagesProvider(widget.pediatreId));
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.medical_services,
                color: Color(0xFF3B82F6),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.pediatreName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    widget.babyName != null 
                      ? '${isArabic ? 'طبيب أطفال' : 'Pédiatre'} - ${widget.babyName}'
                      : isArabic ? 'طبيب أطفال' : 'Pédiatre',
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
          IconButton(
            icon: const Icon(Icons.videocam, color: Color(0xFF3B82F6)),
            onPressed: () {
              // TODO: Implémenter l'appel vidéo
            },
          ),
          IconButton(
            icon: const Icon(Icons.phone, color: Color(0xFF10B981)),
            onPressed: () {
              // TODO: Implémenter l'appel téléphonique
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Zone de messages
          Expanded(
            child: _messages.isEmpty 
              ? _buildEmptyState(isArabic)
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    final isFromCurrentUser = message.senderId == 'user1';
                    return _buildMessageBubble(message, isFromCurrentUser, isArabic);
                  },
                ),
          ),
          
          // Zone de saisie
          _buildMessageInput(isArabic),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(MessageModel message, bool isFromCurrentUser, bool isArabic) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isFromCurrentUser 
          ? MainAxisAlignment.end 
          : MainAxisAlignment.start,
        children: [
          if (!isFromCurrentUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.medical_services,
                color: Color(0xFF3B82F6),
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isFromCurrentUser 
                  ? const Color(0xFF3B82F6)
                  : Colors.white,
                borderRadius: BorderRadius.circular(20).copyWith(
                  bottomLeft: isFromCurrentUser 
                    ? const Radius.circular(20)
                    : const Radius.circular(4),
                  bottomRight: isFromCurrentUser 
                    ? const Radius.circular(4)
                    : const Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 16,
                      color: isFromCurrentUser 
                        ? Colors.white
                        : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(message.timestamp),
                        style: TextStyle(
                          fontSize: 12,
                          color: isFromCurrentUser 
                            ? Colors.white.withOpacity(0.7)
                            : Colors.grey[500],
                        ),
                      ),
                      if (isFromCurrentUser) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.status == MessageStatus.read 
                            ? Icons.done_all
                            : Icons.done,
                          size: 16,
                          color: message.status == MessageStatus.read 
                            ? Colors.blue[300]
                            : Colors.white.withOpacity(0.7),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isFromCurrentUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.person,
                color: Color(0xFF10B981),
                size: 16,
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Bouton d'attachement
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              icon: const Icon(Icons.attach_file, color: Color(0xFF3B82F6)),
              onPressed: _pickFile,
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Champ de saisie
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                ),
              ),
              child: TextField(
                controller: _messageController,
                onChanged: (value) {
                  setState(() {
                    _isTyping = value.isNotEmpty;
                  });
                },
                decoration: InputDecoration(
                  hintText: isArabic 
                    ? 'اكتب رسالتك...'
                    : 'Tapez votre message...',
                  hintStyle: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 16,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                maxLines: null,
                textInputAction: TextInputAction.send,
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    _sendMessage(value.trim());
                  }
                },
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Bouton d'envoi
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _isTyping 
                ? const Color(0xFF3B82F6)
                : Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              icon: Icon(
                Icons.send,
                color: _isTyping ? Colors.white : Colors.grey[600],
              ),
              onPressed: _isTyping 
                ? () {
                    if (_messageController.text.trim().isNotEmpty) {
                      _sendMessage(_messageController.text.trim());
                    }
                  }
                : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isArabic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                size: 64,
                color: Color(0xFF3B82F6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isArabic 
                ? 'ابدأ المحادثة'
                : 'Commencez la conversation',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isArabic 
                ? 'أرسل رسالة إلى ${widget.pediatreName}'
                : 'Envoyez un message à ${widget.pediatreName}',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(bool isArabic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Color(0xFFEF4444),
            ),
            const SizedBox(height: 24),
            Text(
              isArabic 
                ? 'خطأ في التحميل'
                : 'Erreur de chargement',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isArabic 
                ? 'تعذر تحميل الرسائل'
                : 'Impossible de charger les messages',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage(String content) {
    if (content.trim().isEmpty) return;
    
    // Créer un nouveau message
    final newMessage = MessageModel(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'user1',
      receiverId: widget.pediatreId,
      text: content,
      timestamp: DateTime.now(),
      status: MessageStatus.sent,
      type: MessageType.text,
    );
    
    // Ajouter le message à la liste
    setState(() {
      _messages.add(newMessage);
      _isTyping = false;
    });
    
    _messageController.clear();
    
    // Scroll vers le bas
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
    
    // Simuler une réponse du pédiatre après 2 secondes
    _simulatePediatreResponse(content);
  }
  
  Future<void> _pickFile() async {
    try {
      // Vérifier si la plateforme supporte file_picker
      if (Platform.isLinux || Platform.isMacOS || Platform.isWindows) {
        _showErrorSnackBar('La sélection de fichiers n\'est pas encore supportée sur cette plateforme');
        return;
      }
      
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx', 'txt'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        
        // Afficher un message de confirmation
        _showFileUploadDialog(file);
        
        // Simuler l'upload et envoyer le fichier
        await _uploadFile(file);
      }
    } catch (e) {
      _showErrorSnackBar('Erreur lors de la sélection du fichier: $e');
    }
  }
  
  void _showFileUploadDialog(PlatformFile file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fichier sélectionné'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getFileIcon(file.extension ?? ''),
              size: 48,
              color: const Color(0xFF3B82F6),
            ),
            const SizedBox(height: 16),
            Text(
              file.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(file.size / 1024).toStringAsFixed(1)} KB',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _sendFileMessage(file);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
            ),
            child: const Text(
              'Envoyer',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
  
  IconData _getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'txt':
        return Icons.text_snippet;
      default:
        return Icons.attach_file;
    }
  }
  
  Future<void> _uploadFile(PlatformFile file) async {
    // Simuler l'upload avec un délai
    await Future.delayed(const Duration(seconds: 1));
    
    // Créer un message avec le fichier
    final fileMessage = MessageModel(
      id: 'file_${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'user1',
      receiverId: widget.pediatreId,
      text: '📎 Fichier envoyé: ${file.name}',
      timestamp: DateTime.now(),
      status: MessageStatus.sent,
      type: MessageType.file,
    );
    
    setState(() {
      _messages.add(fileMessage);
    });
    
    _showSuccessSnackBar('Fichier envoyé avec succès !');
    
    // Scroll vers le bas
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
  
  void _sendFileMessage(PlatformFile file) {
    // Créer un message avec le fichier
    final fileMessage = MessageModel(
      id: 'file_${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'user1',
      receiverId: widget.pediatreId,
      text: '📎 Fichier: ${file.name} (${(file.size / 1024).toStringAsFixed(1)} KB)',
      timestamp: DateTime.now(),
      status: MessageStatus.sent,
      type: MessageType.file,
    );
    
    setState(() {
      _messages.add(fileMessage);
    });
    
    _showSuccessSnackBar('Fichier envoyé !');
    
    // Scroll vers le bas
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
  
  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF10B981),
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFEF4444),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _simulatePediatreResponse(String userMessage) {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        String response = '';
        
        // Réponses simulées basées sur le contenu du message
        if (userMessage.toLowerCase().contains('légumes') || userMessage.toLowerCase().contains('vegetables')) {
          response = 'Les légumes sont excellents pour votre bébé ! Continuez à les introduire progressivement.';
        } else if (userMessage.toLowerCase().contains('quantité') || userMessage.toLowerCase().contains('combien')) {
          response = 'Commencez par de petites quantités et augmentez selon l\'appétit de votre bébé.';
        } else if (userMessage.toLowerCase().contains('refuse') || userMessage.toLowerCase().contains('ne mange pas')) {
          response = 'C\'est normal que les bébés refusent parfois certains aliments. Persistez avec patience et essayez différentes textures.';
        } else {
          response = 'Merci pour votre question. Je vous conseille de continuer à suivre les recommandations nutritionnelles adaptées à l\'âge de votre bébé.';
        }
        
        final pediatreResponse = MessageModel(
          id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
          senderId: widget.pediatreId,
          receiverId: 'user1',
          text: response,
          timestamp: DateTime.now(),
          status: MessageStatus.read,
          type: MessageType.text,
        );
        
        setState(() {
          _messages.add(pediatreResponse);
        });
        
        // Scroll vers le bas après la réponse
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    });
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}j';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}min';
    } else {
      return 'Maintenant';
    }
  }
}
