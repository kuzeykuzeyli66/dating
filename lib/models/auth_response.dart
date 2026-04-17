import 'package:equatable/equatable.dart';

/// Auth Response Model - Backend AuthController response ile eşleşir
class AuthResponse extends Equatable {
  final User user;
  final String accessToken;
  final String refreshToken;
  final String tokenType;

  const AuthResponse({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
    this.tokenType = 'Bearer',
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      tokenType: (json['token_type'] as String?) ?? 'Bearer',
    );
  }

  @override
  List<Object?> get props => [user, accessToken, refreshToken, tokenType];
}

/// User Model Import
class User extends Equatable {
  final int id;
  final String type;
  final String? email;
  final String gender;
  final String nickname;
  final int? countryId;
  final int? cityId;
  final int? districtId;
  final int credits;
  final bool isOnline;
  final bool isVerified;
  final DateTime createdAt;
  final UserProfile? profile;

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
    required this.createdAt,
    this.profile,
  });

  factory User.fromJson(Map<String, dynamic> json) {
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
      isOnline: json['is_online'] == 1 || json['is_online'] == true,
      isVerified: json['is_verified'] == 1 || json['is_verified'] == true,
      createdAt: DateTime.parse(json['created_at'] as String),
      profile: json['profile'] != null
          ? UserProfile.fromJson(json['profile'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [id, type, email, gender, nickname, credits];
}

/// User Profile
class UserProfile extends Equatable {
  final String? biography;
  final String? interestingStory;
  final String? profilePhoto;

  const UserProfile({
    this.biography,
    this.interestingStory,
    this.profilePhoto,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      biography: json['biography'] as String?,
      interestingStory: json['interesting_story'] as String?,
      profilePhoto: json['profile_photo'] as String?,
    );
  }

  @override
  List<Object?> get props => [biography, interestingStory, profilePhoto];
}
