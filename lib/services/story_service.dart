/// DatingTP - Story Service
/// Müşteri story sistemi için Flutter servisi
/// Backend: StoryController ile birebir eşleşirr
library;

import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'api_client.dart';

class StoryService {
  final ApiClient _api = ApiClient.instance;

  // ===========================================
  // UPLOAD STORY - POST /stories
  // ===========================================

  /// Story yükle (admin onayına gider)
  /// Backend: StoryController::store
  /// [mediaFile] Mobile için File, [xFile] Web için XFile kullanılır
  Future<StoryUploadResult> uploadStory({
    File? mediaFile,
    XFile? xFile,
    Uint8List? bytes,
    String? caption,
  }) async {
    try {
      FormData formData;
      
      if (kIsWeb && xFile != null) {
        // Web: XFile'dan bytes al
        final webBytes = bytes ?? await xFile.readAsBytes();
        final fileName = xFile.name;
        formData = FormData.fromMap({
          'media': MultipartFile.fromBytes(
            webBytes,
            filename: fileName,
          ),
          if (caption != null) 'caption': caption,
        });
      } else if (mediaFile != null) {
        // Mobile: File kullan
        final fileName = mediaFile.path.split('/').last;
        formData = FormData.fromMap({
          'media': await MultipartFile.fromFile(
            mediaFile.path,
            filename: fileName,
          ),
          if (caption != null) 'caption': caption,
        });
      } else {
        return StoryUploadResult(success: false, error: 'Medya dosyası bulunamadı');
      }

      final response = await _api.upload('/stories', formData: formData);

      if (response.data['success'] == true) {
        return StoryUploadResult.fromJson(response.data);
      } else {
        return StoryUploadResult(
          success: false,
          error: response.data['message'] ?? 'Story yüklenemedi',
        );
      }
    } catch (e) {
      return StoryUploadResult(success: false, error: _parseError(e));
    }
  }

  // ===========================================
  // GET STORIES - GET /stories
  // ===========================================

  /// Aktif storyleri listele
  /// Backend: StoryController::index
  Future<StoriesResult> getStories() async {
    try {
      final response = await _api.get('/stories');

      if (response.data['success'] == true) {
        return StoriesResult.fromJson(response.data);
      } else {
        return StoriesResult(success: false, stories: []);
      }
    } catch (e) {
      return StoriesResult(success: false, stories: [], error: e.toString());
    }
  }

  // ===========================================
  // MY STORIES - GET /stories/my
  // ===========================================

  /// Kendi storylerimi listele
  /// Backend: StoryController::my
  Future<StoriesResult> getMyStories() async {
    try {
      final response = await _api.get('/stories/my');

      if (response.data['success'] == true) {
        return StoriesResult.fromJson(response.data);
      } else {
        return StoriesResult(success: false, stories: []);
      }
    } catch (e) {
      return StoriesResult(success: false, stories: [], error: e.toString());
    }
  }

  // ===========================================
  // VIEW STORY - POST /stories/{id}/view
  // ===========================================

  /// Story görüntüle (view kaydı oluştur)
  /// Backend: StoryController::view
  /// [source] 'customer' veya 'bot' olabilir
  Future<StoryViewResult> viewStory(int storyId, {String source = 'customer'}) async {
    try {
      print('DEBUG viewStory: storyId=$storyId, source=$source');
      
      final response = await _api.post('/stories/$storyId/view', data: {
        'source': source,
      });

      print('DEBUG viewStory response: ${response.data}');

      if (response.data['success'] == true) {
        final result = StoryViewResult.fromJson(response.data);
        print('DEBUG viewStory: creditsSpent=${result.creditsSpent}, remainingCredits=${result.remainingCredits}');
        return result;
      } else {
        return StoryViewResult(success: false);
      }
    } catch (e) {
      print('DEBUG viewStory ERROR: $e');
      return StoryViewResult(success: false, error: e.toString());
    }
  }

  // ===========================================
  // DELETE STORY - DELETE /stories/{id}
  // ===========================================

  /// Story sil
  /// Backend: StoryController::destroy
  Future<bool> deleteStory(int storyId) async {
    try {
      final response = await _api.delete('/stories/$storyId');
      return response.data['success'] == true;
    } catch (e) {
      return false;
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

// ===========================================
// RESULT MODELS
// ===========================================

/// Story yükleme sonucu
class StoryUploadResult {
  final bool success;
  final int? storyId;
  final String? status; // 'pending', 'approved', 'rejected'
  final String? mediaType;
  final int? creditsSpent;
  final int? remainingCredits;
  final String? message;
  final String? error;

  StoryUploadResult({
    required this.success,
    this.storyId,
    this.status,
    this.mediaType,
    this.creditsSpent,
    this.remainingCredits,
    this.message,
    this.error,
  });

  factory StoryUploadResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return StoryUploadResult(
      success: json['success'] ?? true,
      storyId: _parseInt(data['story_id']),
      status: data['status']?.toString(),
      mediaType: data['media_type']?.toString(),
      creditsSpent: _parseInt(data['credits_spent']),
      remainingCredits: _parseInt(data['remaining_credits']),
      message: data['message']?.toString() ?? json['message']?.toString(),
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}

/// Storiler listesi sonucu
class StoriesResult {
  final bool success;
  final List<StoryItem> stories;
  final String? error;

  StoriesResult({
    required this.success,
    required this.stories,
    this.error,
  });

  factory StoriesResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return StoriesResult(
      success: json['success'] ?? true,
      stories: (data['stories'] as List? ?? [])
          .map((s) => StoryItem.fromJson(s))
          .toList(),
    );
  }
}

/// Tekil story modeli
class StoryItem {
  final int id;
  final int userId;
  final String mediaType; // 'photo', 'video'
  final String mediaPath;
  final String? caption;
  final String status; // 'pending', 'approved', 'rejected'
  final int viewCount;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final String source; // 'customer' veya 'bot'

  // User bilgileri (index'te gelir)
  final String? userNickname;
  final String? userGender;
  final String? userProfilePhoto;

  StoryItem({
    required this.id,
    required this.userId,
    required this.mediaType,
    required this.mediaPath,
    this.caption,
    required this.status,
    this.viewCount = 0,
    required this.createdAt,
    this.expiresAt,
    this.source = 'customer',
    this.userNickname,
    this.userGender,
    this.userProfilePhoto,
  });

  factory StoryItem.fromJson(Map<String, dynamic> json) {
    return StoryItem(
      id: _parseInt(json['id']) ?? 0,
      userId: _parseInt(json['user_id']) ?? 0,
      mediaType: json['media_type']?.toString() ?? 'photo',
      mediaPath: json['media_path']?.toString() ?? '',
      caption: json['caption']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      viewCount: _parseInt(json['view_count']) ?? 0,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      expiresAt: json['expires_at'] != null
          ? DateTime.tryParse(json['expires_at'].toString())
          : null,
      source: json['source']?.toString() ?? 'customer',
      userNickname: json['nickname']?.toString(),
      userGender: json['gender']?.toString(),
      userProfilePhoto: json['profile_photo']?.toString(),
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  bool get isPhoto => mediaType == 'photo';
  bool get isVideo => mediaType == 'video';
  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isExpired => expiresAt != null && expiresAt!.isBefore(DateTime.now());
  bool get isBot => source == 'bot';
  bool get isCustomer => source == 'customer';
}

/// Story görüntüleme sonucu
class StoryViewResult {
  final bool success;
  final StoryItem? story;
  final bool viewed;
  final int creditsSpent;
  final int remainingCredits;
  final String? error;

  StoryViewResult({
    required this.success,
    this.story,
    this.viewed = false,
    this.creditsSpent = 0,
    this.remainingCredits = 0,
    this.error,
  });

  factory StoryViewResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return StoryViewResult(
      success: json['success'] ?? true,
      story: data['story'] != null ? StoryItem.fromJson(data['story']) : null,
      viewed: data['viewed'] == true,
      creditsSpent: _parseInt(data['credits_spent']) ?? 0,
      remainingCredits: _parseInt(data['remaining_credits']) ?? 0,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}
