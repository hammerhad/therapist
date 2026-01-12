import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/chat_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';

/// Chat state class
class ChatState {
  final bool isLoading;
  final bool isSending;
  final ChatEntity? chat;
  final List<MessageEntity> messages;
  final int? currentSessionId;
  final int? currentTherapistId;
  final bool limitReached;
  final int remaining;
  final String? error;

  const ChatState({
    this.isLoading = false,
    this.isSending = false,
    this.chat,
    this.messages = const [],
    this.currentSessionId,
    this.currentTherapistId,
    this.limitReached = false,
    this.remaining = 0,
    this.error,
  });

  ChatState copyWith({
    bool? isLoading,
    bool? isSending,
    ChatEntity? chat,
    List<MessageEntity>? messages,
    int? currentSessionId,
    int? currentTherapistId,
    bool? limitReached,
    int? remaining,
    String? error,
  }) {
    return ChatState(
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      chat: chat ?? this.chat,
      messages: messages ?? this.messages,
      currentSessionId: currentSessionId ?? this.currentSessionId,
      currentTherapistId: currentTherapistId ?? this.currentTherapistId,
      limitReached: limitReached ?? this.limitReached,
      remaining: remaining ?? this.remaining,
      error: error,
    );
  }
}

/// Chat state notifier
class ChatNotifier extends StateNotifier<ChatState> {
  final ChatRepository _repository;

  ChatNotifier({required ChatRepository repository})
      : _repository = repository,
        super(const ChatState());

  /// Load chat data
  Future<void> loadChat({int? therapistId}) async {
    if (state.isLoading) return;

    state = state.copyWith(
      isLoading: true,
      error: null,
      currentTherapistId: therapistId,
    );

    final result = await _repository.getChat(therapistId: therapistId);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (chat) {
        state = state.copyWith(
          isLoading: false,
          chat: chat,
          messages: chat.messages,
          currentSessionId: chat.session?.id,
          currentTherapistId: chat.therapist?.id,
          limitReached: chat.limitReached,
          error: null,
        );
      },
    );
  }

  /// Send a message
  Future<bool> sendMessage(String content, {double? warmth, double? aggression}) async {
    if (state.isSending || content.trim().isEmpty) return false;

    // Check for message limit
    if (state.limitReached) {
      state = state.copyWith(
        error: 'Message limit reached. Please subscribe to continue.',
      );
      return false;
    }

    // Add user message to state immediately (optimistic update)
    final userMessage = MessageEntity(
      content: content,
      sender: MessageSender.user,
      createdAt: DateTime.now(),
    );

    // Add temporary loading message for therapist
    final loadingMessage = MessageEntity(
      content: '',
      sender: MessageSender.therapist,
      createdAt: DateTime.now(),
      isLoading: true,
    );

    state = state.copyWith(
      isSending: true,
      error: null,
      messages: [...state.messages, userMessage, loadingMessage],
    );

    final request = SendMessageRequest(
      message: content,
      sessionId: state.currentSessionId,
      therapistId: state.currentTherapistId,
      warmth: warmth,
      aggression: aggression,
    );

    final result = await _repository.sendMessage(request);

    return result.fold(
      (failure) {
        // Remove loading message and mark last user message as error
        final messages = state.messages.where((m) => !m.isLoading).toList();
        if (messages.isNotEmpty && messages.last.isFromUser) {
          messages[messages.length - 1] = messages.last.copyWith(hasError: true);
        }

        // Check for message limit failure
        final isLimitFailure = failure.message.toLowerCase().contains('limit');

        state = state.copyWith(
          isSending: false,
          messages: messages,
          limitReached: isLimitFailure || state.limitReached,
          error: failure.message,
        );
        return false;
      },
      (response) {
        // Replace loading message with actual response
        final messages = state.messages.where((m) => !m.isLoading).toList();
        final therapistMessage = MessageEntity(
          content: response.reply,
          sender: MessageSender.therapist,
          createdAt: DateTime.now(),
          warmth: response.warmth,
          aggression: response.aggression,
        );
        messages.add(therapistMessage);

        state = state.copyWith(
          isSending: false,
          messages: messages,
          currentSessionId: response.sessionId,
          remaining: response.remaining,
          limitReached: response.remaining <= 0,
          error: null,
        );
        return true;
      },
    );
  }

  /// Start a new chat
  Future<void> startNewChat({int? therapistId}) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.startNewChat(therapistId: therapistId);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (chat) {
        state = state.copyWith(
          isLoading: false,
          chat: chat,
          messages: chat.messages,
          currentSessionId: chat.session?.id,
          currentTherapistId: chat.therapist?.id,
          limitReached: chat.limitReached,
          error: null,
        );
      },
    );
  }

  /// Switch therapist
  Future<void> switchTherapist(int therapistId) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.switchTherapist(therapistId);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (chat) {
        state = state.copyWith(
          isLoading: false,
          chat: chat,
          messages: chat.messages,
          currentSessionId: chat.session?.id,
          currentTherapistId: chat.therapist?.id,
          limitReached: chat.limitReached,
          error: null,
        );
      },
    );
  }

  /// Clear chat state
  void clear() {
    state = const ChatState();
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Chat provider
final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(
    repository: ref.watch(chatRepositoryProvider),
  );
});

/// Chat sessions state class
class ChatSessionsState {
  final bool isLoading;
  final List<ChatSessionEntity> sessions;
  final String? error;

  const ChatSessionsState({
    this.isLoading = false,
    this.sessions = const [],
    this.error,
  });

  ChatSessionsState copyWith({
    bool? isLoading,
    List<ChatSessionEntity>? sessions,
    String? error,
  }) {
    return ChatSessionsState(
      isLoading: isLoading ?? this.isLoading,
      sessions: sessions ?? this.sessions,
      error: error,
    );
  }
}

/// Chat sessions notifier
class ChatSessionsNotifier extends StateNotifier<ChatSessionsState> {
  final ChatRepository _repository;

  ChatSessionsNotifier({required ChatRepository repository})
      : _repository = repository,
        super(const ChatSessionsState());

  /// Load chat sessions
  Future<void> loadSessions() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.getChatSessions();

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (sessions) {
        state = state.copyWith(
          isLoading: false,
          sessions: sessions,
          error: null,
        );
      },
    );
  }

  /// Delete a session
  Future<bool> deleteSession(int id) async {
    final result = await _repository.deleteChatSession(id);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(
          sessions: state.sessions.where((s) => s.id != id).toList(),
        );
        return true;
      },
    );
  }

  /// Refresh sessions
  Future<void> refresh() async {
    state = state.copyWith(error: null);
    await loadSessions();
  }
}

/// Chat sessions provider
final chatSessionsProvider =
    StateNotifierProvider<ChatSessionsNotifier, ChatSessionsState>((ref) {
  return ChatSessionsNotifier(
    repository: ref.watch(chatRepositoryProvider),
  );
});
