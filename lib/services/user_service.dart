import '../core/constants/api_endpoints.dart';
import '../models/user.dart';
import '../models/api_response.dart';
import '../models/nearby_bot.dart';
import 'api_client.dart';

/// User Service - PHP UserController ile eşleşir
class UserService {
  final ApiClient _api = ApiClient.instance;

  // ===========================================
  // GET NEARBY BOTS - GET /users/nearby-bots
  // ===========================================
  
  /// Yakındaki botları getir (lokasyon bazlı)
  /// Backend: UserController::nearbyBots
  Future<NearbyBotsResponse?> getNearbyBots({
    int limit = 50,
    double maxDistance = 500,
  }) async {
    try {
      final response = await _api.get(
        '/users/nearby-bots',
        queryParameters: {
          'limit': limit,
          'max_distance': maxDistance,
        },
      );

      if (response.data['success'] == true) {
        return NearbyBotsResponse.fromJson(
          response.data['data'] as Map<String, dynamic>,
        );
      }
    } catch (e) {
      // Error
    }
    return null;
  }

  // ===========================================
  // GET USERS LIST - GET /users
  // ===========================================
  
  /// Kullanıcı listesi
  /// Backend: UserController::index
  /// Filters: filter (all/new/online/nearby), gender, search, page, per_page
  Future<UserListResult> getUsers({
    String filter = 'all',
    String? gender,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final response = await _api.get(
        ApiEndpoints.users,
        queryParameters: {
          'filter': filter,
          if (gender != null) 'gender': gender,
          if (search != null) 'search': search,
          'page': page,
          'per_page': perPage,
        },
      );

      // DEBUG: Raw API response
      print('DEBUG API RAW: ${response.data}');

      if (response.data['success'] == true) {
        final List<dynamic> usersJson = response.data['data'] ?? [];
        final users = usersJson
            .map((json) => UserListItem.fromJson(json as Map<String, dynamic>))
            .toList();

        Pagination? pagination;
        if (response.data['pagination'] != null) {
          pagination = Pagination.fromJson(
            response.data['pagination'] as Map<String, dynamic>,
          );
        }

        return UserListResult.success(users, pagination);
      } else {
        return UserListResult.error(response.data['message'] ?? 'Failed to load users');
      }
    } catch (e) {
      return UserListResult.error('Kullanıcılar yüklenemedi');
    }
  }

  // ===========================================
  // GET USER PROFILE - GET /users/{id}
  // ===========================================
  
  /// Kullanıcı profili
  /// Backend: UserController::show
  Future<User?> getUserProfile(int userId) async {
    try {
      final response = await _api.get(ApiEndpoints.userById(userId));

      if (response.data['success'] == true) {
        return User.fromJson(response.data['data'] as Map<String, dynamic>);
      }
    } catch (e) {
      // Error
    }
    return null;
  }

  /// Kullanıcı profili + meta bilgileri (bot için call icons, story preview vs.)
  /// Backend: UserController::show
  Future<Map<String, dynamic>?> getUserProfileWithMeta(int userId) async {
    try {
      final response = await _api.get(ApiEndpoints.userById(userId));

      if (response.data['success'] == true) {
        final data = response.data['data'] as Map<String, dynamic>;
        return {
          'user': User.fromJson(data),
          'photos': data['photos'] ?? [], // Fotoğrafları da döndür
          'has_video_call': data['has_video_call'] == true,
          'has_audio_call': data['has_audio_call'] == true,
          'has_video_called': data['has_video_called'] == true,
          'has_audio_called': data['has_audio_called'] == true,
          'interesting_story_preview': data['interesting_story_preview'] as String?,
          'has_more_story': data['has_more_story'] == true,
          'story_remaining_chars': data['story_remaining_chars'] as int? ?? 0,
        };
      }
    } catch (e) {
      // Error
    }
    return null;
  }

  // ===========================================
  // UPDATE PROFILE - PUT /users/profile
  // ===========================================
  
  /// Profil güncelle
  /// Backend: UserController::update
  Future<UserResult> updateProfile({
    String? nickname,
    int? countryId,
    int? cityId,
    int? districtId,
    String? languageCode,
  }) async {
    try {
      final response = await _api.put(
        ApiEndpoints.userProfile,
        data: {
          if (nickname != null) 'nickname': nickname,
          if (countryId != null) 'country_id': countryId,
          if (cityId != null) 'city_id': cityId,
          if (districtId != null) 'district_id': districtId,
          if (languageCode != null) 'language_code': languageCode,
        },
      );

      if (response.data['success'] == true) {
        final user = User.fromJson(response.data['data'] as Map<String, dynamic>);
        return UserResult.success(user, response.data['message']);
      } else {
        return UserResult.error(response.data['message'] ?? 'Update failed');
      }
    } catch (e) {
      return UserResult.error('Profil güncellenemedi');
    }
  }

  // ===========================================
  // UPDATE BIOGRAPHY - PUT /users/biography (PAID)
  // ===========================================
  
  /// Biyografi güncelle (ücretli)
  /// Backend: UserController::updateBiography
  Future<UserResult> updateBiography(String biography) async {
    try {
      final response = await _api.put(
        ApiEndpoints.userBiography,
        data: {'biography': biography},
      );

      if (response.data['success'] == true) {
        return UserResult.successWithCredits(
          response.data['message'] ?? 'Biography updated',
          response.data['data']['credits_spent'] as int? ?? 0,
          response.data['data']['remaining_credits'] as int? ?? 0,
        );
      } else {
        // 402 Payment Required - Yetersiz kredi
        return UserResult.error(response.data['message'] ?? 'Update failed');
      }
    } catch (e) {
      return UserResult.error('Biyografi güncellenemedi');
    }
  }

  // ===========================================
  // UPDATE STORY - PUT /users/story (PAID)
  // ===========================================
  
  /// İlginç hikaye güncelle (ücretli)
  /// Backend: UserController::updateInterestingStory
  Future<UserResult> updateStory(String story) async {
    try {
      final response = await _api.put(
        ApiEndpoints.userStory,
        data: {'interesting_story': story},
      );

      if (response.data['success'] == true) {
        return UserResult.successWithCredits(
          response.data['message'] ?? 'Story updated',
          response.data['data']['credits_spent'] as int? ?? 0,
          response.data['data']['remaining_credits'] as int? ?? 0,
        );
      } else {
        return UserResult.error(response.data['message'] ?? 'Update failed');
      }
    } catch (e) {
      return UserResult.error('Hikaye güncellenemedi');
    }
  }

  // ===========================================
  // FAVORITES - GET /users/favorites
  // ===========================================
  
  /// Favoriler listesi
  /// Backend: UserController::favorites
  Future<UserListResult> getFavorites({int page = 1, int perPage = 20}) async {
    try {
      final response = await _api.get(
        ApiEndpoints.userFavorites,
        queryParameters: {'page': page, 'per_page': perPage},
      );

      if (response.data['success'] == true) {
        final List<dynamic> usersJson = response.data['data'] ?? [];
        final users = usersJson
            .map((json) => UserListItem.fromJson(json as Map<String, dynamic>))
            .toList();

        Pagination? pagination;
        if (response.data['pagination'] != null) {
          pagination = Pagination.fromJson(
            response.data['pagination'] as Map<String, dynamic>,
          );
        }

        return UserListResult.success(users, pagination);
      } else {
        return UserListResult.error(response.data['message'] ?? 'Failed to load favorites');
      }
    } catch (e) {
      return UserListResult.error('Favoriler yüklenemedi');
    }
  }

  // ===========================================
  // ADD FAVORITE - POST /users/{id}/favorite
  // ===========================================
  
  /// Favorilere ekle
  /// Backend: UserController::addFavorite
  Future<bool> addFavorite(int userId) async {
    try {
      final response = await _api.post(ApiEndpoints.addFavorite(userId));
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  // ===========================================
  // REMOVE FAVORITE - DELETE /users/{id}/favorite
  // ===========================================
  
  /// Favorilerden çıkar
  /// Backend: UserController::removeFavorite
  Future<bool> removeFavorite(int userId) async {
    try {
      final response = await _api.delete(ApiEndpoints.removeFavorite(userId));
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  // ===========================================
  // REPORT USER - POST /users/{id}/report
  // ===========================================
  
  /// Kullanıcı raporla
  /// Backend: UserController::report
  Future<ReportBlockResult> reportUser(int userId, String reason) async {
    try {
      final response = await _api.post(
        '/users/$userId/report',
        data: {'reason': reason},
      );
      
      if (response.data['success'] == true) {
        return ReportBlockResult(
          success: true,
          message: response.data['message'] ?? 'Raporunuz alındı',
        );
      } else {
        return ReportBlockResult(
          success: false,
          message: response.data['message'] ?? 'Raporlama başarısız',
        );
      }
    } catch (e) {
      return ReportBlockResult(
        success: false,
        message: 'Bir hata oluştu',
      );
    }
  }

  // ===========================================
  // BLOCK USER - POST /users/{id}/block
  // ===========================================
  
  /// Kullanıcı engelle
  /// Backend: UserController::block
  Future<ReportBlockResult> blockUser(int userId) async {
    try {
      final response = await _api.post('/users/$userId/block');
      
      if (response.data['success'] == true) {
        return ReportBlockResult(
          success: true,
          message: response.data['message'] ?? 'Kullanıcı engellendi',
        );
      } else {
        return ReportBlockResult(
          success: false,
          message: response.data['message'] ?? 'Engelleme başarısız',
        );
      }
    } catch (e) {
      return ReportBlockResult(
        success: false,
        message: 'Bir hata oluştu',
      );
    }
  }

  // ===========================================
  // UNBLOCK USER - DELETE /users/{id}/block
  // ===========================================
  
  /// Kullanıcı engelini kaldır
  /// Backend: UserController::unblock
  Future<bool> unblockUser(int userId) async {
    try {
      final response = await _api.delete('/users/$userId/block');
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  // ===========================================
  // HIGHLIGHT PROFILE - POST /users/highlight
  // ===========================================
  
  /// Profili öne çıkar
  /// Backend: UserController::highlight
  Future<HighlightResult> highlightProfile() async {
    try {
      final response = await _api.post('/users/highlight');
      
      if (response.data['success'] == true) {
        return HighlightResult(
          success: true,
          message: response.data['data']?['message'] ?? 'Profiliniz öne çıkarıldı!',
          expiresAt: response.data['data']?['expires_at'],
          newCredits: response.data['data']?['new_credits'],
        );
      } else {
        return HighlightResult(
          success: false,
          message: response.data['message'] ?? 'Öne çıkarma başarısız',
        );
      }
    } catch (e) {
      return HighlightResult(
        success: false,
        message: 'Bir hata oluştu',
      );
    }
  }

  // ===========================================
  // GET HIGHLIGHTED USERS - GET /users/highlighted
  // ===========================================
  
  /// Öne çıkarılan kullanıcıları getir
  /// Backend: UserController::getHighlighted
  Future<List<UserListItem>> getHighlightedUsers() async {
    try {
      final response = await _api.get('/users/highlighted');
      
      if (response.data['success'] == true) {
        final List<dynamic> usersJson = response.data['data'] ?? [];
        return usersJson.map((json) => UserListItem.fromJson(json as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}

/// Highlight sonucu
class HighlightResult {
  final bool success;
  final String message;
  final String? expiresAt;
  final int? newCredits;

  HighlightResult({required this.success, required this.message, this.expiresAt, this.newCredits});
}

/// Report/Block sonucu
class ReportBlockResult {
  final bool success;
  final String message;

  ReportBlockResult({required this.success, required this.message});
}

/// User list item (grid görünümü için basitleştirilmiş)
class UserListItem {
  final int id;
  final String type;
  final String nickname;
  final String gender;
  final int? age;
  final String? countryCode;
  final bool isOnline;
  final String? profilePhoto;
  final bool hasVideoCall;
  final bool hasAudioCall;
  final bool alreadyCalledVideo; // Bu kullanıcı daha önce video arandı mı?
  final bool alreadyCalledAudio; // Bu kullanıcı daha önce sesli arandı mı?
  final Distance? distance;

  const UserListItem({
    required this.id,
    required this.type,
    required this.nickname,
    required this.gender,
    this.age,
    this.countryCode,
    required this.isOnline,
    this.profilePhoto,
    this.hasVideoCall = false,
    this.hasAudioCall = false,
    this.alreadyCalledVideo = false,
    this.alreadyCalledAudio = false,
    this.distance,
  });

  factory UserListItem.fromJson(Map<String, dynamic> json) {
    // DEBUG: Backend'den gelen dataları görelim
    print('DEBUG UserListItem: id=${json['id']}, has_video_call=${json['has_video_call']}, has_audio_call=${json['has_audio_call']}, already_called_video=${json['already_called_video']}, already_called_audio=${json['already_called_audio']}');
    
    return UserListItem(
      id: json['id'] as int,
      type: json['type'] as String? ?? 'customer',
      nickname: json['nickname'] as String,
      gender: json['gender'] as String,
      age: json['age'] as int?,
      countryCode: json['country_code'] as String?,
      isOnline: json['is_online'] == true || json['is_online'] == 1,
      profilePhoto: json['profile_photo'] as String?,
      hasVideoCall: json['has_video_call'] == true,
      hasAudioCall: json['has_audio_call'] == true,
      alreadyCalledVideo: json['already_called_video'] == true,
      alreadyCalledAudio: json['already_called_audio'] == true,
      distance: json['distance'] != null
          ? Distance.fromJson(json['distance'] as Map<String, dynamic>)
          : null,
    );
  }
  
  /// Görüntülü arama butonu gösterilmeli mi?
  bool get canVideoCall => hasVideoCall && !alreadyCalledVideo;
  
  /// Sesli arama butonu gösterilmeli mi?
  bool get canAudioCall => hasAudioCall && !alreadyCalledAudio;
  
  /// Ülke bayrağı emoji
  String? get countryFlag {
    if (countryCode == null) return null;
    
    // 3 harfli ISO kodunu 2 harfliye çevir
    String code2;
    if (countryCode!.length == 3) {
      const iso3to2 = {
        'TUR': 'TR', 'DEU': 'DE', 'NLD': 'NL', 'FRA': 'FR', 'GBR': 'GB',
        'USA': 'US', 'AUT': 'AT', 'BEL': 'BE', 'CHE': 'CH', 'SWE': 'SE',
        'NOR': 'NO', 'DNK': 'DK', 'ITA': 'IT', 'ESP': 'ES', 'PRT': 'PT',
        'POL': 'PL', 'RUS': 'RU', 'UKR': 'UA', 'GRC': 'GR', 'CZE': 'CZ',
      };
      code2 = iso3to2[countryCode!.toUpperCase()] ?? countryCode!.substring(0, 2);
    } else if (countryCode!.length == 2) {
      code2 = countryCode!.toUpperCase();
    } else {
      return null;
    }
    
    final flagOffset = 0x1F1E6;
    final asciiOffset = 0x41;
    final firstChar = code2.codeUnitAt(0) - asciiOffset + flagOffset;
    final secondChar = code2.codeUnitAt(1) - asciiOffset + flagOffset;
    return String.fromCharCodes([firstChar, secondChar]);
  }
}

/// Mesafe bilgisi (Haversine formülü sonucu)
class Distance {
  final num value;
  final String unit; // km veya m
  final String text;

  const Distance({
    required this.value,
    required this.unit,
    required this.text,
  });

  factory Distance.fromJson(Map<String, dynamic> json) {
    return Distance(
      value: json['value'] as num,
      unit: json['unit'] as String,
      text: json['text'] as String,
    );
  }
}

/// User list result
class UserListResult {
  final bool isSuccess;
  final List<UserListItem> users;
  final Pagination? pagination;
  final String? error;

  UserListResult._({
    required this.isSuccess,
    this.users = const [],
    this.pagination,
    this.error,
  });

  factory UserListResult.success(List<UserListItem> users, Pagination? pagination) {
    return UserListResult._(isSuccess: true, users: users, pagination: pagination);
  }

  factory UserListResult.error(String message) {
    return UserListResult._(isSuccess: false, error: message);
  }
}

/// User operation result
class UserResult {
  final bool isSuccess;
  final User? user;
  final String? message;
  final int? creditsSpent;
  final int? remainingCredits;

  UserResult._({
    required this.isSuccess,
    this.user,
    this.message,
    this.creditsSpent,
    this.remainingCredits,
  });

  /// Alias for isSuccess  
  bool get success => isSuccess;

  factory UserResult.success(User user, String? message) {
    return UserResult._(isSuccess: true, user: user, message: message);
  }

  factory UserResult.successWithCredits(String message, int spent, int remaining) {
    return UserResult._(
      isSuccess: true,
      message: message,
      creditsSpent: spent,
      remainingCredits: remaining,
    );
  }

  factory UserResult.error(String message) {
    return UserResult._(isSuccess: false, message: message);
  }
}
