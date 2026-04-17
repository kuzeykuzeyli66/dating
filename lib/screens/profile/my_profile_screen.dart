import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../services/user_service.dart';
import '../../services/translation_service.dart';
import '../market/market_screen.dart';

/// My Profile Screen - Kendi profilim
class MyProfileScreen extends ConsumerWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(tr('profile.my_profile'))),
        body: Center(child: Text(tr('auth.not_logged_in'))),
      );
    }

    // WEB için özel layout
    if (kIsWeb) {
      return _buildWebLayout(context, ref, user);
    }

    // MOBİL layout
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Geri butonu ve Düzenle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => context.pop(),
                        ),
                        TextButton.icon(
                          onPressed: () => context.push('/profile/edit'),
                          icon: const Icon(Icons.edit, size: 18),
                          label: Text(tr('common.edit')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Profil fotoğrafı
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF006B), Color(0xFFAA00FF)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF006B).withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(4),
                      child: ClipOval(
                        child: user.profilePhotoPath != null
                            ? CachedNetworkImage(
                                imageUrl: AppConstants.mediaUrl(user.profilePhotoPath),
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: Colors.grey[200],
                                child: Icon(Icons.person, size: 60, color: Colors.grey[400]),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // İsim
                    Text(
                      user.nickname,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Email
                    Text(
                      user.email ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // İstatistikler
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStat(tr('profile.credits'), '${user.credits ?? 0}'),
                        _buildStat(tr('profile.favorites'), '0'),
                        _buildStat(tr('profile.matches'), '0'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Biyografi
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('profile.biography'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Text(
                        user.profile?.biography ?? tr('profile.no_biography'),
                        style: TextStyle(
                          fontSize: 14,
                          color: user.profile?.biography != null ? Colors.black87 : Colors.grey[500],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Menü öğeleri
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildMenuItem(
                      context: context,
                      icon: Icons.person_outline,
                      title: tr('profile.edit_profile'),
                      onTap: () => context.push('/profile/edit'),
                    ),
                    _buildMenuItem(
                      context: context,
                      icon: Icons.star_outline,
                      title: tr('profile.highlight_profile'),
                      subtitle: tr('profile.highlight_desc'),
                      onTap: () => _showHighlightDialog(context, ref),
                    ),
                    _buildMenuItem(
                      context: context,
                      icon: Icons.auto_stories_outlined,
                      title: tr('profile.interesting_story'),
                      subtitle: user.profile?.interestingStory != null ? tr('profile.story_exists') : tr('profile.not_added_yet'),
                      onTap: () => context.push('/profile/edit'),
                    ),
                    _buildMenuItem(
                      context: context,
                      icon: Icons.credit_card,
                      title: tr('profile.buy_credits'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const MarketScreen()),
                      ),  // MarketScreen'e git
                    ),
                    _buildMenuItem(
                      context: context,
                      icon: Icons.favorite_border,
                      title: tr('profile.my_favorites'),
                      onTap: () => context.go('/home?tab=3'),  // Home ekranındaki Favori tab'ına git
                    ),
                    _buildMenuItem(
                      context: context,
                      icon: Icons.photo_camera_outlined,
                      title: tr('profile.my_photos'),
                      subtitle: tr('profile.manage_photos'),
                      onTap: () => context.push('/profile/photos'),
                    ),
                    _buildMenuItem(
                      context: context,
                      icon: Icons.photo_library_outlined,
                      title: tr('profile.my_stories'),
                      onTap: () => context.push('/stories/my'),
                    ),
                    const SizedBox(height: 20),
                    _buildMenuItem(
                      context: context,
                      icon: Icons.logout,
                      title: tr('auth.logout'),
                      isDestructive: true,
                      onTap: () {
                        ref.read(authProvider.notifier).logout();
                        context.go('/login');
                      },
                    ),
                    const SizedBox(height: 10),
                    _buildMenuItem(
                      context: context,
                      icon: Icons.delete_forever,
                      title: tr('profile.delete_account'),
                      isDestructive: true,
                      onTap: () => _showDeleteAccountDialog(context, ref),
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

  void _showFavorites(BuildContext context) {
    // Home ekranında favoriler tabına git
    context.go('/home');
    // TODO: Favoriler tabına geçiş için state yönetimi
  }

  void _showHighlightDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFFF006B), Color(0xFFAA00FF)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.star, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Text(tr('boost.title')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('boost.desc'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 12),
            Text(
              '${tr('boost.benefits_title')}\n• ${tr('boost.feature_1')}\n• ${tr('boost.feature_2')}\n• ${tr('boost.feature_3')}',
              style: TextStyle(fontSize: 14, color: Colors.black87),
            ),
            SizedBox(height: 16),
            Text(
              tr('boost.cost', params: {'cost': '50'}),
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('common.cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF006B),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                // API call
                final userService = UserService();
                final result = await userService.highlightProfile();
                debugPrint('Highlight result: success=${result.success}, message=${result.message}');
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(result.message),
                      backgroundColor: result.success ? Colors.green : Colors.red,
                    ),
                  );
                  // Refresh user data if success
                  if (result.success) {
                    ref.invalidate(authProvider);
                  }
                }
              } catch (e) {
                debugPrint('Highlight error: $e');
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(tr('common.error_occurred', params: {'error': '$e'})),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: Text(tr('profile.highlight_button')),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning, color: Colors.red, size: 28),
            const SizedBox(width: 12),
            Text(tr('profile.delete_account')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('profile.delete_confirm'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Text(
              tr('profile.delete_warning'),
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('common.cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              // TODO: API call for delete account
              ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(tr('profile.account_deleted'))),
                );
              }
            },
            child: Text(tr('profile.delete_my_account')),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? subtitle,
    bool isDestructive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey[200]!),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive ? Colors.red : Colors.black87,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      color: isDestructive ? Colors.red : Colors.black87,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  /// WEB LAYOUT - 2 sütunlu yatay tasarım
  Widget _buildWebLayout(BuildContext context, WidgetRef ref, dynamic user) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // Header bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.pop(),
                ),
                const SizedBox(width: 16),
                Text(
                  tr('profile.my_profile'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => context.push('/profile/edit'),
                  icon: const Icon(Icons.edit, size: 18),
                  label: Text(tr('common.edit')),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFE91E63),
                  ),
                ),
              ],
            ),
          ),
          // İçerik
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;
                final isWideScreen = screenWidth >= 900;
                final profilePanelWidth = isWideScreen 
                    ? (screenWidth >= 1200 ? 350.0 : 280.0) 
                    : screenWidth * 0.9;
                final padding = screenWidth < 600 ? 16.0 : 24.0;
                
                if (isWideScreen) {
                  // 2 SÜTUN LAYOUT (geniş ekran)
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(padding),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // SOL PANEL - Profil bilgileri
                        Container(
                          width: profilePanelWidth,
                          padding: EdgeInsets.all(padding),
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
                          child: _buildProfilePanel(user, profilePanelWidth),
                        ),
                        SizedBox(width: padding),
                        // SAĞ PANEL - Menü kategorileri
                        Expanded(
                          child: _buildMenuPanel(context, ref),
                        ),
                      ],
                    ),
                  );
                } else {
                  // TEK SÜTUN LAYOUT (dar ekran)
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(padding),
                    child: Column(
                      children: [
                        // Profil bilgileri
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(padding),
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
                          child: _buildProfilePanel(user, profilePanelWidth),
                        ),
                        SizedBox(height: padding),
                        // Menü kategorileri
                        _buildMenuPanel(context, ref),
                      ],
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
  
  /// Profil paneli
  Widget _buildProfilePanel(dynamic user, double width) {
    final photoSize = (width * 0.5).clamp(100.0, 200.0);
    
    return Column(
      children: [
        // Profil fotoğrafı
        Container(
          width: photoSize,
          height: photoSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFFFF006B), Color(0xFFAA00FF)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF006B).withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.all(4),
          child: ClipOval(
            child: user.profilePhotoPath != null
                ? CachedNetworkImage(
                    imageUrl: AppConstants.mediaUrl(user.profilePhotoPath),
                    fit: BoxFit.cover,
                  )
                : Container(
                    color: Colors.grey[200],
                    child: Icon(Icons.person, size: photoSize * 0.4, color: Colors.grey[400]),
                  ),
          ),
        ),
        const SizedBox(height: 24),
        // İsim
        Text(
          user.nickname,
          style: TextStyle(
            fontSize: width > 300 ? 28 : 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        // Email
        Text(
          user.email ?? '',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 24),
        // İstatistikler
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            _buildWebStat(tr('profile.credits'), '${user.credits ?? 0}', Icons.diamond, Colors.amber),
            _buildWebStat(tr('profile.favorites'), '0', Icons.favorite, Colors.red),
            _buildWebStat(tr('profile.matches'), '0', Icons.favorite_border, Colors.pink),
          ],
        ),
        const SizedBox(height: 24),
        // Biyografi
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline, size: 18, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    tr('profile.biography'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                user.profile?.biography ?? tr('profile.no_biography'),
                style: TextStyle(
                  fontSize: 14,
                  color: user.profile?.biography != null ? Colors.black87 : Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  /// Menü paneli
  Widget _buildMenuPanel(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // Hesap Ayarları
        _buildWebMenuSection(
          context: context,
          ref: ref,
          title: 'HESAP AYARLARI',
          icon: Icons.settings,
          items: [
            _WebMenuItem(icon: Icons.person_outline, title: 'Profili Düzenle', onTap: () => context.push('/profile/edit')),
            _WebMenuItem(icon: Icons.star_outline, title: 'Profilimi Öne Çıkar', subtitle: '50 kredi', onTap: () => _showHighlightDialog(context, ref)),
            _WebMenuItem(icon: Icons.auto_stories_outlined, title: 'İlginç Olay Ekle', onTap: () => context.push('/profile/edit')),
          ],
        ),
        const SizedBox(height: 16),
        // Kredi & Satın Alma
        _buildWebMenuSection(
          context: context,
          ref: ref,
          title: 'KREDİ & SATIN ALMA',
          icon: Icons.diamond,
          items: [
            _WebMenuItem(icon: Icons.credit_card, title: 'Kredi Satın Al', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const MarketScreen()))),
          ],
        ),
        const SizedBox(height: 16),
        // İçerik Yönetimi
        _buildWebMenuSection(
          context: context,
          ref: ref,
          title: 'İÇERİK YÖNETİMİ',
          icon: Icons.photo_library,
          items: [
            _WebMenuItem(icon: Icons.photo_camera_outlined, title: 'Fotoğraflarım', onTap: () => context.push('/profile/photos')),
            _WebMenuItem(icon: Icons.photo_library_outlined, title: 'Storylerim', onTap: () => context.push('/stories/my')),
            _WebMenuItem(icon: Icons.favorite_border, title: tr('profile.my_favorites'), onTap: () => context.go('/home?tab=3')),
          ],
        ),
        const SizedBox(height: 16),
        // Hesap
        _buildWebMenuSection(
          context: context,
          ref: ref,
          title: 'HESAP',
          icon: Icons.account_circle,
          items: [
            _WebMenuItem(icon: Icons.logout, title: 'Çıkış Yap', onTap: () {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            }),
            _WebMenuItem(icon: Icons.delete_forever, title: 'Hesabımı Sil', isDestructive: true, onTap: () => _showDeleteAccountDialog(context, ref)),
          ],
        ),
      ],
    );
  }

  /// Web istatistik kutusu
  Widget _buildWebStat(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Web menü bölümü
  Widget _buildWebMenuSection({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required IconData icon,
    required List<_WebMenuItem> items,
  }) {
    return Container(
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
          // Başlık
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, size: 20, color: const Color(0xFFE91E63)),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE91E63),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Menü öğeleri
          ...items.map((item) => _buildWebMenuItemWidget(item)),
        ],
      ),
    );
  }

  /// Web menü öğesi widget
  Widget _buildWebMenuItemWidget(_WebMenuItem item) {
    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              item.icon,
              color: item.isDestructive ? Colors.red : Colors.black54,
              size: 22,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 15,
                      color: item.isDestructive ? Colors.red : Colors.black87,
                    ),
                  ),
                  if (item.subtitle != null)
                    Text(
                      item.subtitle!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.grey[400],
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

/// Web menü öğesi modeli
class _WebMenuItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  _WebMenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });
}
