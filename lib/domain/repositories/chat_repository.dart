import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/chat_entity.dart';
import '../entities/message_entity.dart';

/// Abstract repository for chat operations
abstract class ChatRepository {
  Future<Either<Failure, ChatEntity>> getChat({int? therapistId});
  Future<Either<Failure, SendMessageResponse>> sendMessage(
      SendMessageRequest request);
  Future<Either<Failure, ChatEntity>> startNewChat({int? therapistId});
  Future<Either<Failure, ChatEntity>> switchTherapist(int therapistId);
  Future<Either<Failure, List<ChatSessionEntity>>> getChatSessions();
  Future<Either<Failure, ChatSessionEntity>> createChatSession();
  Future<Either<Failure, ChatSessionEntity>> getChatSessionDetails(int id);
  Future<Either<Failure, void>> deleteChatSession(int id);
  Future<Either<Failure, void>> deleteMessage(int id);
}
