/// DatingTP - Language Provider
/// Dil durumu için Riverpod provider
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/translation_service.dart';

/// Dil değişikliklerini dinlemek için StateNotifier
class LanguageNotifier extends StateNotifier<LanguageState> {
  LanguageNotifier() : super(LanguageState.initial());

  /// Dilleri ve çevirileri başlat
  Future<void> initialize() async {
    state = state.copyWith(isLoading: true);
    
    try {
      await translationService.loadLanguages();
      await translationService.loadSavedLanguage();
      
      state = state.copyWith(
        isLoading: false,
        currentLanguage: translationService.currentLanguage,
        availableLanguages: translationService.availableLanguages,
        isRtl: translationService.isRtl,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Dil değiştir
  Future<void> setLanguage(String languageCode) async {
    if (languageCode == state.currentLanguage) return;
    
    state = state.copyWith(isLoading: true);
    
    await translationService.setLanguage(languageCode);
    
    state = state.copyWith(
      isLoading: false,
      currentLanguage: languageCode,
      isRtl: translationService.isRtl,
    );
  }

  /// Çevirileri yeniden yükle
  Future<void> refreshTranslations() async {
    state = state.copyWith(isLoading: true);
    await translationService.loadTranslations(state.currentLanguage);
    state = state.copyWith(isLoading: false);
  }
}

/// Dil durumu
class LanguageState {
  final bool isLoading;
  final String currentLanguage;
  final List<Map<String, dynamic>> availableLanguages;
  final bool isRtl;

  const LanguageState({
    required this.isLoading,
    required this.currentLanguage,
    required this.availableLanguages,
    required this.isRtl,
  });

  factory LanguageState.initial() => const LanguageState(
        isLoading: true,
        currentLanguage: 'tr',
        availableLanguages: [],
        isRtl: false,
      );

  LanguageState copyWith({
    bool? isLoading,
    String? currentLanguage,
    List<Map<String, dynamic>>? availableLanguages,
    bool? isRtl,
  }) {
    return LanguageState(
      isLoading: isLoading ?? this.isLoading,
      currentLanguage: currentLanguage ?? this.currentLanguage,
      availableLanguages: availableLanguages ?? this.availableLanguages,
      isRtl: isRtl ?? this.isRtl,
    );
  }
}

/// Ana provider
final languageProvider = StateNotifierProvider<LanguageNotifier, LanguageState>(
  (ref) => LanguageNotifier(),
);

/// Kısayol getter'lar
final currentLanguageProvider = Provider<String>(
  (ref) => ref.watch(languageProvider).currentLanguage,
);

final availableLanguagesProvider = Provider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(languageProvider).availableLanguages,
);

final isRtlProvider = Provider<bool>(
  (ref) => ref.watch(languageProvider).isRtl,
);
