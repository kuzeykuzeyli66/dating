import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/credit_costs_provider.dart';
import '../../services/user_service.dart';
import '../../services/message_service.dart';
import '../../services/call_service.dart';
import '../../services/translation_service.dart';
import '../../services/media_service.dart';
import '../../services/gift_service.dart';
import '../../services/api_client.dart';
import '../dialogs/gift_picker_dialog.dart';

/// Profile Screen - Profil detay ekranı
class ProfileScreen extends ConsumerStatefulWidget {
  final int userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final UserService _userService = UserService();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _photosKey = GlobalKey();
  final GlobalKey _storyKey = GlobalKey();
  
  User? _user;
  bool _isLoading = true;
  bool _isFavorite = false;
  
  // Photos from API
  List<Map<String, dynamic>> _photos = [];
  Set<int> _unlockedPhotoIds = {}; // Locally unlocked photos
  
  // Bot-specific fields from API
  bool _hasVideoCall = false;
  bool _hasAudioCall = false;
  bool _hasVideoCalled = false;  // Bu botu daha önce görüntülü aradı mı?
  bool _hasAudioCalled = false;  // Bu botu daha önce sesli aradı mı?
  String? _interestingStoryPreview;
  bool _hasMoreStory = false;
  int _storyRemainingChars = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final response = await _userService.getUserProfileWithMeta(widget.userId);
    if (mounted && response != null) {
      setState(() {
        _user = response['user'] as User?;
        _hasVideoCall = response['has_video_call'] ?? false;
        _hasAudioCall = response['has_audio_call'] ?? false;
        _hasVideoCalled = response['has_video_called'] ?? false;
        _hasAudioCalled = response['has_audio_called'] ?? false;
        _isFavorite = response['is_favorite'] ?? false;
        
        // DEBUG: API'den gelen değerleri kontrol et
        print('DEBUG PROFILE: has_video_call=$_hasVideoCall, has_audio_call=$_hasAudioCall');
        print('DEBUG PROFILE: has_video_called=$_hasVideoCalled, has_audio_called=$_hasAudioCalled');
        print('DEBUG PROFILE: is_favorite=$_isFavorite');
        
        _interestingStoryPreview = response['interesting_story_preview'];
        _hasMoreStory = response['has_more_story'] ?? false;
        _storyRemainingChars = response['story_remaining_chars'] ?? 0;
        
        // Photos from API
        final photosData = response['photos'];
        if (photosData is List) {
          _photos = photosData.map((p) => p as Map<String, dynamic>).toList();
        }
        
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  /// Fotoğraf galerisine scroll
  void _scrollToPhotos() {
    final context = _photosKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  /// İlginç hikayeye scroll
  void _scrollToStory() {
    final context = _storyKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      final success = await _userService.removeFavorite(widget.userId);
      if (success && mounted) {
        setState(() => _isFavorite = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('profile.removed_from_favorites'))),
        );
      }
    } else {
      final success = await _userService.addFavorite(widget.userId);
      if (success && mounted) {
        setState(() => _isFavorite = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('profile.added_to_favorites'))),
        );
      }
    }
  }

  void _showReportBlockMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              // Başlık
              const Text(
                'İşlemler',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 24),
              // Şikayet Et butonu
              _buildMenuButton(
                icon: Icons.flag_outlined,
                label: 'Şikayet Et',
                subtitle: 'Uygunsuz davranışı bildir',
                color: Colors.orange,
                onTap: () {
                  Navigator.pop(context);
                  _showReportDialog();
                },
              ),
              const SizedBox(height: 12),
              // Engelle butonu
              _buildMenuButton(
                icon: Icons.block,
                label: 'Engelle',
                subtitle: 'Bu kullanıcıyı engelle',
                color: Colors.red,
                onTap: () {
                  Navigator.pop(context);
                  _showBlockConfirmation();
                },
              ),
              const SizedBox(height: 16),
              // İptal butonu
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'İptal',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black54,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: color.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: color),
          ],
        ),
      ),
    );
  }

  void _showReportDialog() {
    String? selectedReason;
    bool isLoading = false;
    final reasons = [
      'Sahte profil',
      'Uygunsuz içerik',
      'Hakaret / Küfür',
      'Spam',
      'Dolandırıcılık',
      'Diğer',
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Başlık
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.flag_outlined, color: Colors.orange, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Şikayet Et',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Şikayet sebebini seçin:', style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 12),
                // Sebepler
                ...reasons.map((reason) => GestureDetector(
                  onTap: isLoading ? null : () => setDialogState(() => selectedReason = reason),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: selectedReason == reason ? Colors.orange.withOpacity(0.1) : Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selectedReason == reason ? Colors.orange : Colors.grey[200]!,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selectedReason == reason ? Icons.check_circle : Icons.circle_outlined,
                          color: selectedReason == reason ? Colors.orange : Colors.grey,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          reason,
                          style: TextStyle(
                            color: selectedReason == reason ? Colors.orange : Colors.black87,
                            fontWeight: selectedReason == reason ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
                const SizedBox(height: 16),
                // Butonlar
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: isLoading ? null : () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'İptal',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: selectedReason == null || isLoading
                            ? null
                            : () async {
                                setDialogState(() => isLoading = true);
                                final result = await _userService.reportUser(widget.userId, selectedReason!);
                                if (mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(result.message),
                                      backgroundColor: result.success ? Colors.green : Colors.red,
                                    ),
                                  );
                                }
                              },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            gradient: selectedReason != null
                                ? const LinearGradient(colors: [Colors.orange, Colors.deepOrange])
                                : null,
                            color: selectedReason == null ? Colors.grey[300] : null,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: isLoading
                              ? const Center(child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)))
                              : const Text(
                                  'Gönder',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBlockConfirmation() {
    bool isLoading = false;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Başlık
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.block, color: Colors.red, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Kullanıcıyı Engelle',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '${_user?.nickname} adlı kullanıcıyı engellemek istediğinize emin misiniz?',
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.withOpacity(0.2)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.red, size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Engellediğiniz kullanıcılar size mesaj gönderemez ve profilinizi göremez.',
                          style: TextStyle(fontSize: 13, color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Butonlar
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: isLoading ? null : () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'İptal',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: isLoading
                            ? null
                            : () async {
                                setDialogState(() => isLoading = true);
                                final result = await _userService.blockUser(widget.userId);
                                if (mounted) {
                                  Navigator.pop(context);
                                  if (result.success) {
                                    context.pop();
                                  }
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(result.message),
                                      backgroundColor: result.success ? Colors.green : Colors.red,
                                    ),
                                  );
                                }
                              },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Colors.red, Colors.redAccent]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: isLoading
                              ? const Center(child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)))
                              : const Text(
                                  'Engelle',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openChat() async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    // Önce sohbet oluştur veya mevcut olanı getir
    final messageService = MessageService();
    
    // Loading göster
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );
    
    final result = await messageService.getOrCreateConversation(_user!.id);
    
    // Loading kapat
    if (mounted) Navigator.of(context).pop();
    
    if (result.success && result.conversationId != null) {
      // Sohbet ekranına git (doğru conversation ID ile)
      if (mounted) {
        context.push('/chat/${result.conversationId}', extra: result.conversation);
      }
    } else {
      // Hata göster
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.error ?? tr('chat.conversation_create_failed'))),
        );
      }
    }
  }

  void _startVideoCall() {
    _initiateCall('video');
  }

  void _startAudioCall() {
    _initiateCall('audio');
  }

  /// Arama başlatma - Home screen ile aynı mantık
  Future<void> _initiateCall(String callType) async {
    if (_user == null) return;
    
    final callService = CallService();
    
    // Loading göster
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                callType == 'video' ? 'Bağlanıyor...' : 'Bağlanıyor...',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    
    final result = await callService.initiateCall(botId: _user!.id, callType: callType);
    
    if (!mounted) return;
    Navigator.of(context).pop(); // Loading kapat
    
    if (result.success && result.mediaFile != null) {
      // Arama ekranına yönlendir (callId ile - tekrar initiateCall çağrılmasın)
      if (callType == 'video') {
        context.push('/video-call', extra: {
          'botId': _user!.id,
          'botNickname': _user!.nickname,
          'botPhoto': _user!.profilePhotoPath,
          'videoUrl': result.mediaFile!,
          'callId': result.callId,
          'creditsSpent': result.creditsSpent,
        });
      } else {
        context.push('/audio-call', extra: {
          'botId': _user!.id,
          'botNickname': _user!.nickname,
          'botPhoto': _user!.profilePhotoPath,
          'audioUrl': result.mediaFile!,
          'callId': result.callId,
          'creditsSpent': result.creditsSpent,
        });
      }
    } else {
      // Hata göster
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? 'Arama başlatılamadı'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showCallDialog({required bool isVideo, required String mediaFile}) {
    final currentUser = ref.read(currentUserProvider);
    final costs = ref.read(creditCostsProvider);
    final callCost = isVideo ? costs.call.videoStart : costs.call.audioStart;

    if ((currentUser?.credits ?? 0) < callCost) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppTheme.cardColor,
          title: Text(tr('common.insufficient_credit')),
          content: Text(
            trArgs('dialog.call_message', {
              'type': isVideo ? tr('profile.video_call') : tr('profile.audio_call'),
              'cost': callCost.toString(),
              'balance': (currentUser?.credits ?? 0).toString(),
            }),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(tr('common.close')),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // Market'e yönlendir - Faz 4'te implement edilecek
              },
              child: Text(tr('common.buy_credit')),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Row(
          children: [
            Icon(
              isVideo ? Icons.videocam : Icons.call,
              color: isVideo ? AppTheme.primaryColor : AppTheme.secondaryColor,
            ),
            const SizedBox(width: 12),
            Text(trArgs('dialog.call_title', {'type': isVideo ? tr('profile.video_call') : tr('profile.audio_call')})),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: AppTheme.surfaceColor,
              backgroundImage: _user?.profilePhotoPath != null
                  ? NetworkImage(
                      AppConstants.mediaUrl(_user!.profilePhotoPath),
                    )
                  : null,
              child: _user?.profilePhotoPath == null
                  ? const Icon(Icons.person, size: 40)
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              _user?.nickname ?? tr('common.user'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              tr('calls.calling'),
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              trArgs('dialog.credits_spent', {'cost': callCost.toString()}),
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(tr('calls.call_cancelled'))),
              );
            },
            child: Text(tr('common.cancel'), style: const TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );

    // 3 saniye sonra "bağlandı" göster, sonra media dosyasına yönlendir
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pop(context);
        // Kredi düş ve arama ekranına git (Faz 3'te implement edilecek)
        ref.read(authProvider.notifier).updateCredits((currentUser?.credits ?? 0) - callCost);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(trArgs('snackbar.call_connected', {'cost': callCost.toString()}))),
        );
      }
    });
  }

  void _sendGift() {
    final currentUser = ref.read(currentUserProvider);
    final apiClient = ApiClient();
    final giftService = GiftService(apiClient);
    
    showDialog(
      context: context,
      builder: (context) => GiftPickerDialog(
        receiverId: widget.userId,
        giftService: giftService,
        userCredits: currentUser?.credits ?? 0,
        onGiftSent: (result) {
          // Krediyi güncelle
          final newCredits = result['remaining_credits'] as int?;
          if (newCredits != null) {
            ref.read(authProvider.notifier).updateCredits(newCredits);
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Hediye gönderildi!'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  void _showFullStory() {
    final currentUser = ref.read(currentUserProvider);
    final storyCost = ref.read(creditCostsProvider).profile.readStory;

    if ((currentUser?.credits ?? 0) < storyCost) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(trArgs('snackbar.story_credit_required', {'cost': storyCost.toString()}))),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(tr('profile.read_story')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              trArgs('dialog.story_read_confirm', {'cost': storyCost.toString()}),
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('common.cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authProvider.notifier).updateCredits((currentUser?.credits ?? 0) - storyCost);
              _showFullStoryContent();
            },
            child: Text(trArgs('dialog.read_button', {'cost': storyCost.toString()})),
          ),
        ],
      ),
    );
  }

  void _showFullStoryContent() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.auto_stories, color: AppTheme.primaryColor),
                  const SizedBox(width: 12),
                  Text(
                    tr('profile.interesting_story'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                child: Text(
                  _user?.profile?.interestingStory ?? 'Hikaye bulunamadı',
                  style: TextStyle(color: AppTheme.textSecondary, height: 1.6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Fotoğraf kilidini aç diyaloğu - Modern gradient tasarım
  void _showUnlockPhotoDialog(int photoId, int cost) {
    final authState = ref.read(authProvider);
    final currentCredits = authState.user?.credits ?? 0;
    final hasEnoughCredits = currentCredits >= cost;
    
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Gradient icon
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.lock_open_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(height: 20),
              // Title
              const Text(
                'Fotoğrafı Aç',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              // Cost info
              Text(
                'Bu fotoğrafı görmek için $cost kredi harcayacaksınız.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              // Credits info card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.purple.shade50,
                      Colors.pink.shade50,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.diamond, color: AppTheme.accentGold, size: 24),
                        const SizedBox(width: 8),
                        const Text(
                          'Mevcut Kredi',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '$currentCredits',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              // Insufficient credits warning
              if (!hasEnoughCredits) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: Colors.red.shade600, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Yetersiz kredi! Lütfen kredi satın alın.',
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              // Buttons
              Row(
                children: [
                  // Cancel button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(color: Colors.grey[300]!),
                      ),
                      child: Text(
                        'İptal',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Action button
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: hasEnoughCredits 
                            ? AppTheme.primaryGradient
                            : LinearGradient(colors: [AppTheme.accentGold, Colors.orange]),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: (hasEnoughCredits ? AppTheme.primaryColor : AppTheme.accentGold).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          if (hasEnoughCredits) {
                            await _unlockPhoto(photoId);
                          } else {
                            context.push('/credits');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              hasEnoughCredits ? Icons.lock_open : Icons.shopping_cart,
                              size: 18,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              hasEnoughCredits ? '$cost Kredi' : 'Kredi Al',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Fotoğraf kilidini aç
  Future<void> _unlockPhoto(int photoId) async {
    final mediaService = MediaService();
    final result = await mediaService.unlockPhoto(photoId);
    
    if (result.success && result.filePath != null) {
      // Fotoğrafı açıldı olarak işaretle
      setState(() {
        _unlockedPhotoIds.add(photoId);
        // Photos listesinde güncelle
        for (int i = 0; i < _photos.length; i++) {
          if (_photos[i]['id'] == photoId) {
            _photos[i]['file_path'] = result.filePath;
            _photos[i]['is_locked'] = false;
            break;
          }
        }
      });
      
      // Krediyi güncelle
      ref.read(authProvider.notifier).refreshUser();
      
      // Açılan fotoğrafı göster
      _showFullPhoto(result.filePath!);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fotoğraf açıldı! ${result.creditsSpent} kredi harcandı.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Fotoğraf açılamadı'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Tam ekran fotoğraf göster
  void _showFullPhoto(String filePath) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Siyah arka plan
            Container(color: Colors.black87),
            // Fotoğraf
            InteractiveViewer(
              child: Center(
                child: CachedNetworkImage(
                  imageUrl: AppConstants.mediaUrl(filePath),
                  fit: BoxFit.contain,
                  placeholder: (_, __) => const CircularProgressIndicator(),
                  errorWidget: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.white, size: 50),
                ),
              ),
            ),
            // Kapat butonu
            Positioned(
              top: 40,
              right: 16,
              child: GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 28),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final isOwnProfile = currentUser?.id == widget.userId;

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_user == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(tr('profile.not_found'))),
      );
    }

    // WEB için merkezi layout
    if (kIsWeb) {
      return _buildWebLayout(currentUser, isOwnProfile);
    }

    // MOBİL için mevcut layout
    return Scaffold(
      // System UI: Üst status bar gizle
      extendBodyBehindAppBar: true,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: 450,
            pinned: true,
            stretch: true,
            backgroundColor: Colors.transparent,
            // Sol üst - Geri butonu
            leading: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.chevron_left, color: Colors.white, size: 28),
              ),
            ),
            // Sağ üst - Favori ve Menü (fotoğrafın üstünde)
            actions: [
              if (!isOwnProfile) ...[
                GestureDetector(
                  onTap: _toggleFavorite,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite ? AppTheme.primaryColor : Colors.white,
                      size: 22,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _showReportBlockMenu,
                  child: Container(
                    margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.more_vert, color: Colors.white, size: 22),
                  ),
                ),
              ],
            ],
            flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        _user!.profilePhotoPath != null
                            ? CachedNetworkImage(
                                imageUrl: AppConstants.mediaUrl(_user!.profilePhotoPath),
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: AppTheme.surfaceColor,
                                child: const Icon(Icons.person, size: 100, color: AppTheme.textMuted),
                              ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                              stops: const [0.6, 1.0],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    _user!.nickname,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (_user!.isOnline)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppTheme.onlineColor,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'Online',
                                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    _user!.isMale ? Icons.male : Icons.female,
                                    color: Colors.white70,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _user!.isMale ? tr('common.male') : tr('common.female'),
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                  // ========================================
                  // AVATAR + BİYOGRAFİ SATIRI
                  // ========================================
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profil Avatarı (Hikaye varsa Instagram tarzı çerçeve)
                      GestureDetector(
                        onTap: (_user!.profile?.interestingStory != null && 
                                _user!.profile!.interestingStory!.isNotEmpty)
                            ? _showFullStory
                            : null,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: (_user!.profile?.interestingStory != null && 
                                       _user!.profile!.interestingStory!.isNotEmpty)
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFFFD1D1D), // Instagram kırmızı
                                      Color(0xFFE1306C), // Instagram pembe
                                      Color(0xFFC13584), // Instagram mor
                                      Color(0xFF833AB4), // Instagram mor
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            border: (_user!.profile?.interestingStory == null || 
                                     _user!.profile!.interestingStory!.isEmpty)
                                ? Border.all(color: AppTheme.textMuted, width: 2)
                                : null,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.backgroundColor,
                            ),
                            child: CircleAvatar(
                              radius: 40,
                              backgroundImage: _user!.profilePhotoPath != null
                                  ? CachedNetworkImageProvider(
                                      AppConstants.mediaUrl(_user!.profilePhotoPath),
                                    )
                                  : null,
                              child: _user!.profilePhotoPath == null
                                  ? const Icon(Icons.person, size: 40)
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Biyografi
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Biyografi',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _user!.profile?.biography ?? 'Henüz biyografi eklenmemiş.',
                              style: const TextStyle(
                                color: Colors.black87,
                                height: 1.4,
                              ),
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ========================================
                  // ALBÜM ve İLGİNÇ HİKAYE BUTONLARI
                  // ========================================
                  if (!isOwnProfile) ...[
                    Row(
                      children: [
                        // Albüm Butonu
                        Expanded(
                          child: _QuickActionButton(
                            icon: Icons.photo_library,
                            label: 'Albüm',
                            color: AppTheme.accentBlue,
                            onTap: _scrollToPhotos,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // İlginç Hikaye Oku Butonu
                        Expanded(
                          child: _QuickActionButton(
                            icon: Icons.auto_stories,
                            label: 'İlginç Hikaye Oku',
                            color: AppTheme.secondaryColor,
                            onTap: (_user!.profile?.interestingStory != null && 
                                    _user!.profile!.interestingStory!.isNotEmpty)
                                ? _scrollToStory
                                : () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Bu kullanıcının hikayesi yok')),
                                    );
                                  },
                            enabled: (_user!.profile?.interestingStory != null && 
                                      _user!.profile!.interestingStory!.isNotEmpty),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ========================================
                    // MESAJ, VİDEO, SESLİ, HEDİYE BUTONLARI
                    // ========================================
                    Row(
                      children: [
                        Expanded(
                          child: _ActionButton(
                            icon: Icons.chat_bubble_outline,
                            label: tr('profile.message'),
                            color: AppTheme.primaryColor,
                            onTap: _openChat,
                          ),
                        ),
                        if (_hasVideoCall && !_hasVideoCalled) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ActionButton(
                              icon: Icons.videocam,
                              label: tr('profile.video_call'),
                              color: AppTheme.secondaryColor,
                              onTap: _startVideoCall,
                            ),
                          ),
                        ],
                        if (_hasAudioCall && !_hasAudioCalled) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ActionButton(
                              icon: Icons.call,
                              label: tr('profile.audio_call'),
                              color: AppTheme.accentBlue,
                              onTap: _startAudioCall,
                            ),
                          ),
                        ],
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ActionButton(
                            icon: Icons.card_giftcard,
                            label: tr('profile.gift'),
                            color: AppTheme.accentGold,
                            onTap: _sendGift,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (_user!.profile?.interestingStory != null && _user!.profile!.interestingStory!.isNotEmpty) ...[
                    Container(
                      key: _storyKey,
                      child: const Text('İlginç Hikaye', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        // Modern/Cute gradient arkaplan
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFFF0F5), // Lavender blush
                            Color(0xFFE8F4FD), // Light blue
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _user!.profile!.interestingStory!.length > 350
                                ? '${_user!.profile!.interestingStory!.substring(0, 350)}...'
                                : _user!.profile!.interestingStory!,
                            style: const TextStyle(color: Colors.black87),
                          ),
                          if (_user!.profile!.interestingStory!.length > 350) ...[
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _showFullStory,
                              child: Text(tr('profile.read_more_credits')),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  Container(
                    key: _photosKey,
                    child: Text(tr('profile.photos'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 8),
                  // Dinamik fotoğraf grid - API'den gelen _photos kullanılıyor
                  _photos.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          ),
                          child: Center(
                            child: Text(tr('profile.no_photos'), style: const TextStyle(color: Colors.grey)),
                          ),
                        )
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: _photos.length,
                          itemBuilder: (context, index) {
                            final photo = _photos[index];
                            final photoId = photo['id'] as int;
                            final isLocked = photo['is_locked'] == true && !_unlockedPhotoIds.contains(photoId);
                            final filePath = photo['file_path'] as String?;
                            final unlockCost = photo['unlock_cost'] ?? 2;
                            
                            return GestureDetector(
                              onTap: () {
                                if (isLocked) {
                                  _showUnlockPhotoDialog(photoId, unlockCost);
                                } else if (filePath != null) {
                                  _showFullPhoto(filePath);
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                ),
                                child: isLocked
                                    // Kilitli fotoğraf: BLUR efekti
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            // Blur profil fotoğrafı (placeholder)
                                            if (_user!.profilePhotoPath != null)
                                              ImageFiltered(
                                                imageFilter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                                                child: CachedNetworkImage(
                                                  imageUrl: AppConstants.mediaUrl(_user!.profilePhotoPath),
                                                  fit: BoxFit.cover,
                                                ),
                                              )
                                            else
                                              Container(color: Colors.grey[300]),
                                            // Kilit ikonu + maliyet
                                            Center(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.all(8),
                                                    decoration: BoxDecoration(
                                                      color: Colors.black.withOpacity(0.5),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: const Icon(Icons.lock, color: Colors.white, size: 20),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: AppTheme.primaryColor,
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: Text(
                                                      '$unlockCost 💎',
                                                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    // Açık fotoğraf
                                    : ClipRRect(
                                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                        child: filePath != null
                                            ? CachedNetworkImage(
                                                imageUrl: AppConstants.mediaUrl(filePath),
                                                fit: BoxFit.cover,
                                                placeholder: (_, __) => Container(color: Colors.grey[200]),
                                                errorWidget: (_, __, ___) => Container(
                                                  color: Colors.grey[200],
                                                  child: const Icon(Icons.broken_image, color: Colors.grey),
                                                ),
                                              )
                                            : Container(
                                                color: Colors.grey[200],
                                                child: const Icon(Icons.photo, color: Colors.grey),
                                              ),
                                      ),
                              ),
                            );
                          },
                        ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// WEB LAYOUT - Responsive: <900px tek sütun, >=900px 2 sütun
  Widget _buildWebLayout(dynamic currentUser, bool isOwnProfile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isWideScreen = screenWidth >= 900;
        final photoWidth = isWideScreen 
            ? (screenWidth >= 1200 ? 350.0 : 280.0) 
            : screenWidth * 0.4;
        final padding = screenWidth < 600 ? 16.0 : 24.0;
        
        if (isWideScreen) {
          // 2 SÜTUN LAYOUT
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SOL: Profil Fotoğrafı
              Container(
                width: photoWidth,
                margin: EdgeInsets.all(padding),
                child: _buildProfilePhotoSection(isOwnProfile, photoWidth),
              ),
              // SAĞ: Bilgiler (Expanded)
              Expanded(
                child: _buildProfileInfoSection(isOwnProfile, padding),
              ),
            ],
          );
        } else {
          // TEK SÜTUN LAYOUT (dar ekran)
          return SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profil Fotoğrafı (tam genişlik değil, sabit boyut)
                SizedBox(
                  width: screenWidth * 0.6,
                  child: _buildProfilePhotoSection(isOwnProfile, screenWidth * 0.6),
                ),
                SizedBox(height: padding),
                // Bilgiler
                _buildProfileInfoSectionCompact(isOwnProfile),
              ],
            ),
          );
        }
      },
    );
  }
  
  /// Profil fotoğraf bölümü - web için
  Widget _buildProfilePhotoSection(bool isOwnProfile, double width) {
    return Column(
      children: [
        // Ana profil fotoğrafı
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 0.8,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _user?.profilePhotoPath != null
                      ? CachedNetworkImage(
                          imageUrl: AppConstants.mediaUrl(_user!.profilePhotoPath),
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            color: Colors.grey[200],
                            child: const Center(child: CircularProgressIndicator()),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            color: Colors.grey[200],
                            child: const Icon(Icons.person, size: 80, color: Colors.grey),
                          ),
                        )
                      : Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.person, size: 80, color: Colors.grey),
                        ),
                  // Online durumu
                  if (_user?.isOnline ?? false)
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.4),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.circle, color: Colors.white, size: 10),
                            SizedBox(width: 6),
                            Text(tr('profile.online'), style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  // Sağ üst butonlar
                  if (!isOwnProfile)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Row(
                        children: [
                          _buildPhotoOverlayButton(
                            icon: _isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: _isFavorite ? Colors.red : Colors.white,
                            onTap: _toggleFavorite,
                          ),
                          const SizedBox(width: 8),
                          _buildPhotoOverlayButton(
                            icon: Icons.more_vert,
                            color: Colors.white,
                            onTap: _showReportBlockMenu,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        // Diğer fotoğraflar
        if (_photos.isNotEmpty) ...[
          const SizedBox(height: 16),
          SizedBox(
            height: 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _photos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final photo = _photos[index];
                final isLocked = photo['is_locked'] == true && !_unlockedPhotoIds.contains(photo['id']);
                return GestureDetector(
                  onTap: () {
                    if (isLocked) {
                      _showUnlockPhotoDialog(photo['id'], photo['credit_cost'] ?? 5);
                    } else {
                      _showFullPhoto(photo['file_path'] ?? '');
                    }
                  },
                  child: Container(
                    width: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: isLocked
                          ? Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.lock, color: Colors.white, size: 28),
                            )
                          : CachedNetworkImage(
                              imageUrl: AppConstants.mediaUrl(photo['file_path'] ?? ''),
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
  
  /// Profil bilgi bölümü - geniş ekran
  Widget _buildProfileInfoSection(bool isOwnProfile, double padding) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(0, padding, padding, padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // İsim
          Text(
            _user?.nickname ?? tr('common.user'),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          // Aksiyon butonları
          if (!isOwnProfile)
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildWebActionChip(
                  icon: Icons.chat_bubble,
                  label: tr('profile.send_message'),
                  color: const Color(0xFFE91E63),
                  onTap: _openChat,
                ),
                if (_hasVideoCall && !_hasVideoCalled)
                  _buildWebActionChip(
                    icon: Icons.videocam,
                    label: tr('profile.video_call'),
                    color: Colors.purple,
                    onTap: _startVideoCall,
                  ),
                if (_hasAudioCall && !_hasAudioCalled)
                  _buildWebActionChip(
                    icon: Icons.call,
                    label: tr('profile.audio_call'),
                    color: Colors.blue,
                    onTap: _startAudioCall,
                  ),
                _buildWebActionChip(
                  icon: Icons.card_giftcard,
                  label: tr('profile.send_gift'),
                  color: Colors.orange,
                  onTap: _sendGift,
                ),
              ],
            ),
          const SizedBox(height: 32),
          // Hakkında
          if (_user?.profile?.biography != null) ...[
            _buildInfoSection(
              icon: Icons.person_outline,
              title: tr('profile.about'),
              child: Text(
                _user!.profile!.biography!,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
          // İlginç Hikaye
          if (_user?.profile?.interestingStory != null && _user!.profile!.interestingStory!.isNotEmpty) ...[
            _buildInfoSection(
              icon: Icons.auto_stories,
              title: tr('profile.interesting_story'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _user!.profile!.interestingStory!.length > 350
                        ? '${_user!.profile!.interestingStory!.substring(0, 350)}...'
                        : _user!.profile!.interestingStory!,
                    style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.5),
                  ),
                  if (_user!.profile!.interestingStory!.length > 350)
                    TextButton(
                      onPressed: _showFullStory,
                      child: Text(tr('profile.read_more')),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  /// Profil bilgi bölümü - dar ekran (compact)
  Widget _buildProfileInfoSectionCompact(bool isOwnProfile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // İsim
        Center(
          child: Text(
            _user?.nickname ?? tr('common.user'),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Aksiyon butonları
        if (!isOwnProfile)
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildWebActionChip(
                  icon: Icons.chat_bubble,
                  label: tr('profile.message'),
                  color: const Color(0xFFE91E63),
                  onTap: _openChat,
                ),
                if (_hasVideoCall && !_hasVideoCalled)
                  _buildWebActionChip(
                    icon: Icons.videocam,
                    label: tr('profile.video'),
                    color: Colors.purple,
                    onTap: _startVideoCall,
                  ),
                if (_hasAudioCall && !_hasAudioCalled)
                  _buildWebActionChip(
                    icon: Icons.call,
                    label: tr('profile.audio'),
                    color: Colors.blue,
                    onTap: _startAudioCall,
                  ),
                _buildWebActionChip(
                  icon: Icons.card_giftcard,
                  label: tr('profile.gift'),
                  color: Colors.orange,
                  onTap: _sendGift,
                ),
              ],
            ),
          ),
        const SizedBox(height: 24),
        // Hakkında
        if (_user?.profile?.biography != null) ...[
          _buildInfoSection(
            icon: Icons.person_outline,
            title: tr('profile.about'),
            child: Text(
              _user!.profile!.biography!,
              style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.5),
            ),
          ),
          const SizedBox(height: 16),
        ],
        // İlginç Hikaye
        if (_user?.profile?.interestingStory != null && _user!.profile!.interestingStory!.isNotEmpty) ...[
          _buildInfoSection(
            icon: Icons.auto_stories,
            title: tr('profile.interesting_story'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _user!.profile!.interestingStory!.length > 200
                      ? '${_user!.profile!.interestingStory!.substring(0, 200)}...'
                      : _user!.profile!.interestingStory!,
                  style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.5),
                ),
                if (_user!.profile!.interestingStory!.length > 200)
                  TextButton(
                    onPressed: _showFullStory,
                    child: Text(tr('profile.read_more')),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // Eski _buildWebLayout kodu silindi - yeni responsive metodlar yukarıda

  /// Fotoğraf üzerindeki overlay buton
  Widget _buildPhotoOverlayButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.4),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }

  /// Web aksiyon chip butonu
  Widget _buildWebActionChip({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Bilgi bölümü
  Widget _buildInfoSection({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFE91E63), size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  /// Bilgi satırı
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 20),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Web aksiyon butonu
  Widget _buildWebActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool enabled;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: enabled ? Colors.white : Colors.grey[100],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: enabled ? Colors.black12 : Colors.grey[300]!,
              ),
              boxShadow: enabled ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ] : null,
            ),
            child: Icon(icon, color: enabled ? Colors.black87 : Colors.grey, size: 28),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12, 
              color: enabled ? Colors.black87 : Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Albüm ve İlginç Hikaye için hızlı erişim butonları (Modern/Cute tasarım)
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool enabled;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          // Modern gradient arkaplan
          gradient: enabled 
              ? LinearGradient(
                  colors: [
                    color.withOpacity(0.15),
                    color.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: enabled ? null : Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: enabled ? color.withOpacity(0.3) : Colors.grey[300]!,
            width: 1.5,
          ),
          boxShadow: enabled ? [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: enabled ? color : Colors.grey, size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11, // Font küçültüldü
                  fontWeight: FontWeight.w600,
                  color: enabled ? color : Colors.grey,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
