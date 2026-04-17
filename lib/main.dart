import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'services/storage_service.dart';
import 'services/translation_service.dart';
import 'services/notification_service.dart';
import 'providers/credit_costs_provider.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'dart:io' show Platform;

// Background message handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Background notification handling - sistem otomatik gösterir
  debugPrint('Background message received: ${message.messageId}');
}

/// ML Kit çeviri modellerini indir (TR + EN + cihaz dili)
Future<void> _downloadMLKitModels() async {
  try {
    final modelManager = OnDeviceTranslatorModelManager();
    final deviceLocale = Platform.localeName.split('_')[0];

    // TR + EN + cihaz dili (tekrar etmemesi için Set kullan)
    final languages = <String>{'tr', 'en', deviceLocale};

    await Future.wait(
      languages.map((lang) => _downloadModelIfNeeded(modelManager, lang, lang)),
    );

    debugPrint('[MLKIT] Tüm çeviri modelleri hazır! ($languages)');
  } catch (e) {
    debugPrint('[MLKIT] Model indirme hatası: $e');
  }
}

Future<void> _downloadModelIfNeeded(dynamic modelManager, String code, String name) async {
  if (!await modelManager.isModelDownloaded(code)) {
    debugPrint('📥 [MLKIT] $name modeli indiriliyor...');
    await modelManager.downloadModel(code);
    debugPrint('✅ [MLKIT] $name modeli hazır');
  } else {
    debugPrint('✅ [MLKIT] $name modeli zaten mevcut');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Sadece hafif init'ler burada - UI hemen gösterilsin
  await initializeDateFormatting('tr', null);
  
  runApp(
    const ProviderScope(
      child: DatingTPApp(),
    ),
  );
}

class DatingTPApp extends ConsumerStatefulWidget {
  const DatingTPApp({super.key});

  @override
  ConsumerState<DatingTPApp> createState() => _DatingTPAppState();
}

class _DatingTPAppState extends ConsumerState<DatingTPApp> {
  // Başlangıç işlemleri tamamlandı mı?
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Ağır işlemleri burada yap (Splash ekranı gösterilirken)
    try {
      // Firebase ve Storage ilk olarak init edilmeli
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      
      // Web'de background messaging desteklenmiyor
      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
      }
      await StorageService.instance.init();
      
      // Paralel çalıştırılabilir işlemler - Max 5 saniye bekle
      await Future.wait([
        TranslationService.instance.loadLanguages(),
        NotificationService.instance.initialize(),
        _downloadMLKitModels(), // ML Kit modelleri indir
      ]).timeout(const Duration(seconds: 5), onTimeout: () {
        debugPrint('Initialization timed out - Internet connection might be slow or unavailable');
        return [];
      });
      
      await TranslationService.instance.loadSavedLanguage();

      // Kredi maliyetlerini API'den yükle
      ref.read(creditCostsProvider.notifier).loadCosts();
    } catch (e) {
      debugPrint('Initialization error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Eğer initialize bitmediyse Splash göster
    if (!_isInitialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    final router = AppRouter.router(ref);
    
    return MaterialApp.router(
      title: 'DatingTP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      routerConfig: router,
    );
  }
}
