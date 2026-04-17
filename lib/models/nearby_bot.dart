import 'package:equatable/equatable.dart';

/// Distance Model - Mesafe bilgisi
class Distance extends Equatable {
  final num value;
  final String unit; // 'km' or 'm'
  final String text; // '5 km' or '500 m'
  final double km;

  const Distance({
    required this.value,
    required this.unit,
    required this.text,
    required this.km,
  });

  factory Distance.fromJson(Map<String, dynamic> json) {
    return Distance(
      value: json['value'] as num,
      unit: json['unit'] as String,
      text: json['text'] as String,
      km: (json['km'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'unit': unit,
      'text': text,
      'km': km,
    };
  }

  /// Format distance for display
  String get displayText => text;

  /// Is nearby (less than 10km)
  bool get isNearby => km < 10;

  /// Is very close (less than 1km)
  bool get isVeryClose => km < 1;

  @override
  List<Object?> get props => [value, unit, text, km];
}

/// NearbyBot Model - Yakındaki bot bilgisi
class NearbyBot extends Equatable {
  final int id;
  final String nickname;
  final bool isOnline;
  final String? profilePhoto;
  final int age;
  final String? bio;
  final String? gender;
  final String? city;
  final String? district;
  final bool hasVideoCall;
  final bool hasAudioCall;
  final bool alreadyCalledVideo;
  final bool alreadyCalledAudio;
  final Distance distance;

  const NearbyBot({
    required this.id,
    required this.nickname,
    this.isOnline = false,
    this.profilePhoto,
    required this.age,
    this.bio,
    this.gender,
    this.city,
    this.district,
    this.hasVideoCall = false,
    this.hasAudioCall = false,
    this.alreadyCalledVideo = false,
    this.alreadyCalledAudio = false,
    required this.distance,
  });

  factory NearbyBot.fromJson(Map<String, dynamic> json) {
    return NearbyBot(
      id: json['id'] as int,
      nickname: json['nickname'] as String,
      isOnline: json['is_online'] == true || json['is_online'] == 1,
      profilePhoto: json['profile_photo'] as String?,
      age: (json['age'] as int?) ?? 0,
      bio: json['bio'] as String?,
      gender: json['gender'] as String?,
      city: json['city'] as String?,
      district: json['district'] as String?,
      hasVideoCall: json['has_video_call'] == true,
      hasAudioCall: json['has_audio_call'] == true,
      alreadyCalledVideo: json['already_called_video'] == true,
      alreadyCalledAudio: json['already_called_audio'] == true,
      distance: Distance.fromJson(json['distance'] as Map<String, dynamic>),
    );
  }

  /// Görüntülü arama butonu gösterilmeli mi?
  bool get canVideoCall => hasVideoCall && !alreadyCalledVideo;
  
  /// Sesli arama butonu gösterilmeli mi?
  bool get canAudioCall => hasAudioCall && !alreadyCalledAudio;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nickname': nickname,
      'is_online': isOnline,
      'profile_photo': profilePhoto,
      'age': age,
      'bio': bio,
      'gender': gender,
      'city': city,
      'district': district,
      'has_video_call': hasVideoCall,
      'has_audio_call': hasAudioCall,
      'already_called_video': alreadyCalledVideo,
      'already_called_audio': alreadyCalledAudio,
      'distance': distance.toJson(),
    };
  }

  /// Get full location text
  String get locationText {
    if (city != null && district != null) {
      return '$district, $city';
    } else if (city != null) {
      return city!;
    }
    return '';
  }

  /// Get profile photo URL
  String get profilePhotoUrl {
    if (profilePhoto == null || profilePhoto!.isEmpty) {
      return 'https://via.placeholder.com/150';
    }
    return profilePhoto!;
  }

  @override
  List<Object?> get props => [
        id,
        nickname,
        isOnline,
        profilePhoto,
        age,
        bio,
        gender,
        city,
        district,
        hasVideoCall,
        hasAudioCall,
        alreadyCalledVideo,
        alreadyCalledAudio,
        distance,
      ];
}

/// NearbyBotsResponse - API response wrapper
class NearbyBotsResponse {
  final List<NearbyBot> bots;
  final int total;

  const NearbyBotsResponse({
    required this.bots,
    required this.total,
  });

  factory NearbyBotsResponse.fromJson(Map<String, dynamic> json) {
    final botsJson = json['bots'] as List<dynamic>;
    return NearbyBotsResponse(
      bots: botsJson
          .map((e) => NearbyBot.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int,
    );
  }
}
