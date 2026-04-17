import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:video_player/video_player.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../models/conversation.dart';
import '../../services/message_service.dart';
import '../../services/gift_service.dart';
import '../../providers/auth_provider.dart';
import '../../services/translation_service.dart';
import '../dialogs/gift_picker_dialog.dart';
import '../../providers/credit_costs_provider.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io' show File, Platform;
import 'dart:math' show min;
import 'dart:ui' as ui;
import 'package:path_provider/path_provider.dart';

/// Chat Screen - Mesajlaşma ekranı
class ChatScreen extends ConsumerStatefulWidget {
  final int conversationId;
  final Conversation? initialConversation;

  const ChatScreen({
    super.key,
    required this.conversationId,
    this.initialConversation,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final MessageService _messageService = MessageService();
  late final GiftService _giftService;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  List<Message> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  Conversation? _conversation;
  int? _currentUserId;
  Timer? _pollingTimer;
  AudioPlayer? _audioPlayer;

  String? _currentlyPlayingAudioPath;

  // Medya gönderme
  final ImagePicker _imagePicker = ImagePicker();
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  String? _recordingPath;

  // Hayalet Çeviri Cache
  final Map<String, String> _translationCache = {};
  final _languageIdentifier = LanguageIdentifier(confidenceThreshold: 0.5);

  @override
  void initState() {
    super.initState();
    _giftService = GiftService(_messageService.apiClient);
    _conversation = widget.initialConversation;
    _loadMessages();
    _markAsRead();
    _startPolling();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _audioPlayer?.dispose();
    _audioRecorder.dispose();
    _languageIdentifier.close();
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    final currentUser = ref.read(currentUserProvider);
    _currentUserId = currentUser?.id;

    setState(() => _isLoading = true);

    final result = await _messageService.getMessages(widget.conversationId);

    if (mounted) {
      setState(() {
        _messages = result.messages;
        // Update conversation from API response if available
        if (result.conversation != null) {
          _conversation = result.conversation;
        }
        _isLoading = false;
      });

      // Scroll to bottom
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  Future<void> _markAsRead() async {
    await _messageService.markAsRead(widget.conversationId);
  }

  Future<void> _unlockMessage(Message message) async {
    final success = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Row(
          children: [
            const Icon(Icons.lock_open, color: AppTheme.accentGold),
            const SizedBox(width: 12),
            Text(tr('chat.unlock_media')),
          ],
        ),
        content: Text(
          tr('chat.unlock_confirm', params: {'price': '${message.unlockPrice}'}),
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('common.cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentGold,
              foregroundColor: Colors.black,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr('chat.unlock_now')),
          ),
        ],
      ),
    );

    if (success != true) return;

    setState(() => _isLoading = true);
    
    // API isteği simülasyonu (Gerçek API endpoint eklendiğinde burası güncellenecek)
    // Şimdilik sadece lokalde kilidi açıyoruz ve kredi düşüyoruz
    try {
      final result = await _messageService.unlockMessage(message.id);
      
      if (result.success) {
        // Mesajı güncelle
        setState(() {
          final index = _messages.indexWhere((m) => m.id == message.id);
          if (index != -1) {
            // Yeni kilitli olmayan mesaj oluştur (copyWith olmadığı için yeniden üretiyoruz)
            final oldMsg = _messages[index];
            // JSON parse trick used to clone and modify
            final json = oldMsg.toJson();
            json['is_locked'] = false;
            _messages[index] = Message.fromJson(json);
          }
        });
        
        // Kredileri güncelle
        ref.read(authProvider.notifier).updateCredits(result.remainingCredits);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('chat.media_unlocked'))),
        );
      } else {
        throw Exception(result.error ?? 'Unknown error');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('chat.unlock_failed') + ': $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    final receiverId = _conversation?.otherUserId;
    if (receiverId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('chat.receiver_not_found'))),
      );
      return;
    }

    setState(() => _isSending = true);
    _messageController.clear();

    final result = await _messageService.sendTextMessage(
      receiverId: receiverId,
      content: text,
    );

    if (mounted) {
      setState(() => _isSending = false);

      if (result.success && result.message != null) {
        setState(() {
          _messages.add(result.message!);
        });

        // Update credits
        ref.read(authProvider.notifier).updateCredits(result.remainingCredits);

        // Scroll to bottom
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.error ?? tr('chat.message_send_failed'))),
        );
        // Restore the text
        _messageController.text = text;
      }
    }
  }

  /// Medya gönderme öncesi kredi onay dialogu
  Future<bool> _confirmMediaSend(String mediaType, int cost) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Kredi Bildirimi', style: TextStyle(color: Colors.black87)),
        content: Row(
          children: [
            const Icon(Icons.monetization_on, color: AppTheme.accentGold, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$mediaType göndermek için $cost krediniz düşecektir.',
                style: const TextStyle(color: Colors.black87, fontSize: 15),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Gönder'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Medya seçenekleri bottom sheet
  void _showMediaOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 16),
              Text(tr('chat.send_media'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.camera_alt, color: Colors.blue),
                ),
                title: Text(tr('chat.take_photo'), style: const TextStyle(color: Colors.black87)),
                onTap: () { Navigator.pop(context); _pickAndSendPhoto(ImageSource.camera); },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.photo_library, color: Colors.green),
                ),
                title: Text(tr('chat.from_gallery'), style: const TextStyle(color: Colors.black87)),
                onTap: () { Navigator.pop(context); _pickAndSendPhoto(ImageSource.gallery); },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.purple.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.videocam, color: Colors.purple),
                ),
                title: const Text('Video Gönder', style: TextStyle(color: Colors.black87)),
                onTap: () { Navigator.pop(context); _pickAndSendVideo(); },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.mic, color: Colors.orange),
                ),
                title: Text(tr('chat.voice_message'), style: const TextStyle(color: Colors.black87)),
                onTap: () { Navigator.pop(context); _startVoiceRecording(); },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Fotoğraf seç ve gönder
  Future<void> _pickAndSendPhoto(ImageSource source) async {
    if (_isSending) return;

    final receiverId = _conversation?.otherUserId;
    if (receiverId == null) return;

    // İzin kontrolü
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr('edit_profile.camera_permission_required'))),
          );
        }
        return;
      }
    }

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image == null) return;

      // Kredi onayı
      final photoCost = ref.read(creditCostsProvider).messageSend.photo;
      if (!mounted) return;
      final confirmed = await _confirmMediaSend('Fotoğraf', photoCost);
      if (!confirmed) return;

      setState(() => _isSending = true);

      final result = await _messageService.sendPhotoMessage(
        receiverId: receiverId,
        photo: File(image.path),
      );

      if (mounted) {
        setState(() => _isSending = false);

        if (result.success && result.message != null) {
          setState(() => _messages.add(result.message!));
          ref.read(authProvider.notifier).updateCredits(result.remainingCredits);
          _scrollToBottom();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result.error ?? tr('chat.message_send_failed'))),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('chat.message_send_failed'))),
        );
      }
    }
  }

  /// Video seç ve gönder
  Future<void> _pickAndSendVideo() async {
    if (_isSending) return;

    final receiverId = _conversation?.otherUserId;
    if (receiverId == null) return;

    try {
      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(seconds: 60),
      );
      if (video == null) return;

      // Kredi onayı
      final videoCost = ref.read(creditCostsProvider).messageSend.video;
      if (!mounted) return;
      final confirmed = await _confirmMediaSend('Video', videoCost);
      if (!confirmed) return;

      setState(() => _isSending = true);

      final result = await _messageService.sendVideoMessage(
        receiverId: receiverId,
        video: File(video.path),
      );

      if (mounted) {
        setState(() => _isSending = false);

        if (result.success && result.message != null) {
          setState(() => _messages.add(result.message!));
          ref.read(authProvider.notifier).updateCredits(result.remainingCredits);
          _scrollToBottom();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result.error ?? tr('chat.message_send_failed'))),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('chat.message_send_failed'))),
        );
      }
    }
  }

  /// Ses kaydını başlat
  Future<void> _startVoiceRecording() async {
    final receiverId = _conversation?.otherUserId;
    if (receiverId == null) return;

    // Mikrofon izni
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('chat.microphone_permission_required'))),
        );
      }
      return;
    }

    try {
      if (await _audioRecorder.hasPermission()) {
        final dir = await getTemporaryDirectory();
        _recordingPath = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: _recordingPath!,
        );
        if (mounted) setState(() => _isRecording = true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('chat.recording_failed'))),
        );
      }
    }
  }

  /// Ses kaydını durdur ve gönder
  Future<void> _stopAndSendVoice() async {
    if (!_isRecording) return;

    final receiverId = _conversation?.otherUserId;
    if (receiverId == null) return;

    try {
      final path = await _audioRecorder.stop();
      setState(() => _isRecording = false);

      if (path == null) return;

      // Kredi onayı
      final audioCost = ref.read(creditCostsProvider).messageSend.audio;
      if (!mounted) return;
      final confirmed = await _confirmMediaSend('Sesli mesaj', audioCost);
      if (!confirmed) return;

      setState(() => _isSending = true);

      final result = await _messageService.sendAudioMessage(
        receiverId: receiverId,
        audio: File(path),
      );

      if (mounted) {
        setState(() => _isSending = false);

        if (result.success && result.message != null) {
          setState(() => _messages.add(result.message!));
          ref.read(authProvider.notifier).updateCredits(result.remainingCredits);
          _scrollToBottom();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result.error ?? tr('chat.message_send_failed'))),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isRecording = false;
          _isSending = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('chat.message_send_failed'))),
        );
      }
    }
  }

  /// Ses kaydını iptal et
  void _cancelVoiceRecording() async {
    try {
      await _audioRecorder.stop();
    } catch (_) {}
    if (mounted) setState(() => _isRecording = false);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showCreditsInfo() {
    final costs = ref.read(creditCostsProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.monetization_on, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Text(tr('chat.message_costs'), style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCreditRow(Icons.message, tr('chat.text_message'), costs.messageSend.text),
            _buildCreditRow(Icons.photo, tr('chat.photo'), costs.messageSend.photo),
            _buildCreditRow(Icons.mic, tr('chat.voice_message'), costs.messageSend.audio),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            onPressed: () => Navigator.pop(context),
            child: Text(tr('common.ok')),
          ),
        ],
      ),
    );
  }

  Widget _buildCreditRow(IconData icon, String label, int cost) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.black87, fontSize: 15))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.monetization_on, color: AppTheme.primaryColor, size: 14),
                const SizedBox(width: 4),
                Text(
                  '$cost',
                  style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        leading: kIsWeb ? null : IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        automaticallyImplyLeading: !kIsWeb,
        title: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppTheme.surfaceColor,
                  backgroundImage: _conversation?.otherProfilePhoto != null
                      ? CachedNetworkImageProvider(
                          AppConstants.mediaUrl(_conversation!.otherProfilePhoto),
                        )
                      : null,
                  child: _conversation?.otherProfilePhoto == null
                      ? Icon(Icons.person, color: AppTheme.textMuted, size: 18)
                      : null,
                ),
                if (_conversation?.otherIsOnline ?? false)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppTheme.onlineColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.backgroundColor, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _conversation?.otherNickname ?? tr('common.user'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    _conversation?.otherIsOnline == true ? tr('chat.online') : tr('chat.offline'),
                    style: TextStyle(
                      fontSize: 12,
                      color: _conversation?.otherIsOnline == true
                          ? AppTheme.onlineColor
                          : AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.monetization_on_outlined),
            onPressed: _showCreditsInfo,
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              _showChatMenu();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? _buildEmptyMessages()
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final isMe = message.senderId == _currentUserId;
                          final showDate = index == 0 ||
                              !_isSameDay(
                                _messages[index - 1].createdAt,
                                message.createdAt,
                              );

                          return Column(
                            children: [
                              if (showDate)
                                _buildDateDivider(message.createdAt),
                              _buildMessageBubble(message, isMe),
                            ],
                          );
                        },
                      ),
          ),

          // Input area
          _buildInputArea(currentUser),
        ],
      ),
    );
  }

  Widget _buildEmptyMessages() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chat_bubble_outline,
              size: 40,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            tr('chat.start_chatting'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            tr('chat.send_first_message'),
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildDateDivider(DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(child: Divider(color: AppTheme.textMuted.withOpacity(0.3))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _formatDate(date),
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
          ),
          Expanded(child: Divider(color: AppTheme.textMuted.withOpacity(0.3))),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Message message, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          top: 4,
          bottom: 4,
          left: isMe ? 60 : 0,
          right: isMe ? 0 : 60,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isMe ? AppTheme.primaryGradient : null,
          color: isMe ? null : AppTheme.cardColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // Photo message - mediaPath veya content'ten URL oluştur
            if (message.messageType == MessageType.photo)
              message.isLocked
                  ? _buildLockedMedia(message, Icons.image)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: GestureDetector(
                        onTap: () => _showFullScreenImage(
                            AppConstants.mediaUrl(message.mediaPath ?? message.content ?? '')),
                        child: CachedNetworkImage(
                          imageUrl: AppConstants.mediaUrl(message.mediaPath ?? message.content ?? ''),
                          width: 200,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const SizedBox(
                            width: 200,
                            height: 150,
                            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: 200,
                            height: 150,
                            color: AppTheme.surfaceColor,
                            child: const Icon(Icons.broken_image),
                          ),
                        ),
                      ),
                    ),

            // Video message - tam işlevsel video player widget
            if (message.messageType == MessageType.video)
              message.isLocked
                  ? _buildLockedMedia(message, Icons.videocam)
                  : _buildVideoPlayer(message, isMe),

            // Audio message - tam işlevsel ses oynatıcı widget
            if (message.messageType == MessageType.audio)
              message.isLocked
                  ? _buildLockedMedia(message, Icons.mic)
                  : _buildAudioPlayer(message, isMe),

            // Gift message
            if (message.messageType == MessageType.gift)
              _buildGiftMessage(message, isMe),

            // Text content - SADECE text mesajları için göster
            // photo/audio/video/gift mesajlarında content ham path içeriyor, GÖSTERİLMEMELİ
            if (message.content != null &&
                message.messageType == MessageType.text)
              // Sunucudan çeviri geldiyse direkt göster, yoksa ML Kit ile çevir
              (message.translatedContent != null && message.translatedContent!.isNotEmpty && !isMe)
                ? Text(
                    message.translatedContent!,
                    style: TextStyle(
                      color: isMe ? Colors.white : AppTheme.textPrimary,
                      fontSize: 15,
                    ),
                  )
                : FutureBuilder<String>(
                    future: _getTranslatedContent(message.content!, isMe),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          !_translationCache.containsKey(message.content)) {
                        return Text(
                          message.content!,
                          style: TextStyle(
                            color: isMe ? Colors.white : AppTheme.textPrimary,
                            fontSize: 15,
                            fontStyle: FontStyle.italic,
                          ),
                        );
                      }
                      return Text(
                        snapshot.data ?? message.content!,
                        style: TextStyle(
                          color: isMe ? Colors.white : AppTheme.textPrimary,
                          fontSize: 15,
                        ),
                      );
                    },
                  ),

            // Time
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('HH:mm').format(message.createdAt),
                  style: TextStyle(
                    color: isMe ? Colors.white.withOpacity(0.7) : AppTheme.textMuted,
                    fontSize: 11,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead ? Icons.done_all : Icons.done,
                    size: 14,
                    color: message.isRead ? Colors.blue : Colors.white.withOpacity(0.7),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea(currentUser) {
    // Ses kayıt modundayken farklı UI göster
    if (_isRecording) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, -2)),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // İptal butonu
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: _cancelVoiceRecording,
                tooltip: tr('common.cancel'),
              ),
              const SizedBox(width: 8),
              // Kayıt animasyonu
              const Icon(Icons.fiber_manual_record, color: Colors.red, size: 14),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr('chat.recording'),
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500, fontSize: 15),
                ),
              ),
              // Gönder butonu
              Container(
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: _stopAndSendVoice,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Attachment button (medya seçenekleri)
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: Colors.black54, size: 28),
              onPressed: _showMediaOptions,
              tooltip: tr('chat.send_media'),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),

            // Text field
            Expanded(
              child: TextField(
                controller: _messageController,
                focusNode: _focusNode,
                textInputAction: TextInputAction.send,
                maxLines: 4,
                minLines: 1,
                style: const TextStyle(color: Colors.black87),
                decoration: InputDecoration(
                  hintText: tr('chat.type_message_cost'),
                  hintStyle: TextStyle(color: Colors.grey[500]),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: Colors.black54),
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                  // Hediye butonu sağda input içinde
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.card_giftcard, color: Colors.black45, size: 22),
                    onPressed: () => _showGiftPicker(currentUser),
                    tooltip: tr('gift.send_gift'),
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 6),

            // Send button
            Container(
              decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle),
              child: IconButton(
                icon: _isSending
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send, color: Colors.white),
                onPressed: _isSending ? null : _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChatMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(tr('chat.view_profile')),
              onTap: () {
                Navigator.pop(context);
                if (_conversation?.otherUserId != null) {
                  context.push('/profile/${_conversation!.otherUserId}');
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppTheme.errorColor),
              title: Text(tr('chat.delete_conversation'), style: const TextStyle(color: AppTheme.errorColor)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation();
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(tr('chat.delete_conversation')),
        content: Text(
          tr('chat.delete_confirmation'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('common.cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteConversation();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: Text(tr('common.delete'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteConversation() async {
    final result = await _messageService.deleteConversation(widget.conversationId);
    
    if (mounted) {
      if (result) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('chat.conversation_deleted'))),
        );
        context.go('/conversations');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('chat.delete_failed'))),
        );
      }
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (_isSameDay(date, now)) {
      return tr('time.today');
    } else if (_isSameDay(date, now.subtract(const Duration(days: 1)))) {
      return tr('time.yesterday');
    } else {
      return DateFormat('d MMMM y', 'tr').format(date);
    }
  }

  /// Hediye mesaj baloncuğu
  Widget _buildGiftMessage(Message message, bool isMe) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accentGold.withOpacity(0.2),
            AppTheme.primaryColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Gift emoji/icon
          const Text('🎁', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 8),
          // Gift label
          Text(
            tr('gift.gift'),
            style: TextStyle(
              color: isMe ? Colors.white : AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          // Cost badge
          if (message.creditsSpent > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.accentGold.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on, size: 12, color: AppTheme.accentGold),
                  const SizedBox(width: 4),
                  Text(
                    '${message.creditsSpent}',
                    style: const TextStyle(
                      color: AppTheme.accentGold,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Hediye seçim dialog'u göster
  void _showGiftPicker(dynamic currentUser) {
    if (_conversation == null) return;

    final otherUserId = _conversation!.user1Id == _currentUserId
        ? _conversation!.user2Id
        : _conversation!.user1Id;

    showDialog(
      context: context,
      builder: (context) => GiftPickerDialog(
        receiverId: otherUserId,
        conversationId: widget.conversationId,
        giftService: _giftService,
        userCredits: currentUser?.credits ?? 0,
        onGiftSent: (result) {
          // Refresh messages
          _loadMessages();
          
          // Force refresh user data to update credits without triggering router redirect
          // DO NOT use ref.invalidate(authProvider) here as it causes app to restart/redirect
          ref.read(authProvider.notifier).refreshUser();
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(tr('gift.sent_success')),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  /// Mesaj polling başlat - 1 saniyede bir yeni mesajları kontrol et
  void _startPolling() {
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _loadMessagesQuietly(),
    );
  }

  /// Mesajları sessizce yükle - UI'da hiçbir animasyon gösterme
  Future<void> _loadMessagesQuietly() async {
    if (!mounted || _isSending) return;

    final result = await _messageService.getMessages(widget.conversationId);

    if (!mounted || _isSending || result.messages.isEmpty) return;

    // Sadece yeni mesajlar varsa güncelle (duplicate ID kontrolü)
    final currentIds = _messages.map((m) => m.id).toSet();
    final newMessages = result.messages.where((m) => !currentIds.contains(m.id)).toList();

    if (newMessages.isNotEmpty) {
      setState(() {
        // Yeni mesajları mevcut listeye ekle
        for (final msg in newMessages) {
          if (!_messages.any((m) => m.id == msg.id)) {
            _messages.insert(0, msg);
          }
        }
        // Tarihe göre sırala (eskiden yeniye)
        _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      });
      
      // Yeni mesaj varsa okundu işaretle
      _markAsRead();
      
      // Scroll to bottom (kullanıcı en alttaysa)
      if (_scrollController.hasClients) {
        final isAtBottom = _scrollController.position.pixels >= 
            _scrollController.position.maxScrollExtent - 100;
        if (isAtBottom) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent + 60,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      }
    }
  }

  /// Audio player widget - tam işlevsel ses oynatıcı
  Widget _buildAudioPlayer(Message message, bool isMe) {
    final audioPath = message.mediaPath ?? message.content;
    if (audioPath == null || audioPath.isEmpty) {
      return _buildBrokenMediaWidget(isMe, Icons.mic_off, 'Ses dosyası bulunamadı');
    }

    final audioUrl = AppConstants.mediaUrl(audioPath);
    final isPlaying = _currentlyPlayingAudioPath == audioPath;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isMe ? Colors.white.withOpacity(0.15) : AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Play/Pause button
          GestureDetector(
            onTap: () => _toggleAudioPlayback(audioUrl, audioPath),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isMe ? Colors.white.withOpacity(0.2) : AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isPlaying ? Icons.pause : Icons.play_arrow,
                color: isMe ? Colors.white : AppTheme.primaryColor,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Audio wave visual
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(12, (index) {
              final heights = [8.0, 16.0, 12.0, 20.0, 14.0, 18.0, 10.0, 22.0, 16.0, 12.0, 18.0, 14.0];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 1),
                width: 3,
                height: heights[index],
                decoration: BoxDecoration(
                  color: isMe 
                    ? Colors.white.withOpacity(isPlaying ? 0.9 : 0.5) 
                    : AppTheme.primaryColor.withOpacity(isPlaying ? 0.9 : 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
          const SizedBox(width: 12),
          // Icon indicator
          Icon(
            Icons.mic,
            color: isMe ? Colors.white.withOpacity(0.7) : AppTheme.primaryColor.withOpacity(0.7),
            size: 16,
          ),
        ],
      ),
    );
  }

  /// Audio oynatma/durdurma
  Future<void> _toggleAudioPlayback(String audioUrl, String audioPath) async {
    try {
      if (_currentlyPlayingAudioPath == audioPath && _audioPlayer != null) {
        // Durdur
        await _audioPlayer!.stop();
        setState(() {
          _currentlyPlayingAudioPath = null;
        });
      } else {
        // Yeni ses oynat
        _audioPlayer?.dispose();
        _audioPlayer = AudioPlayer();
        
        await _audioPlayer!.setSourceUrl(audioUrl);
        setState(() {
          _currentlyPlayingAudioPath = audioPath;
        });
        
        await _audioPlayer!.resume();
        
        // Bitince state'i güncelle
        _audioPlayer!.onPlayerComplete.listen((_) {
          if (mounted) {
            setState(() {
              _currentlyPlayingAudioPath = null;
            });
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ses oynatılamadı: $e')),
        );
      }
    }
  }

  /// Video player widget - tıklanabilir önizleme
  Widget _buildVideoPlayer(Message message, bool isMe) {
    final videoPath = message.mediaPath ?? message.content;
    if (videoPath == null || videoPath.isEmpty) {
      return _buildBrokenMediaWidget(isMe, Icons.videocam_off, 'Video bulunamadı');
    }

    final videoUrl = AppConstants.mediaUrl(videoPath);

    return GestureDetector(
      onTap: () => _openVideoPlayer(videoUrl),
      child: Container(
        width: 200,
        height: 150,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Video thumbnail placeholder
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.grey[800]!,
                    Colors.grey[900]!,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(
                  Icons.videocam,
                  color: Colors.white.withOpacity(0.5),
                  size: 40,
                ),
              ),
            ),
            // Play button overlay
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 32,
              ),
            ),
            // Video badge
            Positioned(
              bottom: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.videocam, size: 14, color: Colors.white.withOpacity(0.9)),
                    const SizedBox(width: 4),
                    Text(
                      'Video',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Video player sayfasına git
  void _openVideoPlayer(String videoUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _FullScreenVideoPlayer(videoUrl: videoUrl),
      ),
    );
  }

  /// Bozuk medya widget'ı
  /// HAYALET ÇEVİRİ SİSTEMİ
  /// Mesajı sessizce çevirir, kullanıcı fark etmez
  Future<String> _getTranslatedContent(String content, bool isMe) async {
    // Kendi mesajlarımızı çevirmiyoruz
    if (isMe) return content;

    // Cache'te varsa direkt döndür
    if (_translationCache.containsKey(content)) {
      return _translationCache[content]!;
    }

    try {
      final deviceLocale = Platform.localeName.split('_')[0];
      final detectedLangCode = await _languageIdentifier.identifyLanguage(content);

      // Eğer tespit edilemezse ('und') veya cihaz diliyle aynıysa çevirme
      if (detectedLangCode == 'und' || detectedLangCode == deviceLocale) {
        _translationCache[content] = content;
        return content;
      }

      final sourceLanguage = _getLanguageEnum(detectedLangCode);
      final targetLanguage = _getLanguageEnum(deviceLocale);

      if (sourceLanguage == null || targetLanguage == null) {
        _translationCache[content] = content;
        return content;
      }

      // Model indirme kontrolü - indirilmemişse on-demand indir
      final modelManager = OnDeviceTranslatorModelManager();

      final sourceDownloaded = await modelManager.isModelDownloaded(detectedLangCode);
      if (!sourceDownloaded) {
        debugPrint('[ÇEVIRI] Kaynak model indiriliyor: $detectedLangCode');
        await modelManager.downloadModel(detectedLangCode);
      }

      final targetDownloaded = await modelManager.isModelDownloaded(deviceLocale);
      if (!targetDownloaded) {
        debugPrint('[ÇEVIRI] Hedef model indiriliyor: $deviceLocale');
        await modelManager.downloadModel(deviceLocale);
      }

      final translator = OnDeviceTranslator(
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );

      final translatedText = await translator.translateText(content);
      await translator.close();

      _translationCache[content] = translatedText;
      return translatedText;

    } catch (e) {
      debugPrint('[ÇEVIRI] Hata: $e');
      _translationCache[content] = content;
      return content;
    }
  }

  /// String koddan ML Kit Enum'ına dönüşüm
  TranslateLanguage? _getLanguageEnum(String code) {
    // Manuel Mapping (bcp47Code getter hatasından kaçınmak için)
    switch (code) {
      case 'af': return TranslateLanguage.afrikaans;
      case 'sq': return TranslateLanguage.albanian;
      case 'ar': return TranslateLanguage.arabic;
      case 'be': return TranslateLanguage.belarusian;
      case 'bg': return TranslateLanguage.bulgarian;
      case 'bn': return TranslateLanguage.bengali;
      case 'ca': return TranslateLanguage.catalan;
      case 'zh': return TranslateLanguage.chinese;
      case 'hr': return TranslateLanguage.croatian;
      case 'cs': return TranslateLanguage.czech;
      case 'da': return TranslateLanguage.danish;
      case 'nl': return TranslateLanguage.dutch;
      case 'en': return TranslateLanguage.english;
      case 'eo': return TranslateLanguage.esperanto;
      case 'et': return TranslateLanguage.estonian;
      case 'fi': return TranslateLanguage.finnish;
      case 'fr': return TranslateLanguage.french;
      case 'gl': return TranslateLanguage.galician;
      case 'ka': return TranslateLanguage.georgian;
      case 'de': return TranslateLanguage.german;
      case 'el': return TranslateLanguage.greek;
      case 'gu': return TranslateLanguage.gujarati;
      case 'ht': return TranslateLanguage.haitian;
      case 'he': return TranslateLanguage.hebrew;
      case 'hi': return TranslateLanguage.hindi;
      case 'hu': return TranslateLanguage.hungarian;
      case 'is': return TranslateLanguage.icelandic;
      case 'id': return TranslateLanguage.indonesian;
      case 'ga': return TranslateLanguage.irish;
      case 'it': return TranslateLanguage.italian;
      case 'ja': return TranslateLanguage.japanese;
      case 'kn': return TranslateLanguage.kannada;
      case 'ko': return TranslateLanguage.korean;
      case 'lt': return TranslateLanguage.lithuanian;
      case 'lv': return TranslateLanguage.latvian;
      case 'mk': return TranslateLanguage.macedonian;
      case 'mr': return TranslateLanguage.marathi;
      case 'ms': return TranslateLanguage.malay;
      case 'mt': return TranslateLanguage.maltese;
      case 'no': return TranslateLanguage.norwegian;
      case 'fa': return TranslateLanguage.persian;
      case 'pl': return TranslateLanguage.polish;
      case 'pt': return TranslateLanguage.portuguese;
      case 'ro': return TranslateLanguage.romanian;
      case 'ru': return TranslateLanguage.russian;
      case 'sk': return TranslateLanguage.slovak;
      case 'sl': return TranslateLanguage.slovenian;
      case 'es': return TranslateLanguage.spanish;
      case 'sw': return TranslateLanguage.swahili;
      case 'sv': return TranslateLanguage.swedish;
      case 'ta': return TranslateLanguage.tamil;
      case 'te': return TranslateLanguage.telugu;
      case 'th': return TranslateLanguage.thai;
      case 'tr': return TranslateLanguage.turkish;
      case 'uk': return TranslateLanguage.ukrainian;
      case 'ur': return TranslateLanguage.urdu;
      case 'vi': return TranslateLanguage.vietnamese;
      case 'cy': return TranslateLanguage.welsh;
      default: return TranslateLanguage.english; // Fallback
    }
  }

  Widget _buildBrokenMediaWidget(bool isMe, IconData icon, String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isMe ? Colors.white.withOpacity(0.1) : AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isMe ? Colors.white60 : AppTheme.textMuted),
          const SizedBox(width: 8),
          Text(
            message,
            style: TextStyle(
              color: isMe ? Colors.white60 : AppTheme.textMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  void _showFullScreenImage(String imageUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                placeholder: (context, url) => const CircularProgressIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.broken_image, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Kilitli Medya Widget'ı - DOĞRU YERDE
   Widget _buildLockedMedia(Message message, IconData icon) {
    return Container(
      width: 200,
      height: 150,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Arka plan (Blur) - Eğer mediaPath varsa göster (maskeli) yoksa siyah
          if (message.mediaPath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ImageFiltered(
                imageFilter:  ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10), // Performanslı Blur
                child: CachedNetworkImage(
                  imageUrl: AppConstants.mediaUrl(message.mediaPath!),
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: Colors.black12),
                  errorWidget: (context, url, error) => Container(color: Colors.black),
                ),
              ),
            ),
          
          // Blur Layover (Ekstra karartma)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              color: Colors.black.withOpacity(0.4),
              alignment: Alignment.center,
            ),
          ),

          // İçerik
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white70, size: 32),
              const SizedBox(height: 8),
              Icon(Icons.lock, color: AppTheme.accentGold, size: 24),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentGold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                onPressed: () => _unlockMessage(message),
                icon: const Icon(Icons.monetization_on, size: 14),
                label: Text('${message.unlockPrice} ${tr('common.credits')}'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tam ekran video player
class _FullScreenVideoPlayer extends StatefulWidget {
  final String videoUrl;

  const _FullScreenVideoPlayer({required this.videoUrl});

  @override
  State<_FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<_FullScreenVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _controller.initialize();
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _controller.play();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = e.toString();
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Video', style: TextStyle(color: Colors.white)),
      ),
      body: Center(
        child: !_isInitialized && !_hasError
            ? const CircularProgressIndicator(color: Colors.white)
            : _hasError
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 64),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          _errorMessage ?? 'Video yüklenemedi',
                          style: const TextStyle(color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  )
                : GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_controller.value.isPlaying) {
                          _controller.pause();
                        } else {
                          _controller.play();
                        }
                      });
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AspectRatio(
                          aspectRatio: _controller.value.aspectRatio,
                          child: VideoPlayer(_controller),
                        ),
                        // Play/Pause overlay
                        if (!_controller.value.isPlaying)
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.play_arrow, color: Colors.white, size: 40),
                          ),
                        // Progress bar
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: VideoProgressIndicator(
                            _controller,
                            allowScrubbing: true,
                            colors: VideoProgressColors(
                              playedColor: AppTheme.primaryColor,
                              bufferedColor: Colors.white30,
                              backgroundColor: Colors.white10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
