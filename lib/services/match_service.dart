/// DatingTP - Match Service
/// Swipe/Like/Match sistemi için Flutter servisi
/// Backend: MatchController ile birebir eşleşir
library;

import 'api_client.dart';

class MatchService {
  final ApiClient _api = ApiClient.instance;

  // ===========================================
  // SWIPE - POST /matches/swipe
  // ===========================================

  /// Swipe yap (like, dislike, super_like)
  /// Backend: MatchController::swipe
  Future<SwipeResult> swipe({
    required int targetId,
    required String swipeType, // 'like', 'dislike', 'super_like'
  }) async {
    try {
      final response = await _api.post(
        '/matches/swipe',
        data: {
          'target_id': targetId,
          'swipe_type': swipeType,
        },
      );

      if (response.data['success'] == true) {
        return SwipeResult.fromJson(response.data);
      } else {
        return SwipeResult(
          success: false,
          error: response.data['message'] ?? 'Swipe başarısız',
        );
      }
    } catch (e) {
      return SwipeResult(success: false, error: _parseError(e));
    }
  }

  // ===========================================
  // DISCOVER - GET /matches/discover
  // ===========================================

  /// Swipe için kullanıcıları getir
  /// Backend: MatchController::discover
  Future<DiscoverResult> discover({
    int limit = 10,
    String? gender,
  }) async {
    try {
      final response = await _api.get(
        '/matches/discover',
        queryParameters: {
          'limit': limit,
          if (gender != null) 'gender': gender,
        },
      );

      if (response.data['success'] == true) {
        return DiscoverResult.fromJson(response.data);
      } else {
        return DiscoverResult(success: false, users: []);
      }
    } catch (e) {
      return DiscoverResult(success: false, users: [], error: e.toString());
    }
  }

  // ===========================================
  // GET MATCHES - GET /matches
  // ===========================================

  /// Eşleşmeleri listele
  /// Backend: MatchController::index
  Future<MatchesResult> getMatches({
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final response = await _api.get(
        '/matches',
        queryParameters: {
          'page': page,
          'per_page': perPage,
        },
      );

      if (response.data['success'] == true) {
        return MatchesResult.fromJson(response.data);
      } else {
        return MatchesResult(success: false, matches: []);
      }
    } catch (e) {
      return MatchesResult(success: false, matches: [], error: e.toString());
    }
  }

  // ===========================================
  // GET LIKES - GET /matches/likes
  // ===========================================

  /// Beni beğenenler (eşleşmemişler)
  /// Backend: MatchController::likes
  Future<LikersResult> getLikes() async {
    try {
      final response = await _api.get('/matches/likes');

      if (response.data['success'] == true) {
        return LikersResult.fromJson(response.data);
      } else {
        return LikersResult(success: false, likers: []);
      }
    } catch (e) {
      return LikersResult(success: false, likers: [], error: e.toString());
    }
  }

  // ===========================================
  // UNMATCH - DELETE /matches/{id}
  // ===========================================

  /// Eşleşmeyi kaldır
  /// Backend: MatchController::unmatch
  Future<bool> unmatch(int matchId) async {
    try {
      final response = await _api.delete('/matches/$matchId');
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  String _parseError(dynamic e) {
    if (e.toString().contains('402')) {
      return 'Yetersiz kredi';
    }
    return 'Bir hata oluştu';
  }
}

// ===========================================
// RESULT MODELS
// ===========================================

/// Swipe sonucu
class SwipeResult {
  final bool success;
  final String? swipeType;
  final bool isMatch;
  final int creditsSpent;
  final int remainingCredits;
  final int freeSwipesRemaining;
  final SwipeTarget? target;
  final String? message;
  final String? error;

  SwipeResult({
    required this.success,
    this.swipeType,
    this.isMatch = false,
    this.creditsSpent = 0,
    this.remainingCredits = 0,
    this.freeSwipesRemaining = 0,
    this.target,
    this.message,
    this.error,
  });

  factory SwipeResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return SwipeResult(
      success: json['success'] ?? true,
      swipeType: data['swipe_type'],
      isMatch: data['is_match'] == true,
      creditsSpent: data['credits_spent'] ?? 0,
      remainingCredits: data['remaining_credits'] ?? 0,
      freeSwipesRemaining: data['free_swipes_remaining'] ?? 0,
      target: data['target'] != null ? SwipeTarget.fromJson(data['target']) : null,
      message: json['message'],
    );
  }
}

class SwipeTarget {
  final int id;
  final String nickname;

  SwipeTarget({required this.id, required this.nickname});

  factory SwipeTarget.fromJson(Map<String, dynamic> json) {
    return SwipeTarget(
      id: json['id'],
      nickname: json['nickname'] ?? '',
    );
  }
}

/// Discover sonucu
class DiscoverResult {
  final bool success;
  final List<DiscoverUser> users;
  final SwipeInfo? swipeInfo;
  final String? error;

  DiscoverResult({
    required this.success,
    required this.users,
    this.swipeInfo,
    this.error,
  });

  factory DiscoverResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return DiscoverResult(
      success: json['success'] ?? true,
      users: (data['users'] as List? ?? [])
          .map((u) => DiscoverUser.fromJson(u))
          .toList(),
      swipeInfo: data['swipe_info'] != null
          ? SwipeInfo.fromJson(data['swipe_info'])
          : null,
    );
  }
}

class DiscoverUser {
  final int id;
  final String nickname;
  final String? gender;
  final int? age;
  final bool isOnline;
  final String? profilePhoto;
  final String? biography;
  final String? cityName;

  DiscoverUser({
    required this.id,
    required this.nickname,
    this.gender,
    this.age,
    this.isOnline = false,
    this.profilePhoto,
    this.biography,
    this.cityName,
  });

  factory DiscoverUser.fromJson(Map<String, dynamic> json) {
    return DiscoverUser(
      id: json['id'],
      nickname: json['nickname'] ?? '',
      gender: json['gender'],
      age: json['age'],
      isOnline: json['is_online'] == 1 || json['is_online'] == true,
      profilePhoto: json['profile_photo'],
      biography: json['biography'],
      cityName: json['city_name'],
    );
  }
}

class SwipeInfo {
  final int dailyFree;
  final int usedToday;
  final int remainingFree;
  final int likeCost;
  final int superLikeCost;

  SwipeInfo({
    required this.dailyFree,
    required this.usedToday,
    required this.remainingFree,
    required this.likeCost,
    required this.superLikeCost,
  });

  factory SwipeInfo.fromJson(Map<String, dynamic> json) {
    return SwipeInfo(
      dailyFree: json['daily_free'] ?? 10,
      usedToday: json['used_today'] ?? 0,
      remainingFree: json['remaining_free'] ?? 10,
      likeCost: json['like_cost'] ?? 1,
      superLikeCost: json['super_like_cost'] ?? 10,
    );
  }
}

/// Matches sonucu
class MatchesResult {
  final bool success;
  final List<MatchItem> matches;
  final Pagination? pagination;
  final String? error;

  MatchesResult({
    required this.success,
    required this.matches,
    this.pagination,
    this.error,
  });

  factory MatchesResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return MatchesResult(
      success: json['success'] ?? true,
      matches: (data['matches'] as List? ?? [])
          .map((m) => MatchItem.fromJson(m))
          .toList(),
      pagination: data['pagination'] != null
          ? Pagination.fromJson(data['pagination'])
          : null,
    );
  }
}

class MatchItem {
  final int id;
  final int partnerId;
  final String nickname;
  final String? gender;
  final bool isOnline;
  final String? profilePhoto;
  final DateTime matchedAt;

  MatchItem({
    required this.id,
    required this.partnerId,
    required this.nickname,
    this.gender,
    this.isOnline = false,
    this.profilePhoto,
    required this.matchedAt,
  });

  factory MatchItem.fromJson(Map<String, dynamic> json) {
    return MatchItem(
      id: json['id'],
      partnerId: json['partner_id'],
      nickname: json['nickname'] ?? '',
      gender: json['gender'],
      isOnline: json['is_online'] == 1 || json['is_online'] == true,
      profilePhoto: json['profile_photo'],
      matchedAt: DateTime.tryParse(json['matched_at'] ?? '') ?? DateTime.now(),
    );
  }
}

/// Likers sonucu
class LikersResult {
  final bool success;
  final List<LikerItem> likers;
  final int count;
  final String? error;

  LikersResult({
    required this.success,
    required this.likers,
    this.count = 0,
    this.error,
  });

  factory LikersResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    final likers = (data['likers'] as List? ?? [])
        .map((l) => LikerItem.fromJson(l))
        .toList();
    return LikersResult(
      success: json['success'] ?? true,
      likers: likers,
      count: data['count'] ?? likers.length,
    );
  }
}

class LikerItem {
  final int id;
  final String nickname;
  final String? gender;
  final bool isOnline;
  final String? profilePhoto;
  final String swipeType;
  final DateTime createdAt;

  LikerItem({
    required this.id,
    required this.nickname,
    this.gender,
    this.isOnline = false,
    this.profilePhoto,
    required this.swipeType,
    required this.createdAt,
  });

  factory LikerItem.fromJson(Map<String, dynamic> json) {
    return LikerItem(
      id: json['id'],
      nickname: json['nickname'] ?? '',
      gender: json['gender'],
      isOnline: json['is_online'] == 1 || json['is_online'] == true,
      profilePhoto: json['profile_photo'],
      swipeType: json['swipe_type'] ?? 'like',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  bool get isSuperLike => swipeType == 'super_like';
}

/// Pagination modeli
class Pagination {
  final int currentPage;
  final int perPage;
  final int total;
  final int totalPages;

  Pagination({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['current_page'] ?? 1,
      perPage: json['per_page'] ?? 20,
      total: json['total'] ?? 0,
      totalPages: json['total_pages'] ?? 1,
    );
  }
}
