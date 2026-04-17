import 'package:equatable/equatable.dart';

/// User Model - Backend users tablosu ile eşleşir
class User extends Equatable {
  final int id;
  final String type; // customer, bot, admin, superadmin
  final String? email;
  final String gender; // male, female
  final String nickname;
  final int? countryId;
  final int? cityId;
  final int? districtId;
  final int credits;
  final bool isOnline;
  final bool isVerified;
  final bool isBanned;
  final DateTime? lastOnlineAt;
  final DateTime createdAt;
  final UserProfile? profile;
  final List<UserPhoto> photos;
  final String? languageCode;

  const User({
    required this.id,
    required this.type,
    this.email,
    required this.gender,
    required this.nickname,
    this.countryId,
    this.cityId,
    this.districtId,
    this.credits = 0,
    this.isOnline = false,
    this.isVerified = false,
    this.isBanned = false,
    this.lastOnlineAt,
    required this.createdAt,
    this.profile,
    this.photos = const [],
    this.languageCode,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Parse photos array
    List<UserPhoto> photosList = [];
    if (json['photos'] != null) {
      photosList = (json['photos'] as List)
          .map((p) => UserPhoto.fromJson(p as Map<String, dynamic>))
          .toList();
    }
    
    return User(
      id: json['id'] as int,
      type: json['type'] as String,
      email: json['email'] as String?,
      gender: json['gender'] as String,
      nickname: json['nickname'] as String,
      countryId: json['country_id'] as int?,
      cityId: json['city_id'] as int?,
      districtId: json['district_id'] as int?,
      credits: (json['credits'] as int?) ?? 0,
      isOnline: (json['is_online'] == 1 || json['is_online'] == true),
      isVerified: (json['is_verified'] == 1 || json['is_verified'] == true),
      isBanned: (json['is_banned'] == 1 || json['is_banned'] == true),
      lastOnlineAt: json['last_online_at'] != null
          ? DateTime.parse(json['last_online_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      profile: json['profile'] != null
          ? UserProfile.fromJson(json['profile'] as Map<String, dynamic>)
          : null,
      photos: photosList,
      languageCode: json['language_code'] as String?,
    );
  }
  
  /// Get profile photo path - falls back to photos array if profile.profilePhoto is null
  String? get profilePhotoPath {
    // First try profile.profilePhoto
    if (profile?.profilePhoto != null && profile!.profilePhoto!.isNotEmpty) {
      return profile!.profilePhoto;
    }
    // Then try photos array - look for is_profile_photo: true first
    if (photos.isNotEmpty) {
      final profilePhoto = photos.where((p) => p.isProfilePhoto).firstOrNull;
      if (profilePhoto != null) return profilePhoto.filePath;
      // If no is_profile_photo, return first photo
      return photos.first.filePath;
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'email': email,
      'gender': gender,
      'nickname': nickname,
      'country_id': countryId,
      'city_id': cityId,
      'district_id': districtId,
      'credits': credits,
      'is_online': isOnline,
      'is_verified': isVerified,
      'is_banned': isBanned,
      'last_online_at': lastOnlineAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'profile': profile?.toJson(),
      'language_code': languageCode,
    };
  }

  User copyWith({
    int? id,
    String? type,
    String? email,
    String? gender,
    String? nickname,
    int? countryId,
    int? cityId,
    int? districtId,
    int? credits,
    bool? isOnline,
    bool? isVerified,
    bool? isBanned,
    DateTime? lastOnlineAt,
    DateTime? createdAt,
    UserProfile? profile,
    List<UserPhoto>? photos,
    String? languageCode,
  }) {
    return User(
      id: id ?? this.id,
      type: type ?? this.type,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      nickname: nickname ?? this.nickname,
      countryId: countryId ?? this.countryId,
      cityId: cityId ?? this.cityId,
      districtId: districtId ?? this.districtId,
      credits: credits ?? this.credits,
      isOnline: isOnline ?? this.isOnline,
      isVerified: isVerified ?? this.isVerified,
      isBanned: isBanned ?? this.isBanned,
      lastOnlineAt: lastOnlineAt ?? this.lastOnlineAt,
      createdAt: createdAt ?? this.createdAt,
      profile: profile ?? this.profile,
      photos: photos ?? this.photos,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  bool get isCustomer => type == 'customer';
  bool get isBot => type == 'bot';
  bool get isAdmin => type == 'admin' || type == 'superadmin';
  bool get isSuperadmin => type == 'superadmin';
  bool get isMale => gender == 'male';
  bool get isFemale => gender == 'female';

  @override
  List<Object?> get props => [
        id,
        type,
        email,
        gender,
        nickname,
        countryId,
        cityId,
        districtId,
        credits,
        isOnline,
        isVerified,
        isBanned,
        lastOnlineAt,
        createdAt,
        profile,
        photos,
        languageCode,
      ];
}

/// User Profile Model - Backend user_profiles tablosu ile eşleşir
class UserProfile extends Equatable {
  final String? biography;
  final String? interestingStory;
  final int storyPreviewLimit;
  final String? profilePhoto;
  final String? videoCallFile;
  final String? audioCallFile;

  const UserProfile({
    this.biography,
    this.interestingStory,
    this.storyPreviewLimit = 350,
    this.profilePhoto,
    this.videoCallFile,
    this.audioCallFile,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      biography: json['biography'] as String?,
      interestingStory: json['interesting_story'] as String?,
      storyPreviewLimit: (json['story_preview_limit'] as int?) ?? 350,
      profilePhoto: json['profile_photo'] as String?,
      videoCallFile: json['video_call_file'] as String?,
      audioCallFile: json['audio_call_file'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'biography': biography,
      'interesting_story': interestingStory,
      'story_preview_limit': storyPreviewLimit,
      'profile_photo': profilePhoto,
      'video_call_file': videoCallFile,
      'audio_call_file': audioCallFile,
    };
  }

  bool get hasVideoCall => videoCallFile != null && videoCallFile!.isNotEmpty;
  bool get hasAudioCall => audioCallFile != null && audioCallFile!.isNotEmpty;
  bool get hasProfilePhoto => profilePhoto != null && profilePhoto!.isNotEmpty;

  @override
  List<Object?> get props => [
        biography,
        interestingStory,
        storyPreviewLimit,
        profilePhoto,
        videoCallFile,
        audioCallFile,
      ];
}

/// User Photo Model - photos array'inden gelen fotoğraf bilgisi
class UserPhoto extends Equatable {
  final int id;
  final bool isProfilePhoto;
  final int sortOrder;
  final String? filePath;
  final bool isLocked;

  const UserPhoto({
    required this.id,
    this.isProfilePhoto = false,
    this.sortOrder = 0,
    this.filePath,
    this.isLocked = false,
  });

  factory UserPhoto.fromJson(Map<String, dynamic> json) {
    return UserPhoto(
      id: json['id'] as int,
      isProfilePhoto: json['is_profile_photo'] == true || json['is_profile_photo'] == 1,
      sortOrder: (json['sort_order'] as int?) ?? 0,
      filePath: json['file_path'] as String?,
      isLocked: json['is_locked'] == true || json['is_locked'] == 1,
    );
  }

  @override
  List<Object?> get props => [id, isProfilePhoto, sortOrder, filePath, isLocked];
}
