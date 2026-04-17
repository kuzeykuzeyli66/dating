/// DatingTP - Matches Screen
/// Eşleşmelerim listesi
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/match_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../services/translation_service.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final MatchService _matchService = MatchService();
  List<MatchItem> _matches = [];
  bool _isLoading = true;
  String? _error;
  int _currentPage = 1;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _loadMatches({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _currentPage = 1;
        _hasMore = true;
      });
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _matchService.getMatches(page: _currentPage);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result.success) {
          if (refresh || _currentPage == 1) {
            _matches = result.matches;
          } else {
            _matches.addAll(result.matches);
          }
          _hasMore = result.pagination != null && 
                     _currentPage < result.pagination!.totalPages;
        } else {
          _error = result.error ?? tr('match.loads_failed');
        }
      });
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _isLoading) return;
    _currentPage++;
    await _loadMatches();
  }

  Future<void> _unmatch(MatchItem match) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: const Text('Eşleşmeyi Kaldır'),
        content: Text(tr('match.remove_confirm', params: {'nickname': match.nickname})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('common.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(tr('match.remove')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final success = await _matchService.unmatch(match.id);

    if (mounted) {
      if (success) {
        setState(() {
          _matches.removeWhere((m) => m.id == match.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('match.removed')), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('common.error')), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _startConversation(MatchItem match) {
    // Navigate to chat with this user
    context.push('/profile/${match.partnerId}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(tr('match.my_matches')),
        backgroundColor: AppTheme.cardColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () => context.push('/matches/likes'),
            tooltip: tr('match.likes_me'),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _matches.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _matches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(_error!, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _loadMatches(refresh: true),
              child: Text(tr('common.retry')),
            ),
          ],
        ),
      );
    }

    if (_matches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              tr('match.no_matches'),
              style: const TextStyle(color: Colors.grey, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              'Keşfet\'e gidip beğenmeye başlayın!',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.push('/discover'),
              icon: const Icon(Icons.explore),
              label: Text(tr('match.discover')),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadMatches(refresh: true),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _matches.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _matches.length) {
            _loadMore();
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final match = _matches[index];
          return _MatchCard(
            match: match,
            onTap: () => _startConversation(match),
            onUnmatch: () => _unmatch(match),
          );
        },
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final MatchItem match;
  final VoidCallback onTap;
  final VoidCallback onUnmatch;

  const _MatchCard({
    required this.match,
    required this.onTap,
    required this.onUnmatch,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.cardColor,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Avatar
              Stack(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundImage: match.profilePhoto != null
                        ? CachedNetworkImageProvider(
                            AppConstants.mediaUrl(match.profilePhoto!),
                          )
                        : null,
                    child: match.profilePhoto == null
                        ? const Icon(Icons.person, size: 32)
                        : null,
                  ),
                  if (match.isOnline)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.cardColor, width: 2),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(width: 16),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          match.nickname,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          match.gender == 'female' ? Icons.female : Icons.male,
                          size: 16,
                          color: match.gender == 'female' ? Colors.pink : Colors.blue,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr('match.matched_at', params: {'date': _formatDate(match.matchedAt)}),
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              // Actions
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chat_bubble_outline, color: AppTheme.primaryColor),
                    onPressed: onTap,
                    tooltip: tr('match.message'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: onUnmatch,
                    tooltip: tr('match.remove'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return tr('time.today');
    if (diff.inDays == 1) return tr('time.yesterday');
    if (diff.inDays < 7) return tr('time.days_ago', params: {'count': '${diff.inDays}'});
    return '${date.day}.${date.month}.${date.year}';
  }
}
