import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';
import 'api_client.dart';
import 'storage_service.dart';

/// Background message handler (GLOBAL SCOPE - main.dart dışında kullanılamaz)
/// Bu fonksiyon main.dart içinde tanımlanmalıdır
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Background mesaj alındı: ${message.messageId}');
}

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;
  
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();
  final Logger _logger = Logger();

  bool _initialized = false;

  NotificationService._();

  /// Initialize notification service
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // 1. Request permission (iOS/Android)
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        provisional: true, // iOS provisional auth
        sound: true,
        announcement: false,
        carPlay: false,
        criticalAlert: false,
      );

      _logger.i('Notification permission status: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        
        // 2. Get FCM token
        String? token = await _fcm.getToken();
        if (token != null) {
          _logger.i('FCM Token: $token');
          await _sendTokenToBackend(token);
        }

        // 3. Token refresh listener
        _fcm.onTokenRefresh.listen(_sendTokenToBackend);

        // 4. Setup local notifications (Android foreground)
        await _setupLocalNotifications();

        // 5. Foreground message listener
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
        
        // 6. Notification tap listener (app opened from notification)
        FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

        // 7. Check if app opened from terminated state
        RemoteMessage? initialMessage = await _fcm.getInitialMessage();
        if (initialMessage != null) {
          _handleNotificationTap(initialMessage);
        }

        _initialized = true;
        _logger.i('NotificationService initialized successfully');
      } else {
        _logger.w('Notification permission denied');
      }
    } catch (e) {
      _logger.e('NotificationService initialization error', error: e);
    }
  }

  /// Setup local notifications (Android foreground)
  Future<void> _setupLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings iOSSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iOSSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Notification tıklanınca
        if (response.payload != null) {
          _logger.i('Local notification tapped: ${response.payload}');
          // TODO: Routing
        }
      },
    );

    // Android 8+ için notification channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'Önemli Bildirimler',
      description: 'Eşleşme, mesaj gibi önemli bildirimler',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// Handle foreground message (uygulama açıkken)
  void _handleForegroundMessage(RemoteMessage message) {
    _logger.i('Foreground message received: ${message.messageId}');
    
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;
    AppleNotification? apple = message.notification?.apple;

    // Android'de foreground bildirimi göster
    if (notification != null && (Platform.isAndroid || Platform.isIOS)) {
      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'Önemli Bildirimler',
            channelDescription: 'Eşleşme, mesaj gibi önemli bildirimler',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
            enableVibration: true,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: message.data['type'] ?? 'unknown',
      );
    }
  }

  /// Handle notification tap (bildirime tıklanınca)
  void _handleNotificationTap(RemoteMessage message) {
    _logger.i('Notification tapped: ${message.messageId}');
    
    final data = message.data;
    final type = data['type'] as String?;
    
    if (type == null) return;

    // Routing based on notification type
    switch (type) {
      case 'message':
        final conversationId = data['conversation_id'];
        if (conversationId != null) {
          // Navigator.pushNamed(context, '/chat', arguments: conversationId);
          _logger.i('Navigate to chat: $conversationId');
        }
        break;
      
      case 'match':
        final matchedUserId = data['matched_user_id'];
        if (matchedUserId != null) {
          // Navigator.pushNamed(context, '/match-detail', arguments: matchedUserId);
          _logger.i('Navigate to match detail: $matchedUserId');
        }
        break;
      
      case 'like':
        // Navigator.pushNamed(context, '/likes');
        _logger.i('Navigate to likes');
        break;
      
      case 'gift':
        final senderId = data['sender_id'];
        if (senderId != null) {
          // Navigator.pushNamed(context, '/profile', arguments: senderId);
          _logger.i('Navigate to profile: $senderId');
        }
        break;
      
      case 'video_call':
      case 'audio_call':
        final callId = data['call_id'];
        if (callId != null) {
          _logger.i('Navigate to call: $callId');
        }
        break;
      
      case 'story':
        // Navigator.pushNamed(context, '/stories');
        _logger.i('Navigate to stories');
        break;
      
      case 'credit_earned':
      case 'low_credit':
        // Navigator.pushNamed(context, '/credits');
        _logger.i('Navigate to credits');
        break;
      
      default:
        // Navigator.pushNamed(context, '/home');
        _logger.i('Navigate to home');
    }
  }

  /// Send FCM token to backend
  Future<void> _sendTokenToBackend(String token) async {
    try {
      // Login kontrolü
      final accessToken = await StorageService.instance.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        _logger.i('User not logged in, skipping FCM token update');
        return;
      }

      final apiClient = ApiClient.instance;
      
      await apiClient.post('/users/device-token', data: {
        'fcm_token': token,
        'device_type': Platform.isIOS ? 'ios' : 'android',
        'device_model': Platform.operatingSystem,
        'app_version': '1.0.0', // TODO: Get from package_info
      });

      _logger.i('FCM token sent to backend successfully');
    } catch (e) {
      _logger.e('Failed to send FCM token to backend', error: e);
    }
  }

  /// Get current FCM token
  Future<String?> getToken() async {
    try {
      return await _fcm.getToken();
    } catch (e) {
      _logger.e('Failed to get FCM token', error: e);
      return null;
    }
  }

  /// Delete FCM token (logout durumunda)
  Future<void> deleteToken() async {
    try {
      await _fcm.deleteToken();
      _logger.i('FCM token deleted');
    } catch (e) {
      _logger.e('Failed to delete FCM token', error: e);
    }
  }

  /// API'den bildirimleri çek
  Future<List<Map<String, dynamic>>> getNotifications() async {
    try {
      final api = ApiClient.instance;
      final response = await api.get('/notifications');
      
      if (response.data['success'] == true) {
        final List<dynamic> notifications = response.data['data'] ?? [];
        return notifications.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      _logger.e('Failed to get notifications', error: e);
      return [];
    }
  }

  /// Bildirimleri okundu olarak işaretle
  Future<bool> markAllAsRead() async {
    try {
      final api = ApiClient.instance;
      final response = await api.put('/notifications/read-all', data: {});
      return response.data['success'] == true;
    } catch (e) {
      _logger.e('Failed to mark notifications as read', error: e);
      return false;
    }
  }
}
