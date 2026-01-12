import '../../domain/entities/message_entity.dart';

/// Message model for API serialization
class MessageModel extends MessageEntity {
  const MessageModel({
    super.id,
    required super.content,
    required super.sender,
    required super.createdAt,
    super.warmth,
    super.aggression,
    super.isLoading,
    super.hasError,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as int?,
      content: json['content'] as String? ?? json['message'] as String? ?? '',
      sender: _parseSender(json['sender'] as String?),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      warmth: (json['warmth'] as num?)?.toDouble(),
      aggression: (json['aggr'] as num?)?.toDouble() ??
          (json['aggression'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'sender': _senderToString(sender),
      'created_at': createdAt.toIso8601String(),
      'warmth': warmth,
      'aggr': aggression,
    };
  }

  static MessageSender _parseSender(String? sender) {
    switch (sender?.toLowerCase()) {
      case 'user':
        return MessageSender.user;
      case 'therapist':
      case 'assistant':
      case 'bot':
        return MessageSender.therapist;
      case 'system':
        return MessageSender.system;
      default:
        return MessageSender.user;
    }
  }

  static String _senderToString(MessageSender sender) {
    switch (sender) {
      case MessageSender.user:
        return 'user';
      case MessageSender.therapist:
        return 'therapist';
      case MessageSender.system:
        return 'system';
    }
  }

  factory MessageModel.fromEntity(MessageEntity entity) {
    return MessageModel(
      id: entity.id,
      content: entity.content,
      sender: entity.sender,
      createdAt: entity.createdAt,
      warmth: entity.warmth,
      aggression: entity.aggression,
      isLoading: entity.isLoading,
      hasError: entity.hasError,
    );
  }
}

/// Chat session model for API serialization
class ChatSessionModel extends ChatSessionEntity {
  const ChatSessionModel({
    required super.id,
    super.therapistId,
    super.therapistName,
    super.therapistPhotoUrl,
    required super.createdAt,
    super.lastMessageAt,
    super.lastMessage,
    required super.messageCount,
  });

  factory ChatSessionModel.fromJson(Map<String, dynamic> json) {
    return ChatSessionModel(
      id: json['id'] as int,
      therapistId: json['therapist_id'] as int?,
      therapistName: json['therapist_name'] as String? ??
          json['therapist']?['name'] as String?,
      therapistPhotoUrl: json['therapist_photo_url'] as String? ??
          json['therapist']?['photo_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.parse(json['last_message_at'] as String)
          : null,
      lastMessage: json['last_message'] as String?,
      messageCount: json['message_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'therapist_id': therapistId,
      'therapist_name': therapistName,
      'therapist_photo_url': therapistPhotoUrl,
      'created_at': createdAt.toIso8601String(),
      'last_message_at': lastMessageAt?.toIso8601String(),
      'last_message': lastMessage,
      'message_count': messageCount,
    };
  }

  factory ChatSessionModel.fromEntity(ChatSessionEntity entity) {
    return ChatSessionModel(
      id: entity.id,
      therapistId: entity.therapistId,
      therapistName: entity.therapistName,
      therapistPhotoUrl: entity.therapistPhotoUrl,
      createdAt: entity.createdAt,
      lastMessageAt: entity.lastMessageAt,
      lastMessage: entity.lastMessage,
      messageCount: entity.messageCount,
    );
  }
}
