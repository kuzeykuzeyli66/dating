/// DatingTP - Credit Service
/// Kredi paketleri, satın alma ve geçmiş
library;

import '../core/constants/api_endpoints.dart';
import 'api_client.dart';

class CreditService {
  final ApiClient _apiClient = ApiClient();

  /// Kredi paketlerini getir
  Future<CreditPackagesResult> getPackages() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.creditPackages);
      return CreditPackagesResult.fromJson(response.data);
    } catch (e) {
      return CreditPackagesResult(packages: [], success: false, error: e.toString());
    }
  }

  /// Kredi satın al
  Future<PurchaseResult> purchase(int packageId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.creditPurchase,
        data: {'package_id': packageId},
      );
      return PurchaseResult.fromJson(response.data);
    } catch (e) {
      return PurchaseResult(success: false, error: e.toString());
    }
  }

  /// Kredi geçmişi
  Future<CreditHistoryResult> getHistory({int page = 1, int perPage = 20}) async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.creditHistory,
        queryParameters: {'page': page, 'per_page': perPage},
      );
      return CreditHistoryResult.fromJson(response.data);
    } catch (e) {
      return CreditHistoryResult(transactions: [], success: false, error: e.toString());
    }
  }

  /// Reklam izle (simülasyon)
  Future<WatchAdResult> watchAd() async {
    try {
      final response = await _apiClient.post(ApiEndpoints.creditWatchAd);
      return WatchAdResult.fromJson(response.data);
    } catch (e) {
      return WatchAdResult(success: false, error: e.toString());
    }
  }

  /// Dinamik kredi maliyetlerini getir (API'den)
  Future<CreditCostsResult> getCosts() async {
    try {
      final response = await _apiClient.get('/settings/costs');
      return CreditCostsResult.fromJson(response.data);
    } catch (e) {
      return CreditCostsResult(success: false, error: e.toString());
    }
  }
}

/// Kredi paketi modeli
class CreditPackage {
  final int id;
  final String name;
  final String? nameEn;
  final String? description;
  final int credits;
  final int bonusCredits;
  final int totalCredits;
  final double price;
  final String currency;
  final bool isPopular;
  final int discountPercent;

  CreditPackage({
    required this.id,
    required this.name,
    this.nameEn,
    this.description,
    required this.credits,
    this.bonusCredits = 0,
    required this.totalCredits,
    required this.price,
    required this.currency,
    this.isPopular = false,
    this.discountPercent = 0,
  });

  factory CreditPackage.fromJson(Map<String, dynamic> json) {
    return CreditPackage(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      nameEn: json['name_en'],
      description: json['description'],
      credits: json['credits'] is int ? json['credits'] : int.parse(json['credits'].toString()),
      bonusCredits: json['bonus_credits'] ?? 0,
      totalCredits: json['total_credits'] ?? json['credits'],
      price: json['price'] is double ? json['price'] : double.parse(json['price'].toString()),
      currency: json['currency'] ?? 'TRY',
      isPopular: json['is_popular'] == 1 || json['is_popular'] == true,
      discountPercent: json['discount_percent'] ?? 0,
    );
  }
}

/// Kredi işlemi modeli
class CreditTransaction {
  final int id;
  final int userId;
  final int amount;
  final int balanceAfter;
  final String type;
  final String action;
  final String? actionDescription;
  final String? referenceType;
  final int? referenceId;
  final DateTime createdAt;

  CreditTransaction({
    required this.id,
    required this.userId,
    required this.amount,
    required this.balanceAfter,
    required this.type,
    required this.action,
    this.actionDescription,
    this.referenceType,
    this.referenceId,
    required this.createdAt,
  });

  factory CreditTransaction.fromJson(Map<String, dynamic> json) {
    return CreditTransaction(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      amount: json['amount'] is int ? json['amount'] : int.parse(json['amount'].toString()),
      balanceAfter: json['balance_after'] is int ? json['balance_after'] : int.parse(json['balance_after'].toString()),
      type: json['type'] ?? '',
      action: json['action'] ?? '',
      actionDescription: json['action_description'],
      referenceType: json['reference_type'],
      referenceId: json['reference_id'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  bool get isEarning => amount > 0;
  
  String get displayAction {
    switch (action) {
      case 'send_message':
        return 'Mesaj gönderildi';
      case 'video_call':
        return 'Görüntülü arama';
      case 'audio_call':
        return 'Sesli arama';
      case 'purchase_credits':
        return 'Kredi satın alındı';
      case 'watch_ad':
        return 'Reklam izlendi';
      case 'view_photo':
        return 'Fotoğraf görüntülendi';
      case 'read_story':
        return 'Hikaye okundu';
      default:
        return actionDescription ?? action;
    }
  }
}

class CreditPackagesResult {
  final List<CreditPackage> packages;
  final bool success;
  final String? error;

  CreditPackagesResult({required this.packages, this.success = true, this.error});

  factory CreditPackagesResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return CreditPackagesResult(
      packages: (data['packages'] as List? ?? [])
          .map((p) => CreditPackage.fromJson(p))
          .toList(),
      success: json['success'] ?? true,
    );
  }
}

class PurchaseResult {
  final bool success;
  final int? purchaseId;
  final int? creditsAdded;
  final int? baseCredits;
  final int? bonusCredits;
  final int? newBalance;
  final String? error;

  PurchaseResult({
    required this.success,
    this.purchaseId,
    this.creditsAdded,
    this.baseCredits,
    this.bonusCredits,
    this.newBalance,
    this.error,
  });

  factory PurchaseResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return PurchaseResult(
      success: json['success'] ?? true,
      purchaseId: data['purchase_id'],
      creditsAdded: data['credits_added'],
      baseCredits: data['base_credits'],
      bonusCredits: data['bonus_credits'],
      newBalance: data['new_balance'],
      error: json['message'],
    );
  }
}

class CreditHistoryResult {
  final List<CreditTransaction> transactions;
  final int totalEarned;
  final int totalSpent;
  final bool success;
  final String? error;

  CreditHistoryResult({
    required this.transactions,
    this.totalEarned = 0,
    this.totalSpent = 0,
    this.success = true,
    this.error,
  });

  factory CreditHistoryResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    final stats = data['stats'] ?? {};
    return CreditHistoryResult(
      transactions: (data['transactions'] as List? ?? [])
          .map((t) => CreditTransaction.fromJson(t))
          .toList(),
      totalEarned: stats['total_earned'] ?? 0,
      totalSpent: stats['total_spent'] ?? 0,
      success: json['success'] ?? true,
    );
  }
}

class WatchAdResult {
  final bool success;
  final int creditsEarned;
  final int newBalance;
  final int remainingToday;
  final String? error;

  WatchAdResult({
    required this.success,
    this.creditsEarned = 0,
    this.newBalance = 0,
    this.remainingToday = 0,
    this.error,
  });

  factory WatchAdResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return WatchAdResult(
      success: json['success'] ?? true,
      creditsEarned: data['credits_earned'] ?? 0,
      newBalance: data['new_balance'] ?? 0,
      remainingToday: data['remaining_today'] ?? 0,
      error: json['message'],
    );
  }
}

/// Dinamik kredi maliyetleri sonucu
class CreditCostsResult {
  final bool success;
  final CreditCosts? costs;
  final String? error;

  CreditCostsResult({
    required this.success,
    this.costs,
    this.error,
  });

  factory CreditCostsResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return CreditCostsResult(
      success: json['success'] ?? true,
      costs: data['costs'] != null ? CreditCosts.fromJson(data['costs']) : null,
      error: json['message'],
    );
  }
}

/// Kredi maliyetleri (tüm kategoriler)
class CreditCosts {
  final MessageSendCosts messageSend;
  final MessageReadCosts messageRead;
  final CallCosts call;
  final ProfileCosts profile;
  final SocialCosts social;
  final GiftSettings gift;
  final AdSettings ad;
  final GeneralSettings general;

  CreditCosts({
    required this.messageSend,
    required this.messageRead,
    required this.call,
    required this.profile,
    required this.social,
    required this.gift,
    required this.ad,
    required this.general,
  });

  factory CreditCosts.fromJson(Map<String, dynamic> json) {
    return CreditCosts(
      messageSend: MessageSendCosts.fromJson(json['message_send'] ?? {}),
      messageRead: MessageReadCosts.fromJson(json['message_read'] ?? {}),
      call: CallCosts.fromJson(json['call'] ?? {}),
      profile: ProfileCosts.fromJson(json['profile'] ?? {}),
      social: SocialCosts.fromJson(json['social'] ?? {}),
      gift: GiftSettings.fromJson(json['gift'] ?? {}),
      ad: AdSettings.fromJson(json['ad'] ?? {}),
      general: GeneralSettings.fromJson(json['general'] ?? {}),
    );
  }
}

class MessageSendCosts {
  final int text;
  final int photo;
  final int audio;
  final int video;

  MessageSendCosts({this.text = 1, this.photo = 3, this.audio = 5, this.video = 8});

  factory MessageSendCosts.fromJson(Map<String, dynamic> json) {
    return MessageSendCosts(
      text: json['text'] ?? 1,
      photo: json['photo'] ?? 3,
      audio: json['audio'] ?? 5,
      video: json['video'] ?? 8,
    );
  }
}

class MessageReadCosts {
  final int photo;
  final int audio;
  final int video;

  MessageReadCosts({this.photo = 1, this.audio = 2, this.video = 3});

  factory MessageReadCosts.fromJson(Map<String, dynamic> json) {
    return MessageReadCosts(
      photo: json['photo'] ?? 1,
      audio: json['audio'] ?? 2,
      video: json['video'] ?? 3,
    );
  }
}

class CallCosts {
  final int videoStart;
  final int videoPerMinute;
  final int audioStart;
  final int audioPerMinute;

  CallCosts({
    this.videoStart = 10,
    this.videoPerMinute = 5,
    this.audioStart = 5,
    this.audioPerMinute = 3,
  });

  factory CallCosts.fromJson(Map<String, dynamic> json) {
    return CallCosts(
      videoStart: json['video_start'] ?? 10,
      videoPerMinute: json['video_per_minute'] ?? 5,
      audioStart: json['audio_start'] ?? 5,
      audioPerMinute: json['audio_per_minute'] ?? 3,
    );
  }
}

class ProfileCosts {
  final int updateBiography;
  final int readBiography;
  final int updateStory;
  final int readStory;
  final int viewStory;
  final int storyUpload;
  final int viewPhoto;
  final int addProfilePhoto;

  ProfileCosts({
    this.updateBiography = 10,
    this.readBiography = 3,
    this.updateStory = 15,
    this.readStory = 5,
    this.viewStory = 3,
    this.storyUpload = 20,
    this.viewPhoto = 2,
    this.addProfilePhoto = 5,
  });

  factory ProfileCosts.fromJson(Map<String, dynamic> json) {
    return ProfileCosts(
      updateBiography: json['update_biography'] ?? 10,
      readBiography: json['read_biography'] ?? 3,
      updateStory: json['update_story'] ?? 15,
      readStory: json['read_story'] ?? 5,
      viewStory: json['view_story'] ?? 3,
      storyUpload: json['story_upload'] ?? 20,
      viewPhoto: json['view_photo'] ?? 2,
      addProfilePhoto: json['add_profile_photo'] ?? 5,
    );
  }
}

class SocialCosts {
  final int likeProfile;
  final int swipeLike;
  final int matchSearch;
  final int superLike;
  final int dailyFreeSwipes;

  SocialCosts({this.likeProfile = 1, this.swipeLike = 1, this.matchSearch = 5, this.superLike = 10, this.dailyFreeSwipes = 10});

  factory SocialCosts.fromJson(Map<String, dynamic> json) {
    return SocialCosts(
      likeProfile: json['like_profile'] ?? 1,
      swipeLike: json['swipe_like'] ?? 1,
      matchSearch: json['match_search'] ?? 5,
      superLike: json['super_like'] ?? 10,
      dailyFreeSwipes: json['daily_free_swipes'] ?? 10,
    );
  }
}

class GiftSettings {
  final int minCredits;
  final int maxCredits;
  final int commissionPercent;

  GiftSettings({this.minCredits = 10, this.maxCredits = 500, this.commissionPercent = 20});

  factory GiftSettings.fromJson(Map<String, dynamic> json) {
    return GiftSettings(
      minCredits: json['min_credits'] ?? 10,
      maxCredits: json['max_credits'] ?? 500,
      commissionPercent: json['commission_percent'] ?? 20,
    );
  }
}

class AdSettings {
  final int reward;
  final int dailyLimit;
  final int cooldownSeconds;

  AdSettings({this.reward = 5, this.dailyLimit = 10, this.cooldownSeconds = 60});

  factory AdSettings.fromJson(Map<String, dynamic> json) {
    return AdSettings(
      reward: json['reward'] ?? 5,
      dailyLimit: json['daily_limit'] ?? 10,
      cooldownSeconds: json['cooldown_seconds'] ?? 60,
    );
  }
}

class GeneralSettings {
  final int welcomeCredits;
  final int maxMessageLength;

  GeneralSettings({this.welcomeCredits = 50, this.maxMessageLength = 160});

  factory GeneralSettings.fromJson(Map<String, dynamic> json) {
    return GeneralSettings(
      welcomeCredits: json['welcome_credits'] ?? 50,
      maxMessageLength: json['max_message_length'] ?? 160,
    );
  }
}
