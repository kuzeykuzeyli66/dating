import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/api_endpoints.dart';
import 'storage_service.dart';

/// API Client - Backend PHP API ile iletişim
/// JWT token otomatik ekleme ve refresh işlemi
class ApiClient {
  static ApiClient? _instance;
  late final Dio _dio;
  final Logger _logger = Logger();
  final StorageService _storage = StorageService.instance;

  ApiClient._() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.apiBaseUrl,
      connectTimeout: AppConstants.apiTimeout,
      receiveTimeout: AppConstants.apiTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _setupInterceptors();
  }

  static ApiClient get instance {
    _instance ??= ApiClient._();
    return _instance!;
  }

  /// Factory constructor for convenience - returns singleton instance
  factory ApiClient() => instance;

  Dio get dio => _dio;

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onResponse: _onResponse,
        onError: _onError,
      ),
    );
  }

  /// Request interceptor - JWT token ekle
  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Token ekle (login/register hariç)
    if (!_isPublicEndpoint(options.path)) {
      final token = await _storage.getAccessToken();
      print('DEBUG TOKEN: path=${options.path} token=${token != null ? "${token.substring(0, 20)}..." : "NULL"}');
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    _logger.d('REQUEST[${options.method}] => PATH: ${options.path}');
    handler.next(options);
  }

  /// Response interceptor
  void _onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.d(
      'RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}',
    );
    handler.next(response);
  }

  /// Error interceptor - 401 için token yenile
  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    _logger.e(
      'ERROR[${error.response?.statusCode}] => PATH: ${error.requestOptions.path}',
      error: error.message,
    );
    
    // DEBUG: Response body'sini logla - 500 hatası detayı için
    if (error.response?.data != null) {
      print('DEBUG ERROR RESPONSE: ${error.response?.data}');
    }

    // 401 Unauthorized - Token süresi dolmuş, yenile
    if (error.response?.statusCode == 401 && 
        !error.requestOptions.path.contains('/auth/refresh') &&
        !error.requestOptions.path.contains('/auth/login')) {
      try {
        final refreshed = await _refreshToken();
        if (refreshed) {
          // Orijinal isteği tekrar gönder
          final response = await _retryRequest(error.requestOptions);
          return handler.resolve(response);
        }
      } catch (e) {
        _logger.e('Token refresh failed', error: e);
      }
    }

    handler.next(error);
  }

  /// Token yenileme
  Future<bool> _refreshToken() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null) return false;

    try {
      final response = await _dio.post(
        ApiEndpoints.authRefresh,
        data: {'refresh_token': refreshToken},
        options: Options(
          headers: {'Authorization': ''},  // Token olmadan gönder
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        await _storage.saveAccessToken(data['access_token']);
        await _storage.saveRefreshToken(data['refresh_token']);
        return true;
      }
    } catch (e) {
      _logger.e('Refresh token error', error: e);
      // Token refresh başarısızsa tokenları temizle
      await _storage.clearTokens();
    }

    return false;
  }

  /// İsteği tekrar gönder
  Future<Response> _retryRequest(RequestOptions options) async {
    final token = await _storage.getAccessToken();
    options.headers['Authorization'] = 'Bearer $token';
    
    return _dio.fetch(options);
  }

  /// Public endpoint kontrolü (token gerektirmeyen)
  bool _isPublicEndpoint(String path) {
    const publicEndpoints = [
      ApiEndpoints.authRegister,
      ApiEndpoints.authLogin,
      ApiEndpoints.authRefresh,
      ApiEndpoints.authForgotPassword,
      ApiEndpoints.authResetPassword,
      ApiEndpoints.authVerifyEmail,
      ApiEndpoints.settingsPublic,
      ApiEndpoints.settingsCreditPrices,
      ApiEndpoints.settingsCreditPackages,
      ApiEndpoints.settingsLanguages,
      ApiEndpoints.locationCountries,
      ApiEndpoints.health,
    ];

    return publicEndpoints.any((endpoint) => path.contains(endpoint)) ||
           path.contains('/settings/translations/') ||
           path.contains('/locations/');
  }

  // ===========================================
  // HTTP Methods
  // ===========================================

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.get(path, queryParameters: queryParameters, options: options);
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.post(path, data: data, queryParameters: queryParameters, options: options);
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.put(path, data: data, queryParameters: queryParameters, options: options);
  }

  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.patch(path, data: data, queryParameters: queryParameters, options: options);
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.delete(path, data: data, queryParameters: queryParameters, options: options);
  }

  /// Multipart form data upload
  Future<Response> upload(
    String path, {
    required FormData formData,
    void Function(int, int)? onProgress,
  }) {
    return _dio.post(
      path,
      data: formData,
      onSendProgress: onProgress,
      options: Options(
        contentType: 'multipart/form-data',
      ),
    );
  }
}
