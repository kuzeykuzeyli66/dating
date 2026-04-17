import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import 'dart:math';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/credit_costs_provider.dart';
import '../../services/call_service.dart';
import '../../services/translation_service.dart';
import '../../services/gift_service.dart';
import '../../services/api_client.dart';
import '../dialogs/gift_picker_dialog.dart';

/// Audio Call Screen - Gerçekçi sesli arama ekranı
/// Bot'un ses dosyasını oynatır
class AudioCallScreen extends ConsumerStatefulWidget {
  final int botId;
  final String botNickname;
  final String? botPhoto;
  final String audioUrl;
  final int? callId; // Zaten başlatılmış arama ID'si
  final int? creditsSpent; // Başlatma maliyeti

  const AudioCallScreen({
    super.key,
    required this.botId,
    required this.botNickname,
    this.botPhoto,
    required this.audioUrl,
    this.callId,
    this.creditsSpent,
  });

  @override
  ConsumerState<AudioCallScreen> createState() => _AudioCallScreenState();
}

class _AudioCallScreenState extends ConsumerState<AudioCallScreen>
    with SingleTickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioPlayer _ringtonePlayer = AudioPlayer();
  final CallService _callService = CallService();

  bool _isConnecting = true;
  bool _isConnected = false;
  bool _isMuted = false;
  bool _isSpeakerOn = true;
  
  Timer? _callTimer;
  int _callDuration = 0;
  int _creditsSpent = 0;
  int _startCost = 0;
  int _perMinuteCost = 0;
  int? _callId; // Arama ID'si - endCall için gerekli
  bool _callEnded = false; // Çoklu çağrıyı engelle

  // Ses dalgası animasyonu
  late AnimationController _waveController;
  List<double> _waveHeights = List.generate(12, (i) => 0.3);

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    )..addListener(_updateWave);
    _initializeCall();
  }

  void _updateWave() {
    if (_isConnected && mounted) {
      setState(() {
        _waveHeights = List.generate(12, (i) => 0.2 + Random().nextDouble() * 0.8);
      });
    }
  }

  Future<void> _initializeCall() async {
    // Per-minute cost from settings
    final callCosts = ref.read(creditCostsProvider).call;
    _perMinuteCost = callCosts.audioPerMinute;

    // Eğer callId zaten varsa (calling screen'den geldi), tekrar API çağırma
    if (widget.callId != null) {
      _callId = widget.callId;
      _startCost = widget.creditsSpent ?? callCosts.audioStart;
      _creditsSpent = _startCost;
    } else {
      // API'den arama başlat (sadece callId yoksa)
      final result = await _callService.initiateCall(
        botId: widget.botId,
        callType: 'audio',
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

      _startCost = result.creditsSpent ?? callCosts.audioStart;
      _creditsSpent = _startCost;
      _callId = result.callId;

      // Kredi güncelle
      if (result.remainingCredits != null) {
        ref.read(authProvider.notifier).updateCredits(result.remainingCredits!);
      }
    }

    // Audio URL'i oluştur
    final fullAudioUrl = widget.audioUrl.startsWith('http')
        ? widget.audioUrl
        : AppConstants.mediaUrl(widget.audioUrl);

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

      // Ses oynat - hata yakalama ile
      try {
        // Ses bittiğinde otomatik arama sonu göster
        _audioPlayer.onPlayerComplete.listen((_) {
          if (mounted && _isConnected) {
            _endCall();
          }
        });

        await _audioPlayer.play(UrlSource(fullAudioUrl));
      } catch (e) {
        print('DEBUG AUDIO: Audio play error - $e');
      }

      // Dalga animasyonu başlat
      _waveController.repeat();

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
    _waveController.stop();
    _audioPlayer.stop();
    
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
    _waveController.dispose();
    _ringtonePlayer.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.accentBlue.withOpacity(0.8),
              AppTheme.backgroundColor,
              AppTheme.backgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Üst bar
              _buildTopBar(),
              
              const Spacer(),
              
              // Profil ve durum
              _buildProfileSection(),
              
              const SizedBox(height: 32),
              
              // Ses dalgası
              if (_isConnected) _buildWaveform(),
              
              const Spacer(),
              
              // Kontroller
              _buildControls(),
              
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: _endCall,
          ),
          const Spacer(),
          // Kredi bilgisi
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black26,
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
    );
  }

  Widget _buildProfileSection() {
    return Column(
      children: [
        // Profil fotoğrafı
        Stack(
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentBlue.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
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
                  ? const Icon(Icons.person, size: 70, color: Colors.white)
                  : null,
            ),
            // Online indicator
            if (_isConnected)
              Positioned(
                bottom: 5,
                right: 5,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppTheme.onlineColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.call, color: Colors.white, size: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        // İsim
        Text(
          widget.botNickname,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        // Durum
        Text(
          _isConnecting
              ? tr('calls.connecting')
              : _formatDuration(_callDuration),
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 18,
          ),
        ),
        if (_isConnecting) ...[
          const SizedBox(height: 16),
          const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildWaveform() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(12, (index) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                height: 60 * _waveHeights[index],
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Mikrofon
          _buildControlButton(
            icon: _isMuted ? Icons.mic_off : Icons.mic,
            label: _isMuted ? tr('calls.unmute') : tr('calls.mute'),
            isActive: !_isMuted,
            onTap: () => setState(() => _isMuted = !_isMuted),
          ),
          // Kapat
          _buildEndCallButton(),
          // Hoparlör
          _buildControlButton(
            icon: _isSpeakerOn ? Icons.volume_up : Icons.volume_off,
            label: _isSpeakerOn ? tr('calls.speaker') : tr('calls.earphone'),
            isActive: _isSpeakerOn,
            onTap: () => setState(() => _isSpeakerOn = !_isSpeakerOn),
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
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: isActive ? Colors.white24 : Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isActive ? Colors.white : Colors.black,
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildEndCallButton() {
    return GestureDetector(
      onTap: _endCall,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppTheme.errorColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.call_end,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr('calls.end'),
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
