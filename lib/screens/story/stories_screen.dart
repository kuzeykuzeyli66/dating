/// DatingTP - Stories Screen
/// Aktif storyleri görüntüleme ekranı
library;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import '../../services/story_service.dart';
import '../../services/translation_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/credit_costs_provider.dart';

class StoriesScreen extends ConsumerStatefulWidget {
  const StoriesScreen({super.key});

  @override
  ConsumerState<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends ConsumerState<StoriesScreen> {
  final StoryService _storyService = StoryService();
  List<StoryItem> _stories = [];
  bool _isLoading = true;
  String? _error;
  int _selectedHeaderTab = 0;

  @override
  void initState() {
    super.initState();
    _loadStories();
  }

  Future<void> _loadStories() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _storyService.getStories();

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result.success) {
          _stories = result.stories;
        } else {
          _error = result.error ?? tr('story.loads_failed');
        }
      });
    }
  }

  void _viewStory(StoryItem story) async {
    final costs = ref.read(creditCostsProvider);
    final storyCost = costs.profile.viewStory;
    final currentCredits = ref.read(authProvider).user?.credits ?? 0;
    final currentUserId = ref.read(authProvider).user?.id;

    // Kendi story'si ise kredi düşmez, direkt izle
    if (story.userId == currentUserId) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => StoryViewerScreen(
            stories: _stories,
            initialIndex: _stories.indexOf(story),
            onViewed: (viewedStory) => _storyService.viewStory(
              viewedStory.id,
              source: viewedStory.source,
            ),
          ),
        ),
      );
      return;
    }

    // Her story'de kredi bilgilendirme dialog'u göster
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.blue.shade400),
            const SizedBox(width: 8),
            const Expanded(child: Text('Story Bilgilendirme', style: TextStyle(fontSize: 17))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Story izlemek $storyCost kredi harcar.',
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 8),
            Text(
              'Mevcut krediniz: $currentCredits',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Vazgeç', style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Tamam, Devam Et'),
          ),
        ],
      ),
    );

    if (proceed != true) {
      return;
    }

    // Kredi yetersizse uyar
    if (currentCredits < storyCost) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Yetersiz kredi. Story izlemek için $storyCost kredi gerekli.'),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => StoryViewerScreen(
          stories: _stories,
          initialIndex: _stories.indexOf(story),
          onViewed: (viewedStory) => _storyService.viewStory(
            viewedStory.id,
            source: viewedStory.source,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // WEB için: Header ve BottomNav yok, sadece body
    if (kIsWeb) {
      return _buildWebBody();
    }
    // MOBİL için mevcut tasarım
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ========================================
            // HOME TARZI HEADER - 1. SATIR
            // ========================================
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.lightSurface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // 1. SATIR: Profil + Yeni Üyeler, Yakındakiler + Bildirim (HOME SCREEN İLE BİREBİR AYNI)
                  Row(
                    children: [
                      // Sol - Profil resmi (32x32, home screen ile aynı)
                      GestureDetector(
                        onTap: () => context.push('/profile'),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppTheme.purpleGradient,
                          ),
                          child: const Icon(Icons.person, color: Colors.white, size: 16),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Orta - SADECE 2 TAB (home screen ile aynı)
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildTabChip(tr('story.new_members'), Icons.fiber_new, 0),
                            const SizedBox(width: 6),
                            _buildTabChip(tr('story.nearby'), Icons.location_on, 1),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Sağ - Bildirim ikonu (home screen ile aynı - badge'li)
                      GestureDetector(
                        onTap: () => _showNotifications(context),
                        child: Stack(
                          children: [
                            Icon(Icons.notifications_outlined, 
                              color: AppTheme.purpleAccent, size: 24),
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: const Text('3', 
                                  style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // 2. SATIR: Ara, Kredi Kazan, Online, Favori (İKONSUZ - home screen ile aynı)
                  SizedBox(
                    height: 32,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildTextChip(tr('story.search'), () => context.go('/home?tab=4')),
                        const SizedBox(width: 6),
                        _buildTextChip(tr('story.earn_credits'), () => context.push('/earn-credits')),
                        const SizedBox(width: 6),
                        _buildTextChip(tr('story.online'), () => context.go('/home?tab=2')),
                        const SizedBox(width: 6),
                        _buildTextChip(tr('story.favorite'), () => context.go('/home?tab=3')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // ========================================
            // BODY
            // ========================================
            Expanded(child: _buildBody()),
          ],
        ),
      ),
      // ========================================
      // BOTTOM NAVIGATION BAR
      // ========================================
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0, // Story sekmesi
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFFF006B),
        unselectedItemColor: Colors.grey,
        onTap: (index) => _handleBottomNavTap(context, index),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.photo_camera), label: tr('nav.story')),
          BottomNavigationBarItem(icon: const Icon(Icons.swipe), label: tr('nav.match')),
          BottomNavigationBarItem(icon: const Icon(Icons.chat_bubble_outline), label: tr('nav.messages')),
          BottomNavigationBarItem(icon: const Icon(Icons.history), label: tr('nav.calls')),
          BottomNavigationBarItem(icon: const Icon(Icons.shopping_bag_outlined), label: tr('nav.market')),
        ],
      ),
    );
  }

  /// WEB BODY - Responsive grid
  Widget _buildWebBody() {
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
              onPressed: _loadStories,
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        
        // Responsive sütun sayısı
        int columnCount;
        double padding;
        double spacing;
        
        if (width < 400) {
          columnCount = 3;
          padding = 8;
          spacing = 6;
        } else if (width < 600) {
          columnCount = 4;
          padding = 10;
          spacing = 6;
        } else if (width < 900) {
          columnCount = 5;
          padding = 12;
          spacing = 8;
        } else if (width < 1200) {
          columnCount = 6;
          padding = 14;
          spacing = 8;
        } else {
          columnCount = 8;
          padding = 16;
          spacing = 8;
        }
        
        return RefreshIndicator(
          onRefresh: _loadStories,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.all(padding),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columnCount,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                    childAspectRatio: 0.65,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == 0) {
                        return _buildWebAddStoryButton();
                      }
                      if (index - 1 < _stories.length) {
                        return _WebStoryCircle(
                          story: _stories[index - 1],
                          onTap: () => _viewStory(_stories[index - 1]),
                        );
                      }
                      return null;
                    },
                    childCount: _stories.length + 1,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Web için responsive Story Ekle butonu
  Widget _buildWebAddStoryButton() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final circleSize = (availableWidth * 0.85).clamp(60.0, 140.0);
        
        return GestureDetector(
          onTap: () => context.push('/stories/upload'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF006B), Color(0xFFAA00FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF006B).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(Icons.add, color: Colors.white, size: circleSize * 0.45),
              ),
              const SizedBox(height: 6),
              Text(
                'Story Ekle',
                style: TextStyle(
                  fontSize: circleSize > 100 ? 12 : 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleBottomNavTap(BuildContext context, int index) {
    switch (index) {
      case 0: // Story - zaten buradayız
        break;
      case 1: // Eşleş
        context.go('/discover');
        break;
      case 2: // Mesajlar
        context.go('/conversations');
        break;
      case 3: // Aramalar
        context.go('/call-history');
        break;
      case 4: // Market
        context.go('/market');
        break;
    }
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Bildirimler', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(tr('story.no_notifications'), style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderTab(String label, int index) {
    final isSelected = _selectedHeaderTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedHeaderTab = index),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: isSelected ? const LinearGradient(colors: [Color(0xFFFF006B), Color(0xFFAA00FF)]) : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, size: 20, color: Colors.black87),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.black87)),
        ],
      ),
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
              onPressed: _loadStories,
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    // Story ekle butonu + storiler
    final totalItems = _stories.length + 1; // +1 for add button
    
    return RefreshIndicator(
      onRefresh: _loadStories,
      child: CustomScrollView(
        slivers: [
          // İlk satır - 4x grid (Story Ekle + ilk 3 story)
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 12,
                childAspectRatio: 0.7,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index == 0) {
                    // Story Ekle Butonu
                    return _buildAddStoryButton();
                  }
                  if (index - 1 < _stories.length && index <= 3) {
                    return _StoryCircle(
                      story: _stories[index - 1],
                      onTap: () => _viewStory(_stories[index - 1]),
                      isSmall: true,
                    );
                  }
                  return null;
                },
                childCount: (_stories.length + 1).clamp(0, 4),
              ),
            ),
          ),
          // Geri kalan satırlar - 3x grid
          if (_stories.length > 3)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.75,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final storyIndex = index + 3; // Skip first 3
                    if (storyIndex < _stories.length) {
                      return _StoryCircle(
                        story: _stories[storyIndex],
                        onTap: () => _viewStory(_stories[storyIndex]),
                      );
                    }
                    return null;
                  },
                  childCount: _stories.length - 3,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAddStoryButton() {
    return GestureDetector(
      onTap: () => context.push('/stories/upload'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFFF006B), Color(0xFFAA00FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF006B).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 6),
          Text(
            tr('story.add'),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // 1. satır tab chip - ikonlu (home screen ile BİREBİR AYNI RENKLER)
  Widget _buildTabChip(String label, IconData icon, int tabIndex) {
    return GestureDetector(
      onTap: () => context.go('/home?tab=$tabIndex'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.lightBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.lightTextMuted.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.purpleAccent, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: AppTheme.lightTextPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 2. satır text chip - ikonsuz (home screen ile BİREBİR AYNI RENKLER)
  Widget _buildTextChip(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.lightBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.lightTextMuted.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: AppTheme.lightTextPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Yuvarlak Story Görünümü
class _StoryCircle extends StatefulWidget {
  final StoryItem story;
  final VoidCallback onTap;
  final bool isSmall;

  const _StoryCircle({required this.story, required this.onTap, this.isSmall = false});

  @override
  State<_StoryCircle> createState() => _StoryCircleState();
}

class _StoryCircleState extends State<_StoryCircle> {
  @override
  Widget build(BuildContext context) {
    final size = widget.isSmall ? 65.0 : 85.0;
    
    return GestureDetector(
      onTap: widget.onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Yuvarlak Story Container
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Colors.purple, Colors.pink, Colors.orange],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.pink.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(3),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black,
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: ClipOval(
                child: _buildMedia(),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Kullanıcı adı
          SizedBox(
            width: size,
            child: Text(
              widget.story.userNickname ?? tr('story.user'),
              style: TextStyle(
                fontSize: widget.isSmall ? 9 : 11,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Video/Görüntüleme bilgisi
          if (!widget.isSmall)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.story.isVideo) ...[
                  const Icon(Icons.videocam, size: 10, color: Colors.grey),
                  const SizedBox(width: 2),
                ],
                Icon(Icons.visibility, size: 10, color: Colors.grey[600]),
                const SizedBox(width: 2),
                Text(
                  '${widget.story.viewCount}',
                  style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildMedia() {
    if (widget.story.isPhoto) {
      return CachedNetworkImage(
        imageUrl: AppConstants.mediaUrl(widget.story.mediaPath),
        fit: BoxFit.cover,
        width: 85,
        height: 85,
        placeholder: (_, __) => Container(
          color: Colors.grey[800],
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
        errorWidget: (_, __, ___) => Container(
          color: Colors.grey[800],
          child: const Icon(Icons.image, color: Colors.grey, size: 30),
        ),
      );
    } else {
      // Video için thumbnail - ilk kareyi göster 
      // Video URL'sine .jpg ekleyerek sunucu tarafında thumbnail oluşturulabilir
      // veya video'nun kendisini gösterelim
      return Stack(
        fit: StackFit.expand,
        children: [
          // Video thumbnail olarak ilk kare
          CachedNetworkImage(
            imageUrl: _getVideoThumbnailUrl(widget.story.mediaPath),
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(
              color: Colors.grey[900],
              child: const Center(
                child: Icon(Icons.play_circle_filled, color: Colors.white54, size: 30),
              ),
            ),
            errorWidget: (_, __, ___) => Container(
              color: Colors.grey[900],
              child: const Center(
                child: Icon(Icons.play_circle_filled, color: Colors.white, size: 30),
              ),
            ),
          ),
          // Play icon overlay
          Center(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ],
      );
    }
  }

  String _getVideoThumbnailUrl(String videoPath) {
    // Video thumbnail API endpoint'ini kullan
    return AppConstants.videoThumbnailUrl(videoPath);
  }
}

/// WEB için responsive Story Circle
class _WebStoryCircle extends StatelessWidget {
  final StoryItem story;
  final VoidCallback onTap;

  const _WebStoryCircle({required this.story, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Container boyutunu grid hücresine göre ayarla
          final availableWidth = constraints.maxWidth;
          final availableHeight = constraints.maxHeight;
          // Circle boyutu - padding ve metin için yer bırak
          final circleSize = (availableWidth * 0.85).clamp(60.0, 140.0);
          
          return Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Yuvarlak Story Container
              Container(
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Colors.purple, Colors.pink, Colors.orange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(3),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black,
                    border: Border.all(color: Colors.black, width: 2),
                  ),
                  child: ClipOval(
                    child: _buildMedia(circleSize),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              // Kullanıcı adı
              SizedBox(
                width: circleSize,
                child: Text(
                  story.userNickname ?? 'Kullanıcı',
                  style: TextStyle(
                    fontSize: circleSize > 100 ? 12 : 10,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Video/Görüntüleme bilgisi - sadece yeterli alan varsa
              if (availableHeight > circleSize + 40)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (story.isVideo) ...[
                      Icon(Icons.videocam, size: 10, color: Colors.grey),
                      const SizedBox(width: 2),
                    ],
                    Icon(Icons.visibility, size: 10, color: Colors.grey[600]),
                    const SizedBox(width: 2),
                    Text(
                      '${story.viewCount}',
                      style: TextStyle(fontSize: 9, color: Colors.grey[600]),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMedia(double size) {
    if (story.isPhoto) {
      return CachedNetworkImage(
        imageUrl: AppConstants.mediaUrl(story.mediaPath),
        fit: BoxFit.cover,
        width: size,
        height: size,
        placeholder: (_, __) => Container(
          color: Colors.grey[800],
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
        errorWidget: (_, __, ___) => Container(
          color: Colors.grey[800],
          child: Icon(Icons.image, color: Colors.grey, size: size * 0.3),
        ),
      );
    } else {
      return Stack(
        fit: StackFit.expand,
        children: [
          CachedNetworkImage(
            imageUrl: AppConstants.videoThumbnailUrl(story.mediaPath),
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(
              color: Colors.grey[900],
              child: Center(
                child: Icon(Icons.play_circle_filled, color: Colors.white54, size: size * 0.3),
              ),
            ),
            errorWidget: (_, __, ___) => Container(
              color: Colors.grey[900],
              child: Center(
                child: Icon(Icons.play_circle_filled, color: Colors.white, size: size * 0.3),
              ),
            ),
          ),
          Center(
            child: Container(
              padding: EdgeInsets.all(size * 0.04),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: size * 0.22,
              ),
            ),
          ),
        ],
      );
    }
  }
}

/// Story viewer - fullscreen story görüntüleme
class StoryViewerScreen extends ConsumerStatefulWidget {
  final List<StoryItem> stories;
  final int initialIndex;
  final Future<StoryViewResult> Function(StoryItem story) onViewed;

  const StoryViewerScreen({
    super.key,
    required this.stories,
    required this.initialIndex,
    required this.onViewed,
  });

  @override
  ConsumerState<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends ConsumerState<StoryViewerScreen> {
  late PageController _pageController;
  late int _currentIndex;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    _loadCurrentStory();
  }

  Future<void> _loadCurrentStory() async {
    final story = widget.stories[_currentIndex];
    
    // Story izleme API çağrısı ve kredi güncellemesi
    final result = await widget.onViewed(story);
    if (result.success && result.remainingCredits > 0) {
      ref.read(authProvider.notifier).updateCredits(result.remainingCredits);
    }

    if (story.isVideo) {
      _videoController?.dispose();
      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(AppConstants.mediaUrl(story.mediaPath)),
      )..initialize().then((_) {
          if (mounted) {
            setState(() {});
            _videoController?.play();
          }
        });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    _loadCurrentStory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Stories PageView
          PageView.builder(
            controller: _pageController,
            itemCount: widget.stories.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              final story = widget.stories[index];
              return _StoryContent(
                story: story,
                videoController: index == _currentIndex ? _videoController : null,
              );
            },
          ),

          // Top bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: widget.stories[_currentIndex].userProfilePhoto != null
                          ? CachedNetworkImageProvider(
                              AppConstants.mediaUrl(widget.stories[_currentIndex].userProfilePhoto!),
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.stories[_currentIndex].userNickname ?? tr('story.user'),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _formatTime(widget.stories[_currentIndex].createdAt),
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Caption at bottom
          if (widget.stories[_currentIndex].caption != null)
            Positioned(
              bottom: 80,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  widget.stories[_currentIndex].caption!,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          // Mesaj Gönder Butonu
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                  ),
                ),
                child: GestureDetector(
                  onTap: () {
                    // Kullanıcıyla sohbet ekranına git
                    final userId = widget.stories[_currentIndex].userId;
                    Navigator.pop(context);
                    context.push('/chat/$userId');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF006B), Color(0xFFAA00FF)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Mesaj Gönder',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
    if (diff.inHours < 24) return '${diff.inHours} saat önce';
    return '${diff.inDays} gün önce';
  }
}

class _StoryContent extends StatelessWidget {
  final StoryItem story;
  final VideoPlayerController? videoController;

  const _StoryContent({required this.story, this.videoController});

  @override
  Widget build(BuildContext context) {
    if (story.isPhoto) {
      return CachedNetworkImage(
        imageUrl: AppConstants.mediaUrl(story.mediaPath),
        fit: BoxFit.contain,
        placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
        errorWidget: (_, __, ___) => const Center(
          child: Icon(Icons.broken_image, size: 64, color: Colors.white54),
        ),
      );
    }

    if (videoController != null && videoController!.value.isInitialized) {
      return Center(
        child: AspectRatio(
          aspectRatio: videoController!.value.aspectRatio,
          child: VideoPlayer(videoController!),
        ),
      );
    }

    return const Center(child: CircularProgressIndicator());
  }
}
