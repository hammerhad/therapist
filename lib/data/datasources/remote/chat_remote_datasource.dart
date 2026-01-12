import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/network/dio_client.dart';
import '../../models/chat_model.dart';
import '../../models/message_model.dart';

/// Provider for ChatRemoteDataSource
final chatRemoteDataSourceProvider = Provider<ChatRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ChatRemoteDataSourceImpl(dioClient);
});

/// Abstract class for chat remote operations
abstract class ChatRemoteDataSource {
  Future<ChatModel> getChat({int? therapistId});
  Future<SendMessageResponseModel> sendMessage(SendMessageRequestModel request);
  Future<ChatModel> startNewChat({int? therapistId});
  Future<ChatModel> switchTherapist(int therapistId);
  Future<List<ChatSessionModel>> getChatSessions();
  Future<ChatSessionModel> createChatSession();
  Future<ChatSessionModel> getChatSessionDetails(int id);
  Future<void> deleteChatSession(int id);
  Future<void> deleteMessage(int id);
}

/// Implementation of ChatRemoteDataSource
class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final DioClient _dioClient;

  ChatRemoteDataSourceImpl(this._dioClient);

  @override
  Future<ChatModel> getChat({int? therapistId}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (therapistId != null) {
        queryParams['therapist_id'] = therapistId;
      }

      final response = await _dioClient.get(
        ApiConstants.chat,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to get chat',
          statusCode: response.statusCode,
        );
      }

      return ChatModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<SendMessageResponseModel> sendMessage(
      SendMessageRequestModel request) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.chatSend,
        data: request.toJson(),
      );

      if (response.data['ok'] != true) {
        // Check for message limit reached
        if (response.data['limit_reached'] == true) {
          throw const MessageLimitException(
            message: 'Message limit reached. Please subscribe to continue.',
          );
        }
        throw ServerException(
          message: response.data['message'] ?? 'Failed to send message',
          statusCode: response.statusCode,
        );
      }

      return SendMessageResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<ChatModel> startNewChat({int? therapistId}) async {
    try {
      final data = <String, dynamic>{};
      if (therapistId != null) {
        data['therapist_id'] = therapistId;
      }

      final response = await _dioClient.post(
        ApiConstants.chatNew,
        data: data.isNotEmpty ? data : null,
      );

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to start new chat',
          statusCode: response.statusCode,
        );
      }

      return ChatModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<ChatModel> switchTherapist(int therapistId) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.chatSwitch(therapistId),
      );

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to switch therapist',
          statusCode: response.statusCode,
        );
      }

      return ChatModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<List<ChatSessionModel>> getChatSessions() async {
    try {
      final response = await _dioClient.get(ApiConstants.chatSessions);

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to get chat sessions',
          statusCode: response.statusCode,
        );
      }

      final sessionsList = response.data['sessions'] ??
          response.data['results'] ??
          response.data['data'] ??
          (response.data is List ? response.data : []);

      return (sessionsList as List<dynamic>)
          .map((e) => ChatSessionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<ChatSessionModel> createChatSession() async {
    try {
      final response = await _dioClient.post(ApiConstants.chatSessions);

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to create chat session',
          statusCode: response.statusCode,
        );
      }

      final sessionData = response.data['session'] ?? response.data;
      return ChatSessionModel.fromJson(sessionData);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<ChatSessionModel> getChatSessionDetails(int id) async {
    try {
      final response = await _dioClient.get(
        ApiConstants.chatSessionDetails(id),
      );

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to get session details',
          statusCode: response.statusCode,
        );
      }

      final sessionData = response.data['session'] ?? response.data;
      return ChatSessionModel.fromJson(sessionData);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<void> deleteChatSession(int id) async {
    try {
      final response = await _dioClient.delete(
        ApiConstants.chatSessionDetails(id),
      );

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to delete session',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }

  @override
  Future<void> deleteMessage(int id) async {
    try {
      final response = await _dioClient.delete(
        ApiConstants.chatDelete(id),
      );

      if (response.data['ok'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to delete message',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error as AppException;
      }
      rethrow;
    }
  }
}
