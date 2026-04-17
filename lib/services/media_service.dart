/// DatingTP - Media Service
/// Fotoğraf yönetimi için Flutter servisi
/// Backend: MediaController ile birebir eşleşir
library;

import 'dart:io';
import 'package:dio/dio.dart';
import 'api_client.dart';

class MediaService {
  final ApiClient _api = ApiClient.instance;

  // ===========================================
  // GET PHOTOS - GET /media/photos
  // ===========================================

  /// Kendi fotoğraflarımı getir
  /// Backend: MediaController::getPhotos
  Future<PhotosResult> getMyPhotos() async {
    try {
      final response = await _api.get('/media/photos');

      if (response.data['success'] == true) {
        return PhotosResult.fromJson(response.data);
      } else {
        return PhotosResult(success: false, photos: []);
      }
    } catch (e) {
      return PhotosResult(success: false, photos: [], error: e.toString());
    }
  }

  // ===========================================
  // UPLOAD PHOTO - POST /media/photos
  // ===========================================

  /// Fotoğraf yükle
  /// Backend: MediaController::uploadPhoto
  Future<PhotoUploadResult> uploadPhoto({
    required File photo,
    bool isPrimary = false,
  }) async {
    try {
      final fileName = photo.path.split('/').last;
      final formData = FormData.fromMap({
        'photo': await MultipartFile.fromFile(
          photo.path,
          filename: fileName,
        ),
        'is_primary': isPrimary ? '1' : '0',
      });

      final response = await _api.upload('/media/photos', formData: formData);

      if (response.data['success'] == true) {
        return PhotoUploadResult.fromJson(response.data);
      } else {
        return PhotoUploadResult(
          success: false,
          error: response.data['message'] ?? 'Fotoğraf yüklenemedi',
        );
      }
    } catch (e) {
      return PhotoUploadResult(success: false, error: _parseError(e));
    }
  }

  // ===========================================
  // DELETE PHOTO - DELETE /media/photos/{id}
  // ===========================================

  /// Fotoğraf sil
  /// Backend: MediaController::deletePhoto
  Future<bool> deletePhoto(int photoId) async {
    try {
      final response = await _api.delete('/media/photos/$photoId');
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  // ===========================================
  // UNLOCK PHOTO - POST /media/photos/{id}/unlock
  // ===========================================

  /// Başka kullanıcının fotoğrafını aç (ücretli)
  /// Backend: MediaController::unlockPhoto
  Future<UnlockPhotoResult> unlockPhoto(int photoId) async {
    try {
      final response = await _api.post('/media/photos/$photoId/unlock');

      if (response.data['success'] == true) {
        return UnlockPhotoResult.fromJson(response.data);
      } else {
        return UnlockPhotoResult(
          success: false,
          error: response.data['message'] ?? 'Fotoğraf açılamadı',
        );
      }
    } catch (e) {
      return UnlockPhotoResult(success: false, error: _parseError(e));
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

/// Photos listesi sonucu
class PhotosResult {
  final bool success;
  final List<UserPhoto> photos;
  final String? error;

  PhotosResult({
    required this.success,
    required this.photos,
    this.error,
  });

  factory PhotosResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final photosList = data is List ? data : (data?['photos'] ?? []);
    return PhotosResult(
      success: json['success'] ?? true,
      photos: (photosList as List)
          .map((p) => UserPhoto.fromJson(p))
          .toList(),
    );
  }
}

/// Tekil fotoğraf modeli
class UserPhoto {
  final int id;
  final int userId;
  final String filePath;
  final String? thumbnailPath;
  final bool isPrimary;
  final int sortOrder;

  UserPhoto({
    required this.id,
    required this.userId,
    required this.filePath,
    this.thumbnailPath,
    this.isPrimary = false,
    this.sortOrder = 0,
  });

  factory UserPhoto.fromJson(Map<String, dynamic> json) {
    return UserPhoto(
      id: json['id'],
      userId: json['user_id'],
      filePath: json['file_path'] ?? '',
      thumbnailPath: json['thumbnail_path'],
      isPrimary: json['is_primary'] == 1 || json['is_primary'] == true,
      sortOrder: json['sort_order'] ?? 0,
    );
  }
}

/// Fotoğraf yükleme sonucu
class PhotoUploadResult {
  final bool success;
  final UserPhoto? photo;
  final int creditsSpent;
  final int remainingCredits;
  final String? message;
  final String? error;

  PhotoUploadResult({
    required this.success,
    this.photo,
    this.creditsSpent = 0,
    this.remainingCredits = 0,
    this.message,
    this.error,
  });

  factory PhotoUploadResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return PhotoUploadResult(
      success: json['success'] ?? true,
      photo: data['photo'] != null ? UserPhoto.fromJson(data['photo']) : null,
      creditsSpent: data['credits_spent'] ?? 0,
      remainingCredits: data['remaining_credits'] ?? 0,
      message: json['message'],
    );
  }
}

/// Fotoğraf açma sonucu
class UnlockPhotoResult {
  final bool success;
  final String? filePath;
  final int creditsSpent;
  final int remainingCredits;
  final String? message;
  final String? error;

  UnlockPhotoResult({
    required this.success,
    this.filePath,
    this.creditsSpent = 0,
    this.remainingCredits = 0,
    this.message,
    this.error,
  });

  factory UnlockPhotoResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return UnlockPhotoResult(
      success: json['success'] ?? true,
      filePath: data['file_path'],
      creditsSpent: data['credits_spent'] ?? 0,
      remainingCredits: data['remaining_credits'] ?? 0,
      message: json['message'],
    );
  }
}
