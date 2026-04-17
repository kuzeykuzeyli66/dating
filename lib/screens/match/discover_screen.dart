/// DatingTP - Discover Screen (Eşleş Ekranı)
/// Kullanıcının gösterdiği tasarıma göre: Tam ekran fotoğraf, animasyonlu "Görüşmeye Başla" butonu
library;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/match_service.dart';
import '../../services/call_service.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen>
    with SingleTickerProviderStateMixin {
  final MatchService _matchService = MatchService();
  final CallService _callService = CallService();

  List<DiscoverUser> _users = [];
  bool _isLoading = true;
  String? _error;
  int _currentIndex = 0;

  // Animasyon controller - 7 saniye soldan sağa
  late AnimationController _buttonAnimationController;
  late Animation<double> _buttonSlideAnimation;
  bool _animationCompleted = false;

  @override
  void initState() {
    super.initState();
    _setupAnimation();
    _loadUsers();
  }

  void _setupAnimation() {
    _buttonAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    );

    _buttonSlideAnimation = Tween<double>(
      begin: -1.0, // Ekranın solundan başla
      end: 0.0, // Ortaya gel
    ).animate(CurvedAnimation(
      parent: _buttonAnimationController,
      curve: Curves.easeOutCubic,
    ));

    _buttonAnimationController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _animationCompleted = true);
        _tryAutoVideoCall();
      }
    });
  }

  void _startButtonAnimation() {
    _animationCompleted = false;
    _buttonAnimationController.reset();
    _buttonAnimationController.forward();
  }

  @override
  void dispose() {
    _buttonAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _matchService.discover(limit: 20);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result.success) {
          _users = result.users;
          _currentIndex = 0;
          // İlk kullanıcı yüklenince animasyonu başlat
          if (_users.isNotEmpty) {
            _startButtonAnimation();
          }
        } else {
          _error = result.error ?? 'Kullanıcılar yüklenemedi';
        }
      });
    }
  }

  /// Animasyon dolunca otomatik görüntülü arama başlat
  /// (bot'un videosu varsa ve daha önce aramadıysa)
  Future<void> _tryAutoVideoCall() async {
    if (_users.isEmpty || _currentIndex >= _users.length) return;

    final user = _users[_currentIndex];

    final result = await _callService.initiateCall(
      botId: user.id,
      callType: 'video',
    );

    if (!mounted) return;

    if (result.success && result.mediaFile != null) {
      context.push('/video-call', extra: {
        'botId': user.id,
        'botNickname': user.nickname,
        'botPhoto': user.profilePhoto,
        'videoUrl': result.mediaFile!,
        'callId': result.callId,
        'creditsSpent': result.creditsSpent,
      });
    }
  }

  void _goToNextUser() {
    if (_currentIndex < _users.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _startButtonAnimation();
    } else {
      // Kullanıcılar bitti - boş ekran göster
      setState(() {
        _users = [];
      });
    }
  }

  void _goToProfile() {
    if (_users.isNotEmpty && _currentIndex < _users.length) {
      final user = _users[_currentIndex];
      context.push('/profile/${user.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    // WEB için özel layout
    if (kIsWeb) {
      return _buildWebLayout();
    }
    // MOBİL için mevcut layout
    return Scaffold(
      backgroundColor: Colors.black,
      body: _buildBody(),
    );
  }

  /// WEB LAYOUT - Merkezi fotoğraf, max genişlik
  Widget _buildWebLayout() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(_error!, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadUsers,
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    if (_users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'Şu an eşleşebileceğiniz kullanıcı yok',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadUsers,
              child: const Text('Yenile'),
            ),
          ],
        ),
      );
    }

    final user = _users[_currentIndex];
    return _buildWebUserView(user);
  }

  /// WEB için kullanıcı görünümü - merkezi, sabit genişlik
  Widget _buildWebUserView(DiscoverUser user) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF), // Beyaz
            Color(0xFFFCE4EC), // Açık pembe
            Color(0xFFF8BBD9), // Pembe
          ],
        ),
      ),
      child: Center(
        child: Container(
          width: 450,
          constraints: const BoxConstraints(maxHeight: 700),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // FOTOĞRAF
                user.profilePhoto != null
                    ? CachedNetworkImage(
                        imageUrl: AppConstants.mediaUrl(user.profilePhoto!),
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          color: AppTheme.surfaceColor,
                          child: const Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          color: AppTheme.surfaceColor,
                          child: const Icon(Icons.person, size: 100, color: Colors.grey),
                        ),
                      )
                    : Container(
                        color: AppTheme.surfaceColor,
                        child: const Icon(Icons.person, size: 100, color: Colors.grey),
                      ),

                // GRADIENT OVERLAY
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 250,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.9),
                        ],
                      ),
                    ),
                  ),
                ),

                // ALT KISIM - İSİM, BUTONLAR
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Kullanıcı Adı
                        Text(
                          user.nickname,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Şehir / Bio
                        Text(
                          user.cityName ?? user.biography ?? '',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 24),

                        // GÖRÜŞMEYE BAŞLA BUTONU
                        GestureDetector(
                          onTap: _goToProfile,
                          child: Container(
                            width: double.infinity,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF006B), Color(0xFFAA00FF)],
                              ),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Center(
                              child: Text(
                                'Görüşmeye Başla',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // SONRAKİ LİNKİ
                        Center(
                          child: GestureDetector(
                            onTap: _goToNextUser,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                'Sonraki',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// MOBİL için body
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(_error!, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadUsers,
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    if (_users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'Şu an eşleşebileceğiniz kullanıcı yok',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadUsers,
              child: const Text('Yenile'),
            ),
          ],
        ),
      );
    }

    final user = _users[_currentIndex];
    return _buildUserView(user);
  }

  Widget _buildUserView(DiscoverUser user) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // ========================================
        // TAM EKRAN FOTOĞRAF
        // ========================================
        user.profilePhoto != null
            ? CachedNetworkImage(
                imageUrl: AppConstants.mediaUrl(user.profilePhoto!),
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: AppTheme.surfaceColor,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: AppTheme.surfaceColor,
                  child: const Icon(Icons.person, size: 100, color: Colors.grey),
                ),
              )
            : Container(
                color: AppTheme.surfaceColor,
                child: const Icon(Icons.person, size: 100, color: Colors.grey),
              ),

        // ========================================
        // GRADIENT OVERLAY (Alt kısım için)
        // ========================================
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 300,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.9),
                ],
              ),
            ),
          ),
        ),

        // ========================================
        // SOL ÜST - GERİ BUTONU
        // ========================================
        Positioned(
          top: MediaQuery.of(context).padding.top + 10,
          left: 16,
          child: GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_left,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),

        // ========================================
        // ALT KISIM - İSİM, BUTONLAR
        // ========================================
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kullanıcı Adı
                  Text(
                    user.nickname,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Şehir / Bio
                  Text(
                    user.cityName ?? user.biography ?? '',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.7),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 24),

                  // ========================================
                  // GÖRÜŞMEYE BAŞLA BUTONU (Gradient Loading Bar)
                  // ========================================
                  GestureDetector(
                    onTap: _goToProfile,
                    child: Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Stack(
                          children: [
                            // Gradient Loading Bar (Soldan sağa doluyor)
                            AnimatedBuilder(
                              animation: _buttonSlideAnimation,
                              builder: (context, child) {
                                // -1'den 0'a gidiyor, 0'dan 1'e çevir
                                final progress = (_buttonSlideAnimation.value + 1.0);
                                return FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: progress.clamp(0.0, 1.0),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFFFF006B), // Pembe
                                          Color(0xFFAA00FF), // Mor
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            // Buton Yazısı
                            const Center(
                              child: Text(
                                'Görüşmeye Başla',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ========================================
                  // SONRAKİ LİNKİ
                  // ========================================
                  Center(
                    child: GestureDetector(
                      onTap: _goToNextUser,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Sonraki',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
