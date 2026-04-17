import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../services/user_service.dart';
import 'dart:io' show Platform;

/// Auth State
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? error;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,
    );
  }

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.loading;
}

/// Auth Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final StorageService _storage = StorageService.instance;

  AuthNotifier() : super(const AuthState()) {
    // UI ilk frame'de render olsun, sonra auth kontrolü yapsın
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthStatus();
    });
  }

  /// Uygulama başlangıcında auth durumunu kontrol et
  Future<void> _checkAuthStatus() async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      final hasTokens = await _authService.isLoggedIn();
      
      if (hasTokens) {
        // Token var, user bilgisini al
        final user = await _authService.getCurrentUser();
        
        if (user != null) {
          state = state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
          );
          _syncLanguage(); // Dili senkronize et
        } else {
          // Token geçersiz
          await _authService.logout();
          state = state.copyWith(status: AuthStatus.unauthenticated);
        }
      } else {
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: e.toString(),
      );
    }
  }

  /// Login
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);

    final result = await _authService.login(
      email: email,
      password: password,
    );

    if (result.isSuccess && result.user != null) {
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: result.user,
      );
      _syncLanguage(); // Dili senkronize et
    } else {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: result.message,
      );
    }

    return result;
  }

  /// Register
  Future<AuthResult> register({
    required String email,
    required String password,
    required String passwordConfirmation,
    required String nickname,
    required String gender,
    required int countryId,
    required int cityId,
    int? districtId,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);

    final result = await _authService.register(
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      nickname: nickname,
      gender: gender,
      countryId: countryId,
      cityId: cityId,
      districtId: districtId,
    );

    if (result.isSuccess && result.user != null) {
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: result.user,
      );
      _syncLanguage(); // Dili senkronize et
    } else {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: result.message,
      );
    }

    return result;
  }

  /// Logout
  Future<void> logout() async {
    await _authService.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Refresh user data
  Future<void> refreshUser() async {
    if (!state.isAuthenticated) return;

    final user = await _authService.getCurrentUser();
    if (user != null) {
      state = state.copyWith(user: user);
    }
  }

  /// Update credits locally (after spending)
  void updateCredits(int newCredits) {
    if (state.user != null) {
      state = state.copyWith(
        user: state.user!.copyWith(credits: newCredits),
      );
    }
  }

  /// Telefon dilini sunucuyla eşle
  Future<void> _syncLanguage() async {
    try {
      final lang = Platform.localeName.split('_')[0];
      // Sadece 5 karaktere kadar izin ver (güvenlik için)
      if (lang.length <= 5) {
        await _userService.updateProfile(languageCode: lang);
      }
    } catch (e) {
      // Sessiz hata
    }
  }
}

/// Providers
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

/// Current user provider
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});

/// Is authenticated provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});

/// Auth status provider
final authStatusProvider = Provider<AuthStatus>((ref) {
  return ref.watch(authProvider).status;
});
