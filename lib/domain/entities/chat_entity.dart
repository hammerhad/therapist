import 'package:equatable/equatable.dart';

import 'message_entity.dart';
import 'therapist_entity.dart';

/// Chat state entity containing all chat-related data
class ChatEntity extends Equatable {
  final TherapistEntity? therapist;
  final List<MessageEntity> messages;
  final ChatSessionEntity? session;
  final List<ChatSessionEntity> history;
  final bool limitReached;

  const ChatEntity({
    this.therapist,
    required this.messages,
    this.session,
    required this.history,
    required this.limitReached,
  });

  ChatEntity copyWith({
    TherapistEntity? therapist,
    List<MessageEntity>? messages,
    ChatSessionEntity? session,
    List<ChatSessionEntity>? history,
    bool? limitReached,
  }) {
    return ChatEntity(
      therapist: therapist ?? this.therapist,
      messages: messages ?? this.messages,
      session: session ?? this.session,
      history: history ?? this.history,
      limitReached: limitReached ?? this.limitReached,
    );
  }

  @override
  List<Object?> get props => [
        therapist,
        messages,
        session,
        history,
        limitReached,
      ];
}

/// Send message request
class SendMessageRequest extends Equatable {
  final String message;
  final int? sessionId;
  final int? therapistId;
  final double? warmth;
  final double? aggression;

  const SendMessageRequest({
    required this.message,
    this.sessionId,
    this.therapistId,
    this.warmth,
    this.aggression,
  });

  @override
  List<Object?> get props => [
        message,
        sessionId,
        therapistId,
        warmth,
        aggression,
      ];
}

/// Send message response
class SendMessageResponse extends Equatable {
  final String reply;
  final double? warmth;
  final double? aggression;
  final int sessionId;
  final int remaining;

  const SendMessageResponse({
    required this.reply,
    this.warmth,
    this.aggression,
    required this.sessionId,
    required this.remaining,
  });

  @override
  List<Object?> get props => [
        reply,
        warmth,
        aggression,
        sessionId,
        remaining,
      ];
}
