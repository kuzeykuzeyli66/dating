/// DatingTP - Uygulama Sabitleri
library;

class AppConstants {
  // API Configuration
  static const String apiBaseUrl = 'https://kuzeyazilim.com/datingtp/api/v1';
  static const Duration apiTimeout = Duration(seconds: 10);
  
  // Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  static const String languageKey = 'language';
  static const String themeKey = 'theme';
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 50;
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 100;
  static const int minNicknameLength = 3;
  static const int maxNicknameLength = 50;
  static const int maxMessageLength = 160;
  static const int maxBiographyLength = 1000;
  static const int maxStoryLength = 5000;
  static const int storyPreviewLength = 350;
  
  // Media
  static const int maxImageSize = 10 * 1024 * 1024; // 10 MB
  static const List<String> allowedImageTypes = ['jpeg', 'jpg', 'png', 'gif', 'webp'];
  
  // Cache Duration
  static const Duration cacheDuration = Duration(minutes: 5);
  
  // UI
  static const int profileGridColumns = 3;
  static const double profileCardAspectRatio = 0.75;
  
  /// Medya dosyası URL'si oluştur (admin panel serve_media.php kullanır)
  /// Örnek: mediaUrl('bots/3/photo.png') -> 'https://domain/datingtp/admin/serve_media.php?path=bots/3/photo.png'
  static String mediaUrl(String? path) {
    if (path == null || path.isEmpty) {
      return 'https://via.placeholder.com/150';
    }
    // Admin serve_media.php kullan - API'den daha güvenilir
    const baseUrl = 'https://kuzeyazilim.com/datingtp';
    return '$baseUrl/admin/serve_media.php?path=$path';
  }
  
  /// Video thumbnail URL'si oluştur
  /// Video dosyasının yanında .thumb.jpg dosyası olmalı
  static String videoThumbnailUrl(String? path) {
    if (path == null || path.isEmpty) {
      return 'https://via.placeholder.com/150/1a1a1a/ffffff?text=Video';
    }
    // Video uzantısını .thumb.jpg ile değiştir
    final thumbPath = path.replaceAll(RegExp(r'\.(mp4|webm|mov)$', caseSensitive: false), '.thumb.jpg');
    const baseUrl = 'https://kuzeyazilim.com/datingtp';
    return '$baseUrl/admin/serve_media.php?path=$thumbPath';
  }
}
