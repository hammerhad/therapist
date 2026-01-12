import 'package:equatable/equatable.dart';

/// Message sender type
enum MessageSender {
  user,
  therapist,
  system,
}

/// Message entity representing a chat message
class MessageEntity extends Equatable {
  final int? id;
  final String content;
  final MessageSender sender;
  final DateTime createdAt;
  final double? warmth;
  final double? aggression;
  final bool isLoading;
  final bool hasError;

  const MessageEntity({
    this.id,
    required this.content,
    required this.sender,
    required this.createdAt,
    this.warmth,
    this.aggression,
    this.isLoading = false,
    this.hasError = false,
  });

  /// Check if message is from user
  bool get isFromUser => sender == MessageSender.user;

  /// Check if message is from therapist
  bool get isFromTherapist => sender == MessageSender.therapist;

  /// Formatted time for display
  String get formattedTime {
    final hour = createdAt.hour.toString().padLeft(2, '0');
    final minute = createdAt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  MessageEntity copyWith({
    int? id,
    String? content,
    MessageSender? sender,
    DateTime? createdAt,
    double? warmth,
    double? aggression,
    bool? isLoading,
    bool? hasError,
  }) {
    return MessageEntity(
      id: id ?? this.id,
      content: content ?? this.content,
      sender: sender ?? this.sender,
      createdAt: createdAt ?? this.createdAt,
      warmth: warmth ?? this.warmth,
      aggression: aggression ?? this.aggression,
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
    );
  }

  @override
  List<Object?> get props => [
        id,
        content,
        sender,
        createdAt,
        warmth,
        aggression,
        isLoading,
        hasError,
      ];
}

/// Chat session entity
class ChatSessionEntity extends Equatable {
  final int id;
  final int? therapistId;
  final String? therapistName;
  final String? therapistPhotoUrl;
  final DateTime createdAt;
  final DateTime? lastMessageAt;
  final String? lastMessage;
  final int messageCount;

  const ChatSessionEntity({
    required this.id,
    this.therapistId,
    this.therapistName,
    this.therapistPhotoUrl,
    required this.createdAt,
    this.lastMessageAt,
    this.lastMessage,
    required this.messageCount,
  });

  /// Preview of last message (truncated)
  String get lastMessagePreview {
    if (lastMessage == null) return 'No messages yet';
    if (lastMessage!.length > 50) {
      return '${lastMessage!.substring(0, 50)}...';
    }
    return lastMessage!;
  }

  ChatSessionEntity copyWith({
    int? id,
    int? therapistId,
    String? therapistName,
    String? therapistPhotoUrl,
    DateTime? createdAt,
    DateTime? lastMessageAt,
    String? lastMessage,
    int? messageCount,
  }) {
    return ChatSessionEntity(
      id: id ?? this.id,
      therapistId: therapistId ?? this.therapistId,
      therapistName: therapistName ?? this.therapistName,
      therapistPhotoUrl: therapistPhotoUrl ?? this.therapistPhotoUrl,
      createdAt: createdAt ?? this.createdAt,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastMessage: lastMessage ?? this.lastMessage,
      messageCount: messageCount ?? this.messageCount,
    );
  }

  @override
  List<Object?> get props => [
        id,
        therapistId,
        therapistName,
        therapistPhotoUrl,
        createdAt,
        lastMessageAt,
        lastMessage,
        messageCount,
      ];
}
