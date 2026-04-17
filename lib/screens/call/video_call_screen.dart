import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:camera/camera.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import 'dart:math';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/credit_costs_provider.dart';
import '../../services/call_service.dart';
import '../../services/camera_service.dart';
import '../../services/translation_service.dart';
import '../../services/gift_service.dart';
import '../../services/api_client.dart';
import '../dialogs/gift_picker_dialog.dart';

/// Video Call Screen - Gerçekçi görüntülü arama ekranı
/// Bot'un video dosyasını oynatır
class VideoCallScreen extends ConsumerStatefulWidget {
  final int botId;
  final String botNickname;
  final String? botPhoto;
  final String videoUrl;
  final int? callId; // Zaten başlatılmış arama ID'si
  final int? creditsSpent; // Başlatma maliyeti

  const VideoCallScreen({
    super.key,
    required this.botId,
    required this.botNickname,
    this.botPhoto,
    required this.videoUrl,
    this.callId,
    this.creditsSpent,
  });

  @override
  ConsumerState<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends ConsumerState<VideoCallScreen> {
  VideoPlayerController? _videoController;
  final CallService _callService = CallService();
  final CameraService _cameraService = CameraService();
  final AudioPlayer _ringtonePlayer = AudioPlayer();

  bool _isConnecting = true;
  bool _isConnected = false;
  bool _isMuted = false;
  bool _isCameraOff = false;
  bool _showControls = true;
  
  // Kamera PiP state
  bool _cameraInitialized = false;
  bool _cameraPermissionDenied = false;
  Offset _pipPosition = const Offset(16, 100); // Başlangıç pozisyonu
  
  Timer? _callTimer;
  Timer? _hideControlsTimer;
  int _callDuration = 0;
  int _creditsSpent = 0;
  int _startCost = 0;
  int _perMinuteCost = 0;
  int? _callId; // Arama ID'si - endCall için gerekli
  bool _callEnded = false; // Çoklu çağrıyı engelle

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _initializeCall();
    _initializeCamera();
  }

  /// Kamerayı başlat
  Future<void> _initializeCamera() async {
    // Web'de kamera paketi düzgün çalışmıyor, atla
    if (kIsWeb) {
      setState(() {
        _cameraInitialized = false;
        _cameraPermissionDenied = true;
      });
      return;
    }
    
    try {
      final success = await _cameraService.initializeCamera();
      if (mounted) {
        setState(() {
          _cameraInitialized = success;
          _cameraPermissionDenied = !success;
        });
      }
    } catch (e) {
      print('DEBUG CAMERA: Camera init error - $e');
      if (mounted) {
        setState(() {
          _cameraInitialized = false;
          _cameraPermissionDenied = true;
        });
      }
    }
  }

  Future<void> _initializeCall() async {
    // Per-minute cost from settings
    final callCosts = ref.read(creditCostsProvider).call;
    _perMinuteCost = callCosts.videoPerMinute;

    // Eğer callId zaten varsa (calling screen'den geldi), tekrar API çağırma
    if (widget.callId != null) {
      _callId = widget.callId;
      _startCost = widget.creditsSpent ?? callCosts.videoStart;
      _creditsSpent = _startCost;
    } else {
      // API'den arama başlat (sadece callId yoksa)
      final result = await _callService.initiateCall(
        botId: widget.botId,
        callType: 'video',
      );

      if (!result.success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result.error ?? tr('calls.call_failed'))),
          );
          context.pop();
        }
        return;
      }

      _startCost = result.creditsSpent ?? callCosts.videoStart;
      _creditsSpent = _startCost;
      _callId = result.callId;

      // Kredi güncelle
      if (result.remainingCredits != null) {
        ref.read(authProvider.notifier).updateCredits(result.remainingCredits!);
      }
    }

    // Video URL'i oluştur
    final fullVideoUrl = widget.videoUrl.startsWith('http')
        ? widget.videoUrl
        : AppConstants.mediaUrl(widget.videoUrl);

    // Video controller başlat - hata yakalama ile
    try {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(fullVideoUrl));
      await _videoController!.initialize();
      if (mounted) {
        // Loop YAPMA - video bitince arama bitecek
        _videoController!.setLooping(false);

        // Video bittiğinde otomatik arama sonu göster
        _videoController!.addListener(() {
          if (_videoController!.value.position >= _videoController!.value.duration &&
              _videoController!.value.duration.inSeconds > 0 &&
              _isConnected &&
              mounted) {
            _endCall();
          }
        });

        setState(() {});
      }
    } catch (e) {
      print('DEBUG VIDEO: Video initialization error - $e');
    }

    // Bağlanırken arama sesi çal
    try {
      await _ringtonePlayer.setReleaseMode(ReleaseMode.loop);
      await _ringtonePlayer.play(AssetSource('audio/arama.mp3'));
    } catch (e) {
      // Ses dosyası yoksa sessizce devam et
    }

    // 5-12 saniye bağlanıyor animasyonu (gerçekçi gecikme - her çağrıda farklı)
    final delaySeconds = 5 + Random().nextInt(8); // 5-12 arası random
    await Future.delayed(Duration(seconds: delaySeconds));

    // Arama sesini durdur
    _ringtonePlayer.stop();

    if (mounted) {
      setState(() {
        _isConnecting = false;
        _isConnected = true;
      });

      // Video oynat (varsa)
      _videoController?.play();

      // Süre sayacı - her saniye kredi güncelle
      _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) {
          setState(() {
            _callDuration++;
            // Anlık kredi hesapla: başlangıç + (geçen dakika * dakika maliyeti)
            final minutes = (_callDuration / 60).ceil();
            _creditsSpent = _startCost + (minutes * _perMinuteCost);
          });
        }
      });

      // Kontrolleri otomatik gizle
      _startHideControlsTimer();
    }
  }

  void _startHideControlsTimer() {
    // Web'de kontroller her zaman görünür kalsın
    if (kIsWeb) return;
    
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _isConnected) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
    if (_showControls) {
      _startHideControlsTimer();
    }
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _endCall() async {
    // Çoklu çağrıyı engelle
    if (_callEnded) return;
    _callEnded = true;
    
    _callTimer?.cancel();
    _hideControlsTimer?.cancel();
    _videoController?.pause();
    
    // API'ye arama sonunu bildir - gerçek süreye göre dakika maliyeti hesaplanır
    int totalCost = _creditsSpent;
    if (_callId != null) {
      final endResult = await _callService.endCall(_callId!, durationSeconds: _callDuration);
      if (endResult.totalCost != null) {
        totalCost = endResult.totalCost!;
      }
      if (endResult.remainingCredits != null) {
        ref.read(authProvider.notifier).updateCredits(endResult.remainingCredits!);
      }
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          tr('calls.call_ended'),
          style: const TextStyle(color: Colors.black87),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.call_end, color: AppTheme.errorColor, size: 48),
            const SizedBox(height: 16),
            Text(
              'Süre: ${_formatDuration(_callDuration)}',
              style: const TextStyle(color: Colors.black87),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.monetization_on, color: AppTheme.accentGold, size: 20),
                const SizedBox(width: 4),
                Text(
                  '$totalCost kredi harcandı',
                  style: const TextStyle(color: Colors.black87),
                ),
              ],
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Dialog kapat
              // Önce refresh at, sonra Home'a pushReplacement ile git
              ref.read(authProvider.notifier).refreshUser();
              context.pushReplacement('/home');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text(tr('common.ok')),
          ),
        ],
      ),
    );
  }

  void _sendGift() {
    final currentUser = ref.read(currentUserProvider);
    final apiClient = ApiClient();
    final giftService = GiftService(apiClient);
    
    showDialog(
      context: context,
      builder: (context) => GiftPickerDialog(
        receiverId: widget.botId,
        giftService: giftService,
        userCredits: currentUser?.credits ?? 0,
        onGiftSent: (result) {
          final newCredits = result['remaining_credits'] as int?;
          if (newCredits != null) {
            ref.read(authProvider.notifier).updateCredits(newCredits);
          }
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Hediye gönderildi!'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    _hideControlsTimer?.cancel();
    _ringtonePlayer.dispose();
    _videoController?.dispose();
    _cameraService.disposeCamera();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video veya bağlanıyor ekranı
            if (_isConnecting)
              _buildConnectingScreen()
            else if (_isConnected && _videoController != null && _videoController!.value.isInitialized)
              _buildVideoScreen()
            else
              _buildConnectingScreen(),

            // Üst bilgi
            if (_showControls || _isConnecting)
              _buildTopBar(),

            // Alt kontroller
            if (_showControls && _isConnected)
              _buildBottomControls(),
              
            // PiP Kamera önizleme (bağlandıktan sonra göster)
            if (_isConnected && !_isCameraOff)
              _buildCameraPip(),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectingScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.primaryColor.withOpacity(0.8),
            AppTheme.backgroundColor,
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Bot profil fotoğrafı
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              image: widget.botPhoto != null
                  ? DecorationImage(
                      image: NetworkImage(
                        AppConstants.mediaUrl(widget.botPhoto),
                      ),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: widget.botPhoto == null
                ? const Icon(Icons.person, size: 60, color: Colors.white)
                : null,
          ),
          const SizedBox(height: 24),
          Text(
            widget.botNickname,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr('calls.connecting'),
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 32),
          const SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoScreen() {
    return Center(
      child: AspectRatio(
        aspectRatio: _videoController!.value.aspectRatio,
        child: VideoPlayer(_videoController!),
      ),
    );
  }

  /// PiP Kamera önizleme penceresi (WhatsApp tarzı sürüklenebilir)
  Widget _buildCameraPip() {
    const double pipWidth = 120;
    const double pipHeight = 160;
    
    return Positioned(
      left: _pipPosition.dx,
      top: _pipPosition.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            // Ekran sınırları içinde tut
            final screenSize = MediaQuery.of(context).size;
            double newX = _pipPosition.dx + details.delta.dx;
            double newY = _pipPosition.dy + details.delta.dy;
            
            // Sınır kontrolü
            newX = newX.clamp(0, screenSize.width - pipWidth);
            newY = newY.clamp(
              MediaQuery.of(context).padding.top + 60, 
              screenSize.height - pipHeight - MediaQuery.of(context).padding.bottom - 100
            );
            
            _pipPosition = Offset(newX, newY);
          });
        },
        child: Container(
          width: pipWidth,
          height: pipHeight,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: _cameraInitialized && _cameraService.isInitialized
                ? CameraPreview(_cameraService.controller!)
                : _buildCameraPlaceholder(),
          ),
        ),
      ),
    );
  }

  /// Kamera izni yoksa veya başlatılamadıysa placeholder
  Widget _buildCameraPlaceholder() {
    return Container(
      color: AppTheme.cardColor,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _cameraPermissionDenied ? Icons.videocam_off : Icons.person,
            color: Colors.white54,
            size: 40,
          ),
          const SizedBox(height: 8),
          Text(
            _cameraPermissionDenied ? 'Kamera\nkapalı' : 'Sen',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 8,
          left: 16,
          right: 16,
          bottom: 16,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black54, Colors.transparent],
          ),
        ),
        child: Row(
          children: [
            // Geri butonu
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: _endCall,
            ),
            const SizedBox(width: 12),
            // Bot bilgisi
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.botNickname,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_isConnected)
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.onlineColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatDuration(_callDuration),
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            // Kredi bilgisi
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.monetization_on, color: AppTheme.accentGold, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '$_creditsSpent',
                    style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom + 24,
          top: 24,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black54, Colors.transparent],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Mikrofon
            _buildControlButton(
              icon: _isMuted ? Icons.mic_off : Icons.mic,
              label: _isMuted ? 'Aç' : 'Kapat',
              isActive: !_isMuted,
              onTap: () => setState(() => _isMuted = !_isMuted),
            ),
            // Kamera
            _buildControlButton(
              icon: _isCameraOff ? Icons.videocam_off : Icons.videocam,
              label: _isCameraOff ? 'Aç' : 'Kapat',
              isActive: !_isCameraOff,
              onTap: () => setState(() => _isCameraOff = !_isCameraOff),
            ),
            // Kapat
            _buildControlButton(
              icon: Icons.call_end,
              label: tr('calls.end'),
              isActive: false,
              isEndCall: true,
              onTap: _endCall,
            ),
            // Hoparlör
            _buildControlButton(
              icon: Icons.volume_up,
              label: tr('calls.speaker'),
              isActive: true,
              onTap: () {},
            ),
            // Hediye
            _buildControlButton(
              icon: Icons.card_giftcard,
              label: 'Hediye',
              isActive: true,
              onTap: _sendGift,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    bool isEndCall = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isEndCall
                  ? AppTheme.errorColor
                  : (isActive ? Colors.white24 : Colors.white),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isEndCall || isActive ? Colors.white : Colors.black,
              size: 28,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
