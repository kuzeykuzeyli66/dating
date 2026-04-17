/// DatingTP - Translation Service
/// API'den çevirileri çeker ve cache'ler
library;

import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:ui' as ui;
import '../core/constants/api_endpoints.dart';
import 'api_client.dart';

class TranslationService {
  static TranslationService? _instance;
  static TranslationService get instance => _instance ??= TranslationService._();
  
  TranslationService._();

  final ApiClient _apiClient = ApiClient();
  
  Map<String, String> _translations = {};
  String _currentLanguage = 'en';
  List<Map<String, dynamic>> _availableLanguages = [];

  String get currentLanguage => _currentLanguage;
  List<Map<String, dynamic>> get availableLanguages => _availableLanguages;
  bool get isRtl => _availableLanguages
      .where((l) => l['code'] == _currentLanguage)
      .map((l) => l['direction'] == 'rtl')
      .firstOrNull ?? false;

  /// Cihaz sistem dilini al
  String _getDeviceLanguage() {
    final locale = ui.PlatformDispatcher.instance.locale;
    return locale.languageCode;  // 'tr', 'en', 'de', 'ar' vb.
  }

  /// Cihaz dili destekleniyor mu? Destekleniyorsa kodu döndür
  String? _getSupportedDeviceLanguage() {
    final deviceLang = _getDeviceLanguage();
    return _availableLanguages
        .where((l) => l['code'] == deviceLang)
        .map((l) => l['code'] as String)
        .firstOrNull;
  }

  /// Mevcut dilleri yükle
  Future<void> loadLanguages() async {
    try {
      final response = await _apiClient.get('/settings/languages');
      if (response.data['success'] == true) {
        _availableLanguages = List<Map<String, dynamic>>.from(
          response.data['data'] ?? [],
        );
      }
    } catch (e) {
      // Default diller
      _availableLanguages = [
        {'code': 'tr', 'name': 'Turkish', 'native_name': 'Türkçe', 'direction': 'ltr', 'is_default': false},
        {'code': 'en', 'name': 'English', 'native_name': 'English', 'direction': 'ltr', 'is_default': true},
      ];
    }
  }

  /// Çevirileri yükle
  Future<void> loadTranslations(String languageCode) async {
    try {
      // Önce cache'den yükle
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = 'translations_$languageCode';
      final cached = prefs.getString(cacheKey);
      
      if (cached != null) {
        _translations = Map<String, String>.from(json.decode(cached));
        _currentLanguage = languageCode;
      }

      // API'den taze veri çek
      final response = await _apiClient.get('/settings/translations/$languageCode');
      if (response.data['success'] == true) {
        final data = response.data['data'];
        if (data is Map) {
          _translations = Map<String, String>.from(data);
          _currentLanguage = languageCode;
          
          // Cache'le
          await prefs.setString(cacheKey, json.encode(_translations));
          await prefs.setString('current_language', languageCode);
        }
      }
    } catch (e) {
      // Hata durumunda cache kullan
    }
  }

  /// Dil değiştir - Kullanıcı manuel seçtiğinde
  Future<void> setLanguage(String languageCode) async {
    if (languageCode == _currentLanguage) return;
    
    await loadTranslations(languageCode);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_language', languageCode);
    // Kullanıcı manuel seçti, bunu işaretle
    await prefs.setBool('manual_language_selected', true);
  }

  /// Kayıtlı dili yükle - Cihaz dili algılama ile
  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('current_language');
    final manualSelected = prefs.getBool('manual_language_selected') ?? false;
    
    // Cihaz dilini al
    final deviceLang = _getSupportedDeviceLanguage();
    
    if (manualSelected && savedLang != null) {
      // Kullanıcı manuel dil seçmiş, onu kullan
      await loadTranslations(savedLang);
    } else if (deviceLang != null) {
      // Cihaz dili destekleniyor, her zaman onu kullan
      await loadTranslations(deviceLang);
    } else {
      // Cihaz dili desteklenmiyor, sunucu varsayılanını kullan
      final serverDefault = _availableLanguages
          .where((l) => l['is_default'] == true)
          .map((l) => l['code'] as String)
          .firstOrNull ?? 'en';
      await loadTranslations(serverDefault);
    }
  }

  /// Çeviri getir
  String translate(String key, {Map<String, String>? params}) {
    String text = _translations[key] ?? key;
    
    // Parametre değiştirme: {name} -> değer
    if (params != null) {
      params.forEach((paramKey, value) {
        text = text.replaceAll('{$paramKey}', value);
      });
    }
    
    return text;
  }

  /// Kısa erişim için alias
  String tr(String key, {Map<String, String>? params}) => translate(key, params: params);

  /// Tüm çevirileri al (debug için)
  Map<String, String> get allTranslations => Map.unmodifiable(_translations);

  /// Cache temizle
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('translations_'));
    for (final key in keys) {
      await prefs.remove(key);
    }
    await prefs.remove('current_language');
    await prefs.remove('manual_language_selected');
  }
}

/// Global kolay erişim
TranslationService get translationService => TranslationService.instance;

/// Kısa çeviri fonksiyonu
String tr(String key, {Map<String, String>? params}) => 
    TranslationService.instance.translate(key, params: params);

/// Argümanlı çeviri fonksiyonu
String trArgs(String key, Map<String, String> args) => 
    TranslationService.instance.translate(key, params: args);

