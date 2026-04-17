/// DatingTP - Message Service
/// Mesaj gönderme ve sohbet yönetimi
library;

import 'dart:io';
import 'package:dio/dio.dart';
import '../core/constants/api_endpoints.dart';
import '../models/conversation.dart';
import 'api_client.dart';

class MessageService {
  final ApiClient _apiClient = ApiClient();

  /// Expose ApiClient for other services (e.g., GiftService)
  ApiClient get apiClient => _apiClient;

  /// Tüm sohbetleri getir
  Future<ConversationsResult> getConversations() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.conversations);
      return ConversationsResult.fromJson(response.data);
    } catch (e) {
      return ConversationsResult(conversations: [], totalUnread: 0);
    }
  }

  /// Belirli bir sohbetin mesajlarını getir
  Future<MessagesResult> getMessages(int conversationId, {int page = 1, int perPage = 50}) async {
    try {
      final response = await _apiClient.get(
        '${ApiEndpoints.conversations}/$conversationId',
        queryParameters: {
          'page': page,
          'per_page': perPage,
        },
      );
      return MessagesResult.fromJson(response.data);
    } catch (e) {
      return MessagesResult(messages: [], currentPage: 1, totalPages: 1, total: 0);
    }
  }

  /// Belirli kullanıcıyla sohbet başlat veya getir
  Future<ConversationCreateResult> getOrCreateConversation(int userId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.conversations,
        data: {'user_id': userId},
      );
      return ConversationCreateResult.fromJson(response.data);
    } catch (e) {
      return ConversationCreateResult(
        success: false,
        error: e.toString(),
      );
    }
  }

  /// Mesajları okundu işaretle
  Future<bool> markAsRead(int conversationId) async {
    try {
      await _apiClient.put('${ApiEndpoints.conversations}/$conversationId/read');
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Metin mesajı gönder
  Future<SendMessageResult> sendTextMessage({
    required int receiverId,
    required String content,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.messages,
        data: {
          'receiver_id': receiverId,
          'message_type': 'text',
          'content': content,
        },
      );
      return SendMessageResult.fromJson(response.data);
    } catch (e) {
      return SendMessageResult(
        success: false,
        error: _parseError(e),
      );
    }
  }

  /// Fotoğraf mesajı gönder
  Future<SendMessageResult> sendPhotoMessage({
    required int receiverId,
    required File photo,
    String? caption,
  }) async {
    try {
      final formData = FormData.fromMap({
        'receiver_id': receiverId,
        'message_type': 'photo',
        'content': caption ?? '',
        'media': await MultipartFile.fromFile(
          photo.path,
          filename: photo.path.split('/').last,
        ),
      });

      final response = await _apiClient.post(
        ApiEndpoints.messages,
        data: formData,
      );
      return SendMessageResult.fromJson(response.data);
    } catch (e) {
      return SendMessageResult(
        success: false,
        error: _parseError(e),
      );
    }
  }

  /// Sesli mesaj gönder
  Future<SendMessageResult> sendAudioMessage({
    required int receiverId,
    required File audio,
  }) async {
    try {
      final formData = FormData.fromMap({
        'receiver_id': receiverId,
        'message_type': 'audio',
        'media': await MultipartFile.fromFile(
          audio.path,
          filename: audio.path.split('/').last,
        ),
      });

      final response = await _apiClient.post(
        ApiEndpoints.messages,
        data: formData,
      );
      return SendMessageResult.fromJson(response.data);
    } catch (e) {
      return SendMessageResult(
        success: false,
        error: _parseError(e),
      );
    }
  }

  /// Video mesaj gönder
  Future<SendMessageResult> sendVideoMessage({
    required int receiverId,
    required File video,
  }) async {
    try {
      final formData = FormData.fromMap({
        'receiver_id': receiverId,
        'message_type': 'video',
        'content': '',
        'media': await MultipartFile.fromFile(
          video.path,
          filename: video.path.split('/').last,
        ),
      });

      final response = await _apiClient.post(
        ApiEndpoints.messages,
        data: formData,
      );
      return SendMessageResult.fromJson(response.data);
    } catch (e) {
      return SendMessageResult(
        success: false,
        error: _parseError(e),
      );
    }
  }

  /// Sohbeti sil
  Future<bool> deleteConversation(int conversationId) async {
    try {
      await _apiClient.delete(ApiEndpoints.deleteConversation(conversationId));
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Mesajın kilidini aç
  Future<UnlockMessageResult> unlockMessage(int messageId) async {
    try {
      final response = await _apiClient.post(
        '${ApiEndpoints.messages}/$messageId/unlock',
      );
      return UnlockMessageResult.fromJson(response.data);
    } catch (e) {
      return UnlockMessageResult(
        success: false,
        error: _parseError(e),
      );
    }
  }

  String _parseError(dynamic e) {
    if (e is DioException) {
      if (e.response?.statusCode == 402) {
        return 'Yetersiz kredi';
      }
      return e.response?.data?['message'] ?? 'Bağlantı hatası';
    }
    return e.toString();
  }
}

/// Conversation create result
class ConversationCreateResult {
  final bool success;
  final Conversation? conversation;
  final bool created;
  final String? error;

  ConversationCreateResult({
    required this.success,
    this.conversation,
    this.created = false,
    this.error,
  });
  
  /// Convenience getter for conversation ID
  int? get conversationId => conversation?.id;

  factory ConversationCreateResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return ConversationCreateResult(
      success: json['success'] ?? true,
      conversation: data['conversation'] != null 
          ? Conversation.fromJson(data['conversation']) 
          : null,
      created: data['created'] ?? false,
      error: json['message'],
    );
  }
}

/// Unlock message result
class UnlockMessageResult {
  final bool success;
  final int remainingCredits;
  final String? error;

  UnlockMessageResult({
    required this.success,
    this.remainingCredits = 0,
    this.error,
  });

  factory UnlockMessageResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    final rc = data['remaining_credits'];
    return UnlockMessageResult(
      success: json['success'] ?? true,
      remainingCredits: rc is int ? rc : int.tryParse(rc?.toString() ?? '0') ?? 0,
      error: json['message'],
    );
  }
}
