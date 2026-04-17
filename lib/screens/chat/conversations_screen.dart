import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../models/conversation.dart';
import '../../services/message_service.dart';
import '../../services/translation_service.dart';
import '../../providers/auth_provider.dart';
import '../market/market_screen.dart';

/// Conversations Screen - Sohbet listesi
class ConversationsScreen extends ConsumerStatefulWidget {
  final Function(int conversationId)? onConversationTap; // Web için callback
  
  const ConversationsScreen({super.key, this.onConversationTap});

  @override
  ConsumerState<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends ConsumerState<ConversationsScreen> {
  final MessageService _messageService = MessageService();
  
  List<Conversation> _conversations = [];
  int _totalUnread = 0;
  bool _isLoading = true;
  bool _isRefreshing = false;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _loadConversations();
    _startPolling();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  /// Sohbet polling başlat - 1 saniyede bir güncelle (anlık)
  void _startPolling() {
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _loadConversationsQuietly(),
    );
  }

  /// Sohbetleri sessizce yükle - UI animasyonu gösterme
  Future<void> _loadConversationsQuietly() async {
    if (!mounted) return;
    
    final result = await _messageService.getConversations();
    
    if (!mounted) return;
    
    // Değişiklik varsa güncelle
    bool hasChanges = false;
    if (result.conversations.length != _conversations.length) {
      hasChanges = true;
    } else {
      for (int i = 0; i < result.conversations.length; i++) {
        final newConv = result.conversations[i];
        final oldConv = _conversations.firstWhere(
          (c) => c.id == newConv.id,
          orElse: () => newConv,
        );
        if (oldConv.unreadCount != newConv.unreadCount ||
            oldConv.lastMessageAt != newConv.lastMessageAt) {
          hasChanges = true;
          break;
        }
      }
    }
    
    if (hasChanges) {
      setState(() {
        _conversations = result.conversations;
        _totalUnread = result.totalUnread;
      });
    }
  }

  Future<void> _loadConversations() async {
    if (!_isRefreshing) {
      setState(() => _isLoading = true);
    }

    final result = await _messageService.getConversations();
    
    if (mounted) {
      setState(() {
        _conversations = result.conversations;
        _totalUnread = result.totalUnread;
        _isLoading = false;
        _isRefreshing = false;
      });
    }
  }

  Future<void> _onRefresh() async {
    setState(() => _isRefreshing = true);
    await _loadConversations();
  }

  void _openChat(Conversation conversation) {
    // Web için callback varsa kullan (sidebar içinde kalmak için)
    if (widget.onConversationTap != null) {
      widget.onConversationTap!(conversation.id);
    } else {
      // Mobil için normal route
      context.push('/chat/${conversation.id}', extra: conversation);
    }
  }

  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    
    if (diff.inDays == 0) {
      return DateFormat('HH:mm').format(dateTime);
    } else if (diff.inDays == 1) {
      return tr('time.yesterday');
    } else if (diff.inDays < 7) {
      final weekdays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
      return weekdays[dateTime.weekday - 1];
    } else {
      return DateFormat('dd.MM').format(dateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(tr('home.messages')),
            if (_totalUnread > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$_totalUnread',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Kredi Kartı
                _buildCreditCard(),
                // Canlı Destek Kartı
                _buildLiveSupportCard(),
                // Sohbet Listesi
                Expanded(
                  child: _conversations.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: _onRefresh,
                          child: ListView.builder(
                            itemCount: _conversations.length,
                            itemBuilder: (context, index) {
                              return _buildConversationItem(_conversations[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  /// Kredi kartı - gradient arka plan, elmas ikonu, Market butonu
  Widget _buildCreditCard() {
    final currentUser = ref.watch(currentUserProvider);
    final userCredits = currentUser?.credits ?? 0;
    
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE91E63), Color(0xFF9C27B0)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE91E63).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Elmas ikonu
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.diamond,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          // Kredi miktarı
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('common.my_credits'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                Text(
                  '$userCredits Elmas',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Butonlar - Market ve Kredi Kazan
          Column(
            children: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MarketScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFFE91E63),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  minimumSize: const Size(90, 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  tr('common.market'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(height: 6),
              ElevatedButton(
                onPressed: () {
                  context.push('/earn-credits');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: const Size(90, 32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.play_circle_outline, size: 16),
                    SizedBox(width: 4),
                    Text(
                      tr('common.earn'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Canlı Destek kartı - kulaklık ikonu, ücretsiz etiketi
  Widget _buildLiveSupportCard() {
    return InkWell(
      onTap: _openLiveSupport,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Kulaklık ikonu
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.headset_mic,
                color: Colors.green.shade600,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            // Başlık ve açıklama
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('support.title'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    tr('support.subtitle'),
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            // Ücretsiz etiketi
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                tr('common.free'),
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: AppTheme.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  /// Canlı Destek sohbetini aç (Admin/Superadmin ile)
  Future<void> _openLiveSupport() async {
    // Superadmin ID = 1 (schema.sql'den)
    const supportUserId = 1;
    
    try {
      final result = await _messageService.getOrCreateConversation(supportUserId);
      if (mounted && result.conversationId != null) {
        context.push('/chat/${result.conversationId}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('support.connection_error'))),
        );
      }
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chat_bubble_outline,
              size: 48,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            tr('chat.no_messages'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr('chat.start_conversation_hint'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.search),
            label: Text(tr('chat.search_profiles')),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationItem(Conversation conversation) {
    final hasUnread = conversation.unreadCount > 0;
    
    return InkWell(
      onTap: () => _openChat(conversation),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: hasUnread ? AppTheme.primaryColor.withOpacity(0.05) : null,
          border: Border(
            bottom: BorderSide(
              color: AppTheme.textMuted.withOpacity(0.1),
            ),
          ),
        ),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTheme.surfaceColor,
                  backgroundImage: conversation.otherProfilePhoto != null
                      ? CachedNetworkImageProvider(
                          AppConstants.mediaUrl(conversation.otherProfilePhoto),
                        )
                      : null,
                  child: conversation.otherProfilePhoto == null
                      ? Icon(Icons.person, color: AppTheme.textMuted, size: 28)
                      : null,
                ),
                // Online indicator
                if (conversation.otherIsOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppTheme.onlineColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.backgroundColor,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.otherNickname ?? tr('common.user'),
                          style: TextStyle(
                            fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _formatTime(conversation.lastMessageAt),
                        style: TextStyle(
                          color: hasUnread ? AppTheme.primaryColor : AppTheme.textMuted,
                          fontSize: 12,
                          fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.lastMessagePreview ?? tr('chat.new_conversation'),
                          style: TextStyle(
                            color: hasUnread ? AppTheme.textPrimary : AppTheme.textSecondary,
                            fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasUnread) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${conversation.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
