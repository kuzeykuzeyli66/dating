/// DatingTP - Call Service
/// Arama geçmişi ve arama başlatma
library;

import 'package:dio/dio.dart';
import '../core/constants/api_endpoints.dart';
import 'api_client.dart';
import 'translation_service.dart';

class CallService {
  final ApiClient _apiClient = ApiClient();

  /// Arama geçmişi
  Future<CallHistoryResult> getHistory({
    int page = 1,
    int perPage = 20,
    String? callType,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page,
        'per_page': perPage,
      };
      if (callType != null) {
        queryParams['type'] = callType;
      }

      final response = await _apiClient.get(
        ApiEndpoints.callHistory,
        queryParameters: queryParams,
      );
      return CallHistoryResult.fromJson(response.data);
    } catch (e) {
      return CallHistoryResult(calls: [], success: false, error: e.toString());
    }
  }

  /// Arama başlat
  Future<InitiateCallResult> initiateCall({
    required int botId,
    required String callType,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.callInitiate,
        data: {
          'bot_id': botId,
          'call_type': callType,
        },
      );
      return InitiateCallResult.fromJson(response.data);
    } on DioException catch (e) {
      // Backend'den gelen hata mesajını al (ör: "Yetersiz kredi...")
      final data = e.response?.data;
      String errorMsg;
      if (data is Map && data['message'] != null) {
        errorMsg = data['message'];
      } else {
        errorMsg = tr('calls.call_failed');
      }
      return InitiateCallResult(success: false, error: errorMsg);
    } catch (e) {
      return InitiateCallResult(success: false, error: e.toString());
    }
  }

  /// Arama sonlandır - gerçek süreye göre dakika maliyetini hesaplar + bot_call_blocks kaydı oluşturur
  Future<EndCallResult> endCall(int callId, {int durationSeconds = 0}) async {
    try {
      final response = await _apiClient.post('/calls/$callId/end', data: {
        'duration_seconds': durationSeconds,
      });
      return EndCallResult.fromJson(response.data);
    } catch (e) {
      return EndCallResult(success: false, error: e.toString());
    }
  }

  /// Arama detayı
  Future<CallRecord?> getCallDetail(int callId) async {
    try {
      final response = await _apiClient.get(ApiEndpoints.callDetail(callId));
      if (response.data['success'] == true) {
        return CallRecord.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}

/// Arama kaydı modeli
class CallRecord {
  final int id;
  final int customerId;
  final int botId;
  final String callType;
  final int durationSeconds;
  final int creditsSpent;
  final DateTime createdAt;
  
  // Bot bilgileri
  final String? botNickname;
  final String? botGender;
  final String? botPhoto;

  CallRecord({
    required this.id,
    required this.customerId,
    required this.botId,
    required this.callType,
    required this.durationSeconds,
    required this.creditsSpent,
    required this.createdAt,
    this.botNickname,
    this.botGender,
    this.botPhoto,
  });

  factory CallRecord.fromJson(Map<String, dynamic> json) {
    return CallRecord(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      customerId: json['customer_id'] is int ? json['customer_id'] : int.parse(json['customer_id'].toString()),
      botId: json['bot_id'] is int ? json['bot_id'] : int.parse(json['bot_id'].toString()),
      callType: json['call_type'] ?? 'video',
      durationSeconds: json['duration_seconds'] is int ? json['duration_seconds'] : int.parse(json['duration_seconds'].toString()),
      creditsSpent: json['credits_spent'] is int ? json['credits_spent'] : int.parse(json['credits_spent'].toString()),
      createdAt: DateTime.parse(json['created_at']),
      botNickname: json['bot_nickname'],
      botGender: json['bot_gender'],
      botPhoto: json['bot_photo'],
    );
  }

  bool get isVideoCall => callType == 'video';
  
  String get formattedDuration {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    return '${minutes}:${seconds.toString().padLeft(2, '0')}';
  }
}

/// Arama istatistikleri
class CallStats {
  final int totalCalls;
  final int videoCalls;
  final int audioCalls;
  final int totalDurationSeconds;
  final int totalCreditsSpent;

  CallStats({
    required this.totalCalls,
    required this.videoCalls,
    required this.audioCalls,
    required this.totalDurationSeconds,
    required this.totalCreditsSpent,
  });

  factory CallStats.fromJson(Map<String, dynamic> json) {
    return CallStats(
      totalCalls: json['total_calls'] ?? 0,
      videoCalls: json['video_calls'] ?? 0,
      audioCalls: json['audio_calls'] ?? 0,
      totalDurationSeconds: json['total_duration_seconds'] ?? 0,
      totalCreditsSpent: json['total_credits_spent'] ?? 0,
    );
  }
  
  String get formattedTotalDuration {
    final hours = totalDurationSeconds ~/ 3600;
    final minutes = (totalDurationSeconds % 3600) ~/ 60;
    if (hours > 0) {
      return tr('calls.duration_hours_min', params: {'hour': '$hours', 'min': '$minutes'});
    }
    return tr('calls.duration_min', params: {'min': '$minutes'});
  }
}

class CallHistoryResult {
  final List<CallRecord> calls;
  final CallStats? stats;
  final bool success;
  final String? error;

  CallHistoryResult({
    required this.calls,
    this.stats,
    this.success = true,
    this.error,
  });

  factory CallHistoryResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return CallHistoryResult(
      calls: (data['calls'] as List? ?? [])
          .map((c) => CallRecord.fromJson(c))
          .toList(),
      stats: data['stats'] != null ? CallStats.fromJson(data['stats']) : null,
      success: json['success'] ?? true,
    );
  }
}

class InitiateCallResult {
  final bool success;
  final int? callId;
  final String? callType;
  final int? durationSeconds;
  final String? mediaFile;
  final int? creditsSpent;
  final int? remainingCredits;
  final String? error;

  InitiateCallResult({
    required this.success,
    this.callId,
    this.callType,
    this.durationSeconds,
    this.mediaFile,
    this.creditsSpent,
    this.remainingCredits,
    this.error,
  });

  factory InitiateCallResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return InitiateCallResult(
      success: json['success'] ?? true,
      callId: data['call_id'] != null ? int.tryParse(data['call_id'].toString()) : null,
      callType: data['call_type'],
      durationSeconds: data['duration_seconds'] != null ? int.tryParse(data['duration_seconds'].toString()) : null,
      mediaFile: data['media_file'],
      creditsSpent: data['credits_spent'] != null ? int.tryParse(data['credits_spent'].toString()) : null,
      remainingCredits: data['remaining_credits'] != null ? int.tryParse(data['remaining_credits'].toString()) : null,
      error: json['message'],
    );
  }
}

/// Arama sonlandırma sonucu
class EndCallResult {
  final bool success;
  final bool? blocked;
  final int? totalCost;
  final int? remainingCredits;
  final String? message;
  final String? error;

  EndCallResult({
    required this.success,
    this.blocked,
    this.totalCost,
    this.remainingCredits,
    this.message,
    this.error,
  });

  factory EndCallResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return EndCallResult(
      success: json['success'] ?? true,
      blocked: data['blocked'],
      totalCost: data['total_cost'] != null ? int.tryParse(data['total_cost'].toString()) : null,
      remainingCredits: data['remaining_credits'] != null ? int.tryParse(data['remaining_credits'].toString()) : null,
      message: data['message'] ?? json['message'],
      error: json['message'],
    );
  }
}
