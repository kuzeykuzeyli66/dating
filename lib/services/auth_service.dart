import '../core/constants/api_endpoints.dart';
import '../models/user.dart';
import 'api_client.dart';
import 'storage_service.dart';

/// Auth Service - PHP AuthController ile eşleşir
/// Register, Login, Logout, Refresh, Password Reset, Email Verification
class AuthService {
  final ApiClient _api = ApiClient.instance;
  final StorageService _storage = StorageService.instance;

  // ===========================================
  // REGISTER - POST /auth/register
  // ===========================================
  
  /// Yeni kullanıcı kaydı
  /// Backend: AuthController::register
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
    try {
      final response = await _api.post(
        ApiEndpoints.authRegister,
        data: {
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'nickname': nickname,
          'gender': gender,
          'country_id': countryId,
          'city_id': cityId,
          if (districtId != null) 'district_id': districtId,
        },
      );

      if (response.data['success'] == true) {
        final data = response.data['data'];
        
        // Token'ları kaydet
        await _storage.saveAccessToken(data['access_token']);
        await _storage.saveRefreshToken(data['refresh_token']);
        
        // Kullanıcı verisini kaydet
        await _storage.saveUserData(data['user']);
        
        final user = User.fromJson(data['user']);
        return AuthResult.success(user);
      } else {
        return AuthResult.error(
          response.data['message'] ?? 'Registration failed',
          errors: _parseErrors(response.data['errors']),
        );
      }
    } catch (e) {
      return AuthResult.error(_handleError(e));
    }
  }

  // ===========================================
  // LOGIN - POST /auth/login
  // ===========================================
  
  /// Kullanıcı girişi
  /// Backend: AuthController::login
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _api.post(
        ApiEndpoints.authLogin,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.data['success'] == true) {
        final data = response.data['data'];

        print('DEBUG LOGIN: access_token exists=${data['access_token'] != null}');

        // Token'ları kaydet
        await _storage.saveAccessToken(data['access_token']);
        await _storage.saveRefreshToken(data['refresh_token']);

        // Kayıt doğrula
        final savedToken = await _storage.getAccessToken();
        print('DEBUG LOGIN: saved token read back=${savedToken != null ? "OK" : "NULL!"}');

        // Kullanıcı verisini kaydet
        await _storage.saveUserData(data['user']);

        final user = User.fromJson(data['user']);
        return AuthResult.success(user);
      } else {
        return AuthResult.error(
          response.data['message'] ?? 'Login failed',
        );
      }
    } catch (e) {
      return AuthResult.error(_handleError(e));
    }
  }

  // ===========================================
  // LOGOUT - POST /auth/logout
  // ===========================================
  
  /// Çıkış yap
  /// Backend: AuthController::logout
  Future<bool> logout() async {
    try {
      await _api.post(ApiEndpoints.authLogout);
    } catch (e) {
      // Logout API hatası olsa bile local temizlik yap
    }
    
    // Her durumda token'ları ve user data'yı temizle
    await _storage.clearTokens();
    await _storage.clearUserData();
    return true;
  }

  // ===========================================
  // GET CURRENT USER - GET /auth/me
  // ===========================================
  
  /// Mevcut kullanıcı bilgisi
  /// Backend: AuthController::me
  Future<User?> getCurrentUser() async {
    try {
      final response = await _api.get(ApiEndpoints.authMe);
      
      if (response.data['success'] == true) {
        final user = User.fromJson(response.data['data']);
        await _storage.saveUserData(response.data['data']);
        return user;
      }
    } catch (e) {
      // Token geçersiz veya süresi dolmuş
    }
    return null;
  }

  // ===========================================
  // FORGOT PASSWORD - POST /auth/forgot-password
  // ===========================================
  
  /// Şifre sıfırlama isteği
  /// Backend: AuthController::forgotPassword
  Future<AuthResult> forgotPassword({required String email}) async {
    try {
      final response = await _api.post(
        ApiEndpoints.authForgotPassword,
        data: {'email': email},
      );

      if (response.data['success'] == true) {
        return AuthResult.successMessage(
          response.data['message'] ?? 'Password reset link sent',
        );
      } else {
        return AuthResult.error(response.data['message'] ?? 'Request failed');
      }
    } catch (e) {
      return AuthResult.error(_handleError(e));
    }
  }

  // ===========================================
  // RESET PASSWORD - POST /auth/reset-password
  // ===========================================
  
  /// Şifre sıfırlama
  /// Backend: AuthController::resetPassword
  Future<AuthResult> resetPassword({
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _api.post(
        ApiEndpoints.authResetPassword,
        data: {
          'token': token,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

      if (response.data['success'] == true) {
        return AuthResult.successMessage(
          response.data['message'] ?? 'Password reset successful',
        );
      } else {
        return AuthResult.error(response.data['message'] ?? 'Reset failed');
      }
    } catch (e) {
      return AuthResult.error(_handleError(e));
    }
  }

  // ===========================================
  // VERIFY EMAIL - POST /auth/verify-email
  // ===========================================
  
  /// E-posta doğrulama
  /// Backend: AuthController::verifyEmail
  Future<AuthResult> verifyEmail({required String token}) async {
    try {
      final response = await _api.post(
        ApiEndpoints.authVerifyEmail,
        data: {'token': token},
      );

      if (response.data['success'] == true) {
        return AuthResult.successMessage('Email verified successfully');
      } else {
        return AuthResult.error(response.data['message'] ?? 'Verification failed');
      }
    } catch (e) {
      return AuthResult.error(_handleError(e));
    }
  }

  // ===========================================
  // RESEND VERIFICATION - POST /auth/resend-verification
  // ===========================================
  
  /// Doğrulama e-postasını tekrar gönder
  /// Backend: AuthController::resendVerification
  Future<AuthResult> resendVerification() async {
    try {
      final response = await _api.post(ApiEndpoints.authResendVerification);

      if (response.data['success'] == true) {
        return AuthResult.successMessage('Verification email sent');
      } else {
        return AuthResult.error(response.data['message'] ?? 'Request failed');
      }
    } catch (e) {
      return AuthResult.error(_handleError(e));
    }
  }

  // ===========================================
  // HELPER METHODS
  // ===========================================

  /// Oturum kontrolü
  Future<bool> isLoggedIn() async {
    return await _storage.hasTokens();
  }

  /// Local'deki user data
  User? getCachedUser() {
    final data = _storage.getUserData();
    if (data == null) return null;
    return User.fromJson(data);
  }

  Map<String, List<String>>? _parseErrors(dynamic errors) {
    if (errors == null) return null;
    if (errors is Map<String, dynamic>) {
      return errors.map((key, value) {
        if (value is List) {
          return MapEntry(key, value.map((e) => e.toString()).toList());
        }
        return MapEntry(key, [value.toString()]);
      });
    }
    return null;
  }

  String _handleError(dynamic e) {
    if (e.toString().contains('Connection')) {
      return 'Bağlantı hatası. İnternet bağlantınızı kontrol edin.';
    }
    if (e.toString().contains('401')) {
      return 'Oturum süresi doldu. Lütfen tekrar giriş yapın.';
    }
    return 'Bir hata oluştu. Lütfen tekrar deneyin.';
  }
}

/// Auth işlem sonucu
class AuthResult {
  final bool isSuccess;
  final User? user;
  final String? message;
  final Map<String, List<String>>? errors;

  AuthResult._({
    required this.isSuccess,
    this.user,
    this.message,
    this.errors,
  });

  factory AuthResult.success(User user) {
    return AuthResult._(isSuccess: true, user: user);
  }

  factory AuthResult.successMessage(String message) {
    return AuthResult._(isSuccess: true, message: message);
  }

  factory AuthResult.error(String message, {Map<String, List<String>>? errors}) {
    return AuthResult._(isSuccess: false, message: message, errors: errors);
  }

  String? get firstError {
    if (errors == null || errors!.isEmpty) return message;
    final firstField = errors!.keys.first;
    return errors![firstField]?.first ?? message;
  }
}
