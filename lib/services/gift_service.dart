import 'package:dio/dio.dart';
import 'api_client.dart';

/// Hediye modeli
class GiftItem {
  final int id;
  final String name;
  final String? nameEn;
  final String emoji;
  final String animationType; // lottie, gif, png
  final String? animationUrl;
  final int creditsCost;
  final String category;
  final bool isAnimated;

  GiftItem({
    required this.id,
    required this.name,
    this.nameEn,
    required this.emoji,
    required this.animationType,
    this.animationUrl,
    required this.creditsCost,
    required this.category,
    required this.isAnimated,
  });

  factory GiftItem.fromJson(Map<String, dynamic> json) {
    return GiftItem(
      id: json['id'],
      name: json['name'],
      nameEn: json['name_en'],
      emoji: json['emoji'] ?? '🎁',
      animationType: json['animation_type'] ?? 'png',
      animationUrl: json['animation_url'],
      creditsCost: json['credits_cost'] ?? 10,
      category: json['category'] ?? 'general',
      isAnimated: json['is_animated'] == 1 || json['is_animated'] == true,
    );
  }
}

/// Kategori modeli
class GiftCategory {
  final String key;
  final String name;

  GiftCategory({required this.key, required this.name});

  factory GiftCategory.fromJson(Map<String, dynamic> json) {
    return GiftCategory(
      key: json['category'],
      name: json['category_name'] ?? json['category'],
    );
  }
}

/// Gönderilmiş hediye modeli
class SentGift {
  final int id;
  final int giftItemId;
  final String giftName;
  final String emoji;
  final String? animationType;
  final String? animationUrl;
  final int creditsSent;
  final int creditsReceived;
  final String receiverNickname;
  final String? receiverPhoto;
  final DateTime createdAt;

  SentGift({
    required this.id,
    required this.giftItemId,
    required this.giftName,
    required this.emoji,
    this.animationType,
    this.animationUrl,
    required this.creditsSent,
    required this.creditsReceived,
    required this.receiverNickname,
    this.receiverPhoto,
    required this.createdAt,
  });

  factory SentGift.fromJson(Map<String, dynamic> json) {
    return SentGift(
      id: json['id'],
      giftItemId: json['gift_item_id'] ?? 0,
      giftName: json['gift_name'] ?? json['item_name'] ?? 'Hediye',
      emoji: json['gift_emoji'] ?? json['item_emoji'] ?? '🎁',
      animationType: json['animation_type'],
      animationUrl: json['animation_url'],
      creditsSent: json['credits_sent'] ?? 0,
      creditsReceived: json['credits_received'] ?? 0,
      receiverNickname: json['receiver_nickname'] ?? '',
      receiverPhoto: json['receiver_photo'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }
}

/// Hediye servisi
class GiftService {
  final ApiClient _api;

  GiftService(this._api);

  /// Hediye kataloğunu getir
  Future<Map<String, dynamic>> getCatalog({String? category}) async {
    try {
      final params = <String, dynamic>{};
      if (category != null) params['category'] = category;

      final response = await _api.get('/gifts/catalog', queryParameters: params);
      
      final data = response.data['data'];
      final categories = (data['categories'] as List?)
          ?.map((c) => GiftCategory.fromJson(c))
          .toList() ?? [];
      final gifts = (data['gifts'] as List?)
          ?.map((g) => GiftItem.fromJson(g))
          .toList() ?? [];

      return {
        'categories': categories,
        'gifts': gifts,
      };
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  /// Hediye gönder
  Future<Map<String, dynamic>> sendGift({
    required int receiverId,
    required int giftItemId,
    int? conversationId,
  }) async {
    try {
      final response = await _api.post('/gifts/send', data: {
        'receiver_id': receiverId,
        'gift_item_id': giftItemId,
        if (conversationId != null) 'conversation_id': conversationId,
      });

      return response.data['data'];
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  /// Gönderilen hediyeleri getir
  Future<List<SentGift>> getSentGifts({int page = 1, int perPage = 20}) async {
    try {
      final response = await _api.get('/gifts/sent', queryParameters: {
        'page': page,
        'per_page': perPage,
      });

      final data = response.data['data'] as List? ?? [];
      return data.map((g) => SentGift.fromJson(g)).toList();
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  /// Alınan hediyeleri getir
  Future<List<SentGift>> getReceivedGifts({int page = 1, int perPage = 20}) async {
    try {
      final response = await _api.get('/gifts/received', queryParameters: {
        'page': page,
        'per_page': perPage,
      });

      final data = response.data['data'] as List? ?? [];
      return data.map((g) => SentGift.fromJson(g)).toList();
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  String _parseError(DioException e) {
    if (e.response?.statusCode == 402) {
      return 'Yetersiz kredi';
    }
    return e.response?.data?['message'] ?? 'Bağlantı hatası';
  }
}
