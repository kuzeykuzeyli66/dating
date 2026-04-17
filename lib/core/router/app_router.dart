import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../screens/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/reset_password_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/profile/my_profile_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/profile/my_photos_screen.dart';
import '../../screens/chat/conversations_screen.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/call/call_history_screen.dart';
import '../../screens/call/video_call_screen.dart';
import '../../screens/call/audio_call_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/story/stories_screen.dart';
import '../../screens/story/story_upload_screen.dart';
import '../../screens/story/my_stories_screen.dart';
import '../../screens/match/discover_screen.dart';
import '../../screens/match/matches_screen.dart';
import '../../screens/match/likes_screen.dart';
import '../../screens/credits/earn_credits_screen.dart';
import '../../screens/market/market_screen.dart';
import '../../models/conversation.dart';


/// App Router - GoRouter ile navigasyon
class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  
  static GoRouter router(WidgetRef ref) {
    // Sadece auth STATUS'u izle, tüm state değişikliklerini değil
    // Bu sayede credit güncellemeleri router'ı yeniden oluşturmaz
    final authStatus = ref.watch(authStatusProvider);
    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/',
      debugLogDiagnostics: false,
      
      // Redirect logic
      redirect: (context, state) {
        final isLoading = authStatus == AuthStatus.initial || 
                          authStatus == AuthStatus.loading;
        final isAuthRoute = state.matchedLocation.startsWith('/auth');
        final isSplash = state.matchedLocation == '/';
        
        // Loading durumunda splash'ta tut
        if (isLoading && isSplash) {
          return null;
        }
        
        // Loading bittiyse ve splash'taysa yönlendir
        if (!isLoading && isSplash) {
          return isAuthenticated ? '/home' : '/auth/login';
        }
        
        // Authenticated kullanıcı auth sayfalarına erişmeye çalışıyorsa
        if (isAuthenticated && isAuthRoute) {
          return '/home';
        }
        
        // Unauthenticated kullanıcı korumalı sayfalara erişmeye çalışıyorsa
        if (!isAuthenticated && !isAuthRoute && !isSplash) {
          return '/auth/login';
        }
        
        return null;
      },
      
      routes: [
        // Splash
        GoRoute(
          path: '/',
          name: 'splash',
          builder: (context, state) => const SplashScreen(),
        ),
        
        // Auth routes
        GoRoute(
          path: '/auth/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/auth/register',
          name: 'register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/auth/forgot-password',
          name: 'forgot-password',
          builder: (context, state) => const ForgotPasswordScreen(),
        ),
        
        GoRoute(
          path: '/auth/reset-password',
          name: 'reset-password',
          builder: (context, state) {
            final token = state.uri.queryParameters['token'];
            return ResetPasswordScreen(token: token);
          },
        ),
        
        // Main app routes
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) {
            // Query param'dan tab index'i al
            final tabStr = state.uri.queryParameters['tab'];
            final initialTab = tabStr != null ? int.tryParse(tabStr) : null;
            // Key kaldırıldı - gereksiz rebuild önlendi
            return HomeScreen(
              initialTab: initialTab,
            );
          },
        ),
        
        // Profile routes
        // Kendi profilim
        GoRoute(
          path: '/profile',
          name: 'my-profile',
          builder: (context, state) => const MyProfileScreen(),
        ),
        // Profil düzenleme (Bu /profile/:id'den ÖNCE olmalı!)
        GoRoute(
          path: '/profile/edit',
          name: 'edit-profile',
          builder: (context, state) => const EditProfileScreen(),
        ),
        // Fotoğraflarım
        GoRoute(
          path: '/profile/photos',
          name: 'my-photos',
          builder: (context, state) => const MyPhotosScreen(),
        ),
        // Başka kullanıcının profili
        GoRoute(
          path: '/profile/:id',
          name: 'profile',
          builder: (context, state) {
            final userId = int.parse(state.pathParameters['id']!);
            return ProfileScreen(userId: userId);
          },
        ),
        
        // Chat routes
        GoRoute(
          path: '/conversations',
          name: 'conversations',
          builder: (context, state) => const ConversationsScreen(),
        ),
        GoRoute(
          path: '/chat/:id',
          name: 'chat',
          builder: (context, state) {
            final conversationId = int.parse(state.pathParameters['id']!);
            final conversation = state.extra as Conversation?;
            return ChatScreen(
              conversationId: conversationId,
              initialConversation: conversation,
            );
          },
        ),
        
        // Call history route
        GoRoute(
          path: '/call-history',
          name: 'call-history',
          builder: (context, state) => const CallHistoryScreen(),
        ),
        
        // Video call route
        GoRoute(
          path: '/video-call',
          name: 'video-call',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>;
            return VideoCallScreen(
              botId: extra['botId'] as int,
              botNickname: extra['botNickname'] as String,
              botPhoto: extra['botPhoto'] as String?,
              videoUrl: extra['videoUrl'] as String,
              callId: extra['callId'] as int?,
              creditsSpent: extra['creditsSpent'] as int?,
            );
          },
        ),

        // Audio call route
        GoRoute(
          path: '/audio-call',
          name: 'audio-call',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>;
            return AudioCallScreen(
              botId: extra['botId'] as int,
              botNickname: extra['botNickname'] as String,
              botPhoto: extra['botPhoto'] as String?,
              audioUrl: extra['audioUrl'] as String,
              callId: extra['callId'] as int?,
              creditsSpent: extra['creditsSpent'] as int?,
            );
          },
        ),
        
        // Settings route
        GoRoute(
          path: '/settings',
          name: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        
        // Credits route
        GoRoute(
          path: '/credits',
          name: 'credits',
          builder: (context, state) => const EarnCreditsScreen(),
        ),
        
        // Market route (Kredi satın alma)
        GoRoute(
          path: '/market',
          name: 'market',
          builder: (context, state) => const MarketScreen(),
        ),
        
        // Story routes
        GoRoute(
          path: '/stories',
          name: 'stories',
          builder: (context, state) => const StoriesScreen(),
        ),
        GoRoute(
          path: '/stories/upload',
          name: 'story-upload',
          builder: (context, state) => const StoryUploadScreen(),
        ),
        GoRoute(
          path: '/stories/my',
          name: 'my-stories',
          builder: (context, state) => const MyStoriesScreen(),
        ),
        
        // Match routes
        GoRoute(
          path: '/discover',
          name: 'discover',
          builder: (context, state) => const DiscoverScreen(),
        ),
        GoRoute(
          path: '/matches',
          name: 'matches',
          builder: (context, state) => const MatchesScreen(),
        ),
        GoRoute(
          path: '/matches/likes',
          name: 'likes',
          builder: (context, state) => const LikesScreen(),
        ),
      ],
      
      // Error page
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Sayfa bulunamadı',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                state.uri.toString(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                child: const Text('Ana Sayfaya Dön'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
