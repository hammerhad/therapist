import '../../domain/entities/chat_entity.dart';
import '../../domain/entities/message_entity.dart';
import 'message_model.dart';
import 'therapist_model.dart';

/// Chat response model for API serialization
class ChatModel extends ChatEntity {
  const ChatModel({
    super.therapist,
    required super.messages,
    super.session,
    required super.history,
    required super.limitReached,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      therapist: json['therapist'] != null
          ? TherapistModel.fromJson(json['therapist'] as Map<String, dynamic>)
          : null,
      messages: (json['messages'] as List<dynamic>?)
              ?.map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      session: json['session'] != null
          ? ChatSessionModel.fromJson(json['session'] as Map<String, dynamic>)
          : null,
      history: (json['history'] as List<dynamic>?)
              ?.map((e) => ChatSessionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      limitReached: json['limit_reached'] as bool? ?? false,
    );
  }
}

/// Send message request model
class SendMessageRequestModel {
  final String message;
  final int? sessionId;
  final int? therapistId;
  final double? warmth;
  final double? aggression;

  const SendMessageRequestModel({
    required this.message,
    this.sessionId,
    this.therapistId,
    this.warmth,
    this.aggression,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'message': message,
    };
    if (sessionId != null) map['session_id'] = sessionId;
    if (therapistId != null) map['therapist_id'] = therapistId;
    if (warmth != null) map['warmth'] = warmth;
    if (aggression != null) map['aggr'] = aggression;
    return map;
  }

  factory SendMessageRequestModel.fromEntity(SendMessageRequest entity) {
    return SendMessageRequestModel(
      message: entity.message,
      sessionId: entity.sessionId,
      therapistId: entity.therapistId,
      warmth: entity.warmth,
      aggression: entity.aggression,
    );
  }
}

/// Send message response model
class SendMessageResponseModel extends SendMessageResponse {
  const SendMessageResponseModel({
    required super.reply,
    super.warmth,
    super.aggression,
    required super.sessionId,
    required super.remaining,
  });

  factory SendMessageResponseModel.fromJson(Map<String, dynamic> json) {
    return SendMessageResponseModel(
      reply: json['reply'] as String? ?? '',
      warmth: (json['warmth'] as num?)?.toDouble(),
      aggression: (json['aggr'] as num?)?.toDouble(),
      sessionId: json['session_id'] as int,
      remaining: json['remaining'] as int? ?? 0,
    );
  }

  MessageEntity toMessage() {
    return MessageEntity(
      content: reply,
      sender: MessageSender.therapist,
      createdAt: DateTime.now(),
      warmth: warmth,
      aggression: aggression,
    );
  }
}
