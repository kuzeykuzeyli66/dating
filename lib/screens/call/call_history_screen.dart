import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../services/call_service.dart';
import '../../services/translation_service.dart';
import '../../providers/auth_provider.dart';

/// Call History Screen - Gerçek arama geçmişi
class CallHistoryScreen extends ConsumerStatefulWidget {
  const CallHistoryScreen({super.key});

  @override
  ConsumerState<CallHistoryScreen> createState() => _CallHistoryScreenState();
}

class _CallHistoryScreenState extends ConsumerState<CallHistoryScreen>
    with SingleTickerProviderStateMixin {
  final CallService _callService = CallService();
  late TabController _tabController;

  List<CallRecord> _allCalls = [];
  List<CallRecord> _videoCalls = [];
  List<CallRecord> _audioCalls = [];
  CallStats? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadCallHistory();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCallHistory() async {
    setState(() => _isLoading = true);

    final result = await _callService.getHistory(perPage: 100);

    if (mounted) {
      setState(() {
        _allCalls = result.calls;
        _videoCalls = result.calls.where((c) => c.callType == 'video').toList();
        _audioCalls = result.calls.where((c) => c.callType == 'audio').toList();
        _stats = result.stats;
        _isLoading = false;
      });
    }
  }

  Future<void> _initiateCall(CallRecord call) async {
    final result = await _callService.initiateCall(
      botId: call.botId,
      callType: call.callType,
    );

    if (!mounted) return;

    if (result.success && result.mediaFile != null) {
      context.push(
        call.isVideoCall ? '/video-call' : '/audio-call',
        extra: {
          'botId': call.botId,
          'botNickname': call.botNickname ?? tr('common.user'),
          'botPhoto': call.botPhoto,
          if (call.isVideoCall) 'videoUrl': result.mediaFile!,
          if (!call.isVideoCall) 'audioUrl': result.mediaFile!,
          'callId': result.callId,
          'creditsSpent': result.creditsSpent,
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? tr('calls.call_failed'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('calls.title')),
        leading: kIsWeb ? null : IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        automaticallyImplyLeading: !kIsWeb,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: '${tr('calls.all')} (${_allCalls.length})'),
            Tab(text: '${tr('calls.video')} (${_videoCalls.length})'),
            Tab(text: '${tr('calls.audio')} (${_audioCalls.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          // İstatistikler
          if (_stats != null && !_isLoading)
            _buildStatsCard(),
          
          // Arama listesi
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildCallList(_allCalls),
                      _buildCallList(_videoCalls),
                      _buildCallList(_audioCalls),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.call,
            value: '${_stats!.totalCalls}',
            label: tr('calls.total_calls'),
          ),
          _buildStatItem(
            icon: Icons.timer,
            value: _stats!.formattedTotalDuration,
            label: tr('calls.total_duration'),
          ),
          _buildStatItem(
            icon: Icons.diamond,
            value: '${_stats!.totalCreditsSpent}',
            label: tr('calls.credits_spent'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildCallList(List<CallRecord> calls) {
    if (calls.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.call_end, size: 64, color: AppTheme.textMuted),
            const SizedBox(height: 16),
            Text(
              tr('calls.no_calls'),
              style: TextStyle(color: AppTheme.textMuted, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              tr('calls.start_calling'),
              style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadCallHistory,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: calls.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _buildCallCard(calls[index]),
      ),
    );
  }

  Widget _buildCallCard(CallRecord call) {
    final isVideo = call.isVideoCall;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/profile/${call.botId}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Profil fotoğrafı
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppTheme.surfaceColor,
                      backgroundImage: call.botPhoto != null
                          ? CachedNetworkImageProvider(
                              AppConstants.mediaUrl(call.botPhoto!),
                            )
                          : null,
                      child: call.botPhoto == null
                          ? Icon(Icons.person, color: AppTheme.textMuted)
                          : null,
                    ),
                    // Arama tipi ikonu
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isVideo ? Colors.blue : Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          isVideo ? Icons.videocam : Icons.call,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                
                // Bilgiler
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        call.botNickname ?? tr('common.user'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            isVideo ? Icons.videocam : Icons.call,
                            size: 14,
                            color: AppTheme.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isVideo ? tr('calls.video_call') : tr('calls.audio_call'),
                            style: TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.timer,
                            size: 14,
                            color: AppTheme.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            call.formattedDuration,
                            style: TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: AppTheme.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(call.createdAt),
                            style: TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 12,
                            ),
                          ),
                          const Spacer(),
                          // Harcanan kredi
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.accentGold.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.diamond, size: 12, color: AppTheme.accentGold),
                                const SizedBox(width: 4),
                                Text(
                                  '${call.creditsSpent}',
                                  style: const TextStyle(
                                    color: AppTheme.accentGold,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                
                // Tekrar ara butonu
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      isVideo ? Icons.videocam : Icons.call,
                      color: Colors.white,
                    ),
                    onPressed: () => _initiateCall(call),
                    tooltip: tr('calls.call_again'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inMinutes < 60) {
      return tr('time.minutes_ago_tr', params: {'count': '${diff.inMinutes}'});
    } else if (diff.inHours < 24) {
      return tr('time.hours_ago_tr', params: {'count': '${diff.inHours}'});
    } else if (diff.inDays == 1) {
      return tr('time.yesterday_with_time', params: {'time': DateFormat('HH:mm').format(date)});
    } else if (diff.inDays < 7) {
      return tr('time.days_ago', params: {'count': '${diff.inDays}'});
    } else {
      return DateFormat('d MMM y HH:mm', 'tr').format(date);
    }
  }
}
