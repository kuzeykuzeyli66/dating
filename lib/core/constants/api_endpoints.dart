/// DatingTP - API Endpoints
/// Bu dosya, PHP backend'deki routes/api.php ile birebir eşleşir
library;

class ApiEndpoints {
  // Base path
  static const String basePath = '/api/v1';
  
  // ===========================================
  // AUTH ENDPOINTS (backend: AuthController)
  // ===========================================
  static const String authRegister = '/auth/register';
  static const String authLogin = '/auth/login';
  static const String authLogout = '/auth/logout';
  static const String authRefresh = '/auth/refresh';
  static const String authForgotPassword = '/auth/forgot-password';
  static const String authResetPassword = '/auth/reset-password';
  static const String authVerifyEmail = '/auth/verify-email';
  static const String authResendVerification = '/auth/resend-verification';
  static const String authMe = '/auth/me';
  
  // ===========================================
  // USER ENDPOINTS (backend: UserController)
  // ===========================================
  static const String users = '/users';
  static String userById(int id) => '/users/$id';
  static const String userProfile = '/users/profile';
  static const String userBiography = '/users/biography';
  static const String userStory = '/users/story';
  static const String userFavorites = '/users/favorites';
  static String addFavorite(int id) => '/users/$id/favorite';
  static String removeFavorite(int id) => '/users/$id/favorite';
  
  // ===========================================
  // MEDIA ENDPOINTS
  // ===========================================
  static const String mediaPhotos = '/media/photos';
  static String deletePhoto(int id) => '/media/photos/$id';
  
  // ===========================================
  // SETTINGS ENDPOINTS
  // ===========================================
  static const String settingsPublic = '/settings/public';
  static const String settingsCreditPrices = '/settings/credit-prices';
  static const String settingsCreditPackages = '/settings/credit-packages';
  static const String settingsLanguages = '/settings/languages';
  static String settingsTranslations(String code) => '/settings/translations/$code';
  
  // ===========================================
  // LOCATION ENDPOINTS
  // ===========================================
  static const String locationCountries = '/locations/countries';
  static String locationCities(int countryId) => '/locations/countries/$countryId/cities';
  static String locationDistricts(int cityId) => '/locations/cities/$cityId/districts';
  
  // ===========================================
  // CONVERSATION ENDPOINTS
  // ===========================================
  static const String conversations = '/conversations';
  static String conversationById(int id) => '/conversations/$id';
  static String markAsRead(int id) => '/conversations/$id/read';
  static String deleteConversation(int id) => '/conversations/$id';
  
  // ===========================================
  // MESSAGE ENDPOINTS
  // ===========================================
  static const String messages = '/messages';
  static String messagesByConversation(int conversationId) => '/messages/$conversationId';
  static String messageDetail(int id) => '/messages/detail/$id';
  
  // ===========================================
  // CREDIT ENDPOINTS
  // ===========================================
  static const String creditPackages = '/credits/packages';
  static const String creditPurchase = '/credits/purchase';
  static const String creditHistory = '/credits/history';
  static const String creditWatchAd = '/credits/watch-ad';
  
  // ===========================================
  // CALL ENDPOINTS
  // ===========================================
  static const String callHistory = '/calls/history';
  static const String callInitiate = '/calls/initiate';
  static String callDetail(int id) => '/calls/$id';
  
  // ===========================================
  // MATCH ENDPOINTS (backend: MatchController)
  // ===========================================
  static const String matchSwipe = '/matches/swipe';
  static const String matchDiscover = '/matches/discover';
  static const String matches = '/matches';
  static const String matchLikes = '/matches/likes';
  static String matchUnmatch(int id) => '/matches/$id';
  
  // ===========================================
  // STORY ENDPOINTS (backend: StoryController)
  // ===========================================
  static const String stories = '/stories';
  static const String storiesMy = '/stories/my';
  static String storyView(int id) => '/stories/$id/view';
  static String storyDelete(int id) => '/stories/$id';
  
  // ===========================================
  // SOCIAL ENDPOINTS (backend: SocialController)
  // ===========================================
  static const String socialLike = '/social/like';
  static const String socialSuperLike = '/social/super-like';
  static const String socialMatchSearch = '/social/match-search';
  
  // ===========================================
  // MEDIA ENDPOINTS (expanded)
  // ===========================================
  static String unlockPhoto(int id) => '/media/photos/$id/unlock';
  
  // ===========================================
  // GIFT ENDPOINTS (backend: GiftController)
  // ===========================================
  static const String giftCatalog = '/gifts/catalog';
  static const String giftSend = '/gifts/send';
  static const String giftsSent = '/gifts/sent';
  static const String giftsReceived = '/gifts/received';
  
  // ===========================================
  // AD ENDPOINTS (backend: AdController)
  // ===========================================
  static const String adReward = '/ads/reward';
  static const String adStatus = '/ads/status';
  static const String adEarnings = '/ads/earnings';
  
  // ===========================================
  // SYSTEM ENDPOINTS
  // ===========================================
  static const String health = '/health';
}
