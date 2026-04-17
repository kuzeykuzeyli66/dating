/// DatingTP - Likes Screen
/// Beni beğenenler listesi
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/match_service.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../services/translation_service.dart';

class LikesScreen extends ConsumerStatefulWidget {
  const LikesScreen({super.key});

  @override
  ConsumerState<LikesScreen> createState() => _LikesScreenState();
}

class _LikesScreenState extends ConsumerState<LikesScreen> {
  final MatchService _matchService = MatchService();
  List<LikerItem> _likers = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLikers();
  }

  Future<void> _loadLikers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _matchService.getLikes();

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result.success) {
          _likers = result.likers;
        } else {
          _error = result.error ?? 'Beğenenler yüklenemedi';
        }
      });
    }
  }

  Future<void> _likeBack(LikerItem liker) async {
    final result = await _matchService.swipe(
      targetId: liker.id,
      swipeType: 'like',
    );

    if (mounted) {
      if (result.success) {
        // Update credits
        if (result.remainingCredits > 0) {
          ref.read(authProvider.notifier).updateCredits(result.remainingCredits);
        }

        setState(() {
          _likers.removeWhere((l) => l.id == liker.id);
        });

        if (result.isMatch) {
          _showMatchDialog(liker);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Beğeniniz gönderildi!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Bir hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showMatchDialog(LikerItem liker) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🎉 EŞLEŞTİNİZ! 🎉',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 50,
              backgroundImage: liker.profilePhoto != null
                  ? CachedNetworkImageProvider(AppConstants.mediaUrl(liker.profilePhoto!))
                  : null,
              child: liker.profilePhoto == null
                  ? const Icon(Icons.person, size: 50)
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              liker.nickname,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Artık mesajlaşabilirsiniz!',
              style: TextStyle(color: Colors.grey[400]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Devam Et'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push('/matches');
            },
            child: const Text('Eşleşmelere Git'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Beni Beğenenler'),
        backgroundColor: AppTheme.cardColor,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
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
              onPressed: _loadLikers,
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    if (_likers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'Henüz sizi beğenen yok',
              style: TextStyle(color: Colors.grey, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              'Profilinizi güncelleyin ve daha fazla kişiyle eşleşin!',
              style: TextStyle(color: Colors.grey, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.push('/profile/edit'),
              icon: const Icon(Icons.edit),
              label: const Text('Profili Düzenle'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLikers,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _likers.length,
        itemBuilder: (context, index) {
          final liker = _likers[index];
          return _LikerCard(
            liker: liker,
            onViewProfile: () => context.push('/profile/${liker.id}'),
            onLikeBack: () => _likeBack(liker),
          );
        },
      ),
    );
  }
}

class _LikerCard extends StatelessWidget {
  final LikerItem liker;
  final VoidCallback onViewProfile;
  final VoidCallback onLikeBack;

  const _LikerCard({
    required this.liker,
    required this.onViewProfile,
    required this.onLikeBack,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.cardColor,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onViewProfile,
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
                    backgroundImage: liker.profilePhoto != null
                        ? CachedNetworkImageProvider(
                            AppConstants.mediaUrl(liker.profilePhoto!),
                          )
                        : null,
                    child: liker.profilePhoto == null
                        ? const Icon(Icons.person, size: 32)
                        : null,
                  ),
                  if (liker.isOnline)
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
                  // Super like badge
                  if (liker.isSuperLike)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.star, color: Colors.white, size: 12),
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
                          liker.nickname,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          liker.gender == 'female' ? Icons.female : Icons.male,
                          size: 16,
                          color: liker.gender == 'female' ? Colors.pink : Colors.blue,
                        ),
                        if (liker.isSuperLike) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Super Like!',
                              style: TextStyle(color: Colors.blue, fontSize: 10),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(liker.createdAt),
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              // Like back button
              ElevatedButton.icon(
                onPressed: onLikeBack,
                icon: const Icon(Icons.favorite, size: 16),
                label: const Text('Beğen'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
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

    if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
    if (diff.inHours < 24) return '${diff.inHours} saat önce';
    if (diff.inDays < 7) return '${diff.inDays} gün önce';
    return '${date.day}.${date.month}.${date.year}';
  }
}
