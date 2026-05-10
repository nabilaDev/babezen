import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String text;
  final DateTime timestamp;
  final MessageStatus status;
  final MessageType type;
  final String? attachmentUrl;
  final String? attachmentType;
  final String? replyToMessageId;
  final Map<String, dynamic>? metadata;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.timestamp,
    required this.status,
    required this.type,
    this.attachmentUrl,
    this.attachmentType,
    this.replyToMessageId,
    this.metadata,
  });

  factory MessageModel.fromFirestore(Map<String, dynamic> data) {
    return MessageModel(
      id: data['id'] ?? '',
      senderId: data['senderId'] ?? '',
      receiverId: data['receiverId'] ?? '',
      text: data['text'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: MessageStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => MessageStatus.sent,
      ),
      type: MessageType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => MessageType.text,
      ),
      attachmentUrl: data['attachmentUrl'],
      attachmentType: data['attachmentType'],
      replyToMessageId: data['replyToMessageId'],
      metadata: data['metadata'] != null ? Map<String, dynamic>.from(data['metadata']) : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'status': status.name,
      'type': type.name,
      'attachmentUrl': attachmentUrl,
      'attachmentType': attachmentType,
      'replyToMessageId': replyToMessageId,
      'metadata': metadata,
    };
  }

  MessageModel copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? text,
    DateTime? timestamp,
    MessageStatus? status,
    MessageType? type,
    String? attachmentUrl,
    String? attachmentType,
    String? replyToMessageId,
    Map<String, dynamic>? metadata,
  }) {
    return MessageModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      type: type ?? this.type,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      attachmentType: attachmentType ?? this.attachmentType,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      metadata: metadata ?? this.metadata,
    );
  }

  // Méthode pour formater l'heure
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inDays > 0) {
      return '${timestamp.day}/${timestamp.month}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}min';
    } else {
      return 'Maintenant';
    }
  }

  // Méthode pour vérifier si le message est récent (moins de 5 minutes)
  bool get isRecent => DateTime.now().difference(timestamp).inMinutes < 5;

  // Méthode pour vérifier si le message est du jour
  bool get isToday {
    final now = DateTime.now();
    return timestamp.year == now.year &&
           timestamp.month == now.month &&
           timestamp.day == now.day;
  }
}

enum MessageStatus {
  sent,
  delivered,
  read,
  failed,
}

enum MessageType {
  text,
  image,
  file,
  voice,
  video,
}

// Modèle pour une conversation
class ConversationModel {
  final String id;
  final String parentId;
  final String parentName;
  final String pediatreId;
  final String pediatreName;
  final String babyId;
  final String babyName;
  final MessageModel? lastMessage;
  final int unreadCount;
  final DateTime lastActivity;
  final bool isActive;

  const ConversationModel({
    required this.id,
    required this.parentId,
    required this.parentName,
    required this.pediatreId,
    required this.pediatreName,
    required this.babyId,
    required this.babyName,
    this.lastMessage,
    required this.unreadCount,
    required this.lastActivity,
    required this.isActive,
  });

  factory ConversationModel.fromFirestore(Map<String, dynamic> data) {
    return ConversationModel(
      id: data['id'] ?? '',
      parentId: data['parentId'] ?? '',
      parentName: data['parentName'] ?? '',
      pediatreId: data['pediatreId'] ?? '',
      pediatreName: data['pediatreName'] ?? '',
      babyId: data['babyId'] ?? '',
      babyName: data['babyName'] ?? '',
      lastMessage: data['lastMessage'] != null 
          ? MessageModel.fromFirestore(data['lastMessage'])
          : null,
      unreadCount: data['unreadCount'] ?? 0,
      lastActivity: (data['lastActivity'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'parentId': parentId,
      'parentName': parentName,
      'pediatreId': pediatreId,
      'pediatreName': pediatreName,
      'babyId': babyId,
      'babyName': babyName,
      'lastMessage': lastMessage?.toFirestore(),
      'unreadCount': unreadCount,
      'lastActivity': Timestamp.fromDate(lastActivity),
      'isActive': isActive,
    };
  }
}