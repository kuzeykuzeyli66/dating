import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';

/// Secure Storage Service - Token ve hassas veri yönetimi
/// Web'de SharedPreferences, mobilde FlutterSecureStorage kullanır
class StorageService {
  static StorageService? _instance;
  FlutterSecureStorage? _secureStorage;
  late final SharedPreferences _prefs;
  bool _initialized = false;

  StorageService._();

  static StorageService get instance {
    _instance ??= StorageService._();
    return _instance!;
  }

  Future<void> init() async {
    if (_initialized) return;

    _prefs = await SharedPreferences.getInstance();

    if (!kIsWeb) {
      _secureStorage = const FlutterSecureStorage(
        aOptions: AndroidOptions(
          encryptedSharedPreferences: true,
        ),
      );
    }
    _initialized = true;
  }

  // ===========================================
  // TOKEN STORAGE
  // Web: SharedPreferences, Mobile: SecureStorage
  // ===========================================

  Future<void> saveAccessToken(String token) async {
    if (kIsWeb) {
      await _prefs.setString(AppConstants.accessTokenKey, token);
    } else {
      await _secureStorage!.write(
        key: AppConstants.accessTokenKey,
        value: token,
      );
    }
  }

  Future<String?> getAccessToken() async {
    if (kIsWeb) {
      return _prefs.getString(AppConstants.accessTokenKey);
    }
    return await _secureStorage!.read(key: AppConstants.accessTokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    if (kIsWeb) {
      await _prefs.setString(AppConstants.refreshTokenKey, token);
    } else {
      await _secureStorage!.write(
        key: AppConstants.refreshTokenKey,
        value: token,
      );
    }
  }

  Future<String?> getRefreshToken() async {
    if (kIsWeb) {
      return _prefs.getString(AppConstants.refreshTokenKey);
    }
    return await _secureStorage!.read(key: AppConstants.refreshTokenKey);
  }

  Future<void> clearTokens() async {
    if (kIsWeb) {
      await _prefs.remove(AppConstants.accessTokenKey);
      await _prefs.remove(AppConstants.refreshTokenKey);
    } else {
      await _secureStorage!.delete(key: AppConstants.accessTokenKey);
      await _secureStorage!.delete(key: AppConstants.refreshTokenKey);
    }
  }

  Future<bool> hasTokens() async {
    final accessToken = await getAccessToken();
    return accessToken != null && accessToken.isNotEmpty;
  }

  // ===========================================
  // SHARED PREFERENCES (User data, settings)
  // ===========================================

  Future<void> saveUserData(Map<String, dynamic> userData) async {
    await _prefs.setString(AppConstants.userDataKey, jsonEncode(userData));
  }

  Map<String, dynamic>? getUserData() {
    final data = _prefs.getString(AppConstants.userDataKey);
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  Future<void> clearUserData() async {
    await _prefs.remove(AppConstants.userDataKey);
  }

  // Language
  Future<void> saveLanguage(String languageCode) async {
    await _prefs.setString(AppConstants.languageKey, languageCode);
  }

  String getLanguage() {
    return _prefs.getString(AppConstants.languageKey) ?? 'tr';
  }

  // Theme
  Future<void> saveTheme(String theme) async {
    await _prefs.setString(AppConstants.themeKey, theme);
  }

  String getTheme() {
    return _prefs.getString(AppConstants.themeKey) ?? 'dark';
  }

  // Generic methods
  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }

  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  Future<void> setInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  int? getInt(String key) {
    return _prefs.getInt(key);
  }

  // Clear all
  Future<void> clearAll() async {
    if (!kIsWeb && _secureStorage != null) {
      await _secureStorage!.deleteAll();
    }
    await _prefs.clear();
  }
}
