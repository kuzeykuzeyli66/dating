/// DatingTP - Social Service
/// Beğeni, eşleşme ve sosyal etkileşimler için Flutter servisi
/// Backend: SocialController ile birebir eşleşir
library;

import 'package:dio/dio.dart';
import 'api_client.dart';

class SocialService {
  final ApiClient _api = ApiClient.instance;

  // ===========================================
  // LIKE PROFILE - POST /social/like
  // ===========================================

  /// Profil beğen
  /// Backend: SocialController::likeProfile
  Future<LikeResult> likeProfile(int targetUserId) async {
    try {
      final response = await _api.post(
        '/social/like',
        data: {'target_user_id': targetUserId},
      );

      if (response.data['success'] == true) {
        return LikeResult.fromJson(response.data);
      } else {
        return LikeResult(
          success: false,
          error: response.data['message'] ?? 'Beğeni gönderilemedi',
        );
      }
    } catch (e) {
      return LikeResult(success: false, error: _parseError(e));
    }
  }

  // ===========================================
  // SUPER LIKE - POST /social/super-like
  // ===========================================

  /// Super Like gönder
  /// Backend: SocialController::superLike
  Future<SuperLikeResult> superLike(int targetUserId) async {
    try {
      final response = await _api.post(
        '/social/super-like',
        data: {'target_user_id': targetUserId},
      );

      if (response.data['success'] == true) {
        return SuperLikeResult.fromJson(response.data);
      } else {
        return SuperLikeResult(
          success: false,
          error: response.data['message'] ?? 'Super Like gönderilemedi',
        );
      }
    } catch (e) {
      return SuperLikeResult(success: false, error: _parseError(e));
    }
  }

  // ===========================================
  // MATCH SEARCH - POST /social/match-search
  // ===========================================

  /// Eşleşme araması yap
  /// Backend: SocialController::matchSearch
  Future<MatchSearchResult> matchSearch({
    String? gender,
    int minAge = 18,
    int maxAge = 99,
  }) async {
    try {
      final response = await _api.post(
        '/social/match-search',
        data: {
          if (gender != null) 'gender': gender,
          'min_age': minAge,
          'max_age': maxAge,
        },
      );

      if (response.data['success'] == true) {
        return MatchSearchResult.fromJson(response.data);
      } else {
        return MatchSearchResult(
          success: false,
          matches: [],
          error: response.data['message'] ?? 'Arama başarısız',
        );
      }
    } catch (e) {
      return MatchSearchResult(
        success: false,
        matches: [],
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

// ===========================================
// RESULT MODELS
// ===========================================

/// Like sonucu
class LikeResult {
  final bool success;
  final bool isMatch;
  final int creditsSpent;
  final int remainingCredits;
  final String? message;
  final String? error;

  LikeResult({
    required this.success,
    this.isMatch = false,
    this.creditsSpent = 0,
    this.remainingCredits = 0,
    this.message,
    this.error,
  });

  factory LikeResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return LikeResult(
      success: json['success'] ?? true,
      isMatch: data['is_match'] == true,
      creditsSpent: data['credits_spent'] ?? 0,
      remainingCredits: data['remaining_credits'] ?? 0,
      message: json['message'],
    );
  }
}

/// Super Like sonucu
class SuperLikeResult {
  final bool success;
  final int creditsSpent;
  final int remainingCredits;
  final String? message;
  final String? error;

  SuperLikeResult({
    required this.success,
    this.creditsSpent = 0,
    this.remainingCredits = 0,
    this.message,
    this.error,
  });

  factory SuperLikeResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return SuperLikeResult(
      success: json['success'] ?? true,
      creditsSpent: data['credits_spent'] ?? 0,
      remainingCredits: data['remaining_credits'] ?? 0,
      message: json['message'],
    );
  }
}

/// Match Search sonucu
class MatchSearchResult {
  final bool success;
  final List<MatchCandidate> matches;
  final int creditsSpent;
  final int remainingCredits;
  final String? message;
  final String? error;

  MatchSearchResult({
    required this.success,
    required this.matches,
    this.creditsSpent = 0,
    this.remainingCredits = 0,
    this.message,
    this.error,
  });

  factory MatchSearchResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return MatchSearchResult(
      success: json['success'] ?? true,
      matches: (data['matches'] as List? ?? [])
          .map((m) => MatchCandidate.fromJson(m))
          .toList(),
      creditsSpent: data['credits_spent'] ?? 0,
      remainingCredits: data['remaining_credits'] ?? 0,
      message: json['message'],
    );
  }
}

/// Match adayı modeli
class MatchCandidate {
  final int id;
  final String nickname;
  final String? gender;
  final int? age;
  final bool isOnline;
  final String? profilePhoto;

  MatchCandidate({
    required this.id,
    required this.nickname,
    this.gender,
    this.age,
    this.isOnline = false,
    this.profilePhoto,
  });

  factory MatchCandidate.fromJson(Map<String, dynamic> json) {
    return MatchCandidate(
      id: json['id'],
      nickname: json['nickname'] ?? '',
      gender: json['gender'],
      age: json['age'],
      isOnline: json['is_online'] == 1 || json['is_online'] == true,
      profilePhoto: json['profile_photo'],
    );
  }
}
