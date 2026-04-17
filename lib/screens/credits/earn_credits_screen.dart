/// DatingTP - Earn Credits Screen
/// Kredi kazanma ekranı - Reklam izle ve görev yap
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/translation_service.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/app_constants.dart';

class EarnCreditsScreen extends ConsumerStatefulWidget {
  const EarnCreditsScreen({super.key});

  @override
  ConsumerState<EarnCreditsScreen> createState() => _EarnCreditsScreenState();
}

class _EarnCreditsScreenState extends ConsumerState<EarnCreditsScreen> {
  int _selectedHeaderTab = 0;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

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
                color: Colors.white,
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
                  // 1. SATIR: Profil + Tab'lar + Bildirim
                  Row(
                    children: [
                      // Profil Avatarı
                      GestureDetector(
                        onTap: () => context.push('/profile'),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFFFF006B), Color(0xFFAA00FF)],
                            ),
                          ),
                          child: ClipOval(
                            child: user?.profilePhotoPath != null
                                ? CachedNetworkImage(
                                    imageUrl: AppConstants.mediaUrl(user!.profilePhotoPath),
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.person, color: Colors.white, size: 24),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Tab'lar
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildHeaderTab('Yeni', 0),
                              _buildHeaderTab('Yakındaki', 1),
                              _buildHeaderTab('Online', 2),
                              _buildHeaderTab('Favoriler', 3),
                            ],
                          ),
                        ),
                      ),
                      // Bildirim
                      GestureDetector(
                        onTap: () => _showNotifications(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.notifications_outlined, size: 24, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // 2. SATIR: Ara, Kredi Kazan, Online, Favori
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildQuickAction('Ara', Icons.search, () {}),
                      _buildQuickAction('Kredi Kazan', Icons.monetization_on_outlined, () {}),
                      _buildQuickAction('Online', Icons.circle, () {}),
                      _buildQuickAction('Favori', Icons.favorite_outline, () {}),
                    ],
                  ),
                ],
              ),
            ),
            // ========================================
            // BODY - Kredi Kazanma Seçenekleri
            // ========================================
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mevcut Kredi
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF006B), Color(0xFFAA00FF)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.diamond, color: Colors.white, size: 48),
                          const SizedBox(height: 8),
                          Text(
                            '${user?.credits ?? 0}',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            'Mevcut Krediniz',
                            style: TextStyle(fontSize: 14, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Reklam İzle
                    const Text(
                      'Reklam İzle',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    _buildEarnOption(
                      icon: Icons.play_circle_filled,
                      title: 'Video Reklam İzle',
                      subtitle: 'Kısa bir video izleyerek kredi kazan',
                      reward: '+5 Kredi',
                      color: Colors.blue,
                      onTap: () => _watchAd(),
                    ),
                    _buildEarnOption(
                      icon: Icons.image_outlined,
                      title: 'Banner Reklam Görüntüle',
                      subtitle: '30 saniye bekleyerek kredi kazan',
                      reward: '+2 Kredi',
                      color: Colors.green,
                      onTap: () => _viewBannerAd(),
                    ),
                    const SizedBox(height: 24),
                    // Görevler
                    const Text(
                      'Görevler',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    _buildEarnOption(
                      icon: Icons.person_add,
                      title: 'Arkadaş Davet Et',
                      subtitle: 'Arkadaşını davet et, ikisi de kazan',
                      reward: '+50 Kredi',
                      color: Colors.purple,
                      onTap: () => _inviteFriend(),
                    ),
                    _buildEarnOption(
                      icon: Icons.edit,
                      title: 'Profilini Tamamla',
                      subtitle: 'Biyografi ve fotoğraf ekle',
                      reward: '+20 Kredi',
                      color: Colors.orange,
                      onTap: () => context.push('/profile/edit'),
                    ),
                    _buildEarnOption(
                      icon: Icons.star,
                      title: 'Günlük Giriş',
                      subtitle: 'Her gün giriş yap, kredi kazan',
                      reward: '+10 Kredi',
                      color: Colors.amber,
                      onTap: () => _claimDailyReward(),
                    ),
                    _buildEarnOption(
                      icon: Icons.shopping_bag,
                      title: 'Kredi Satın Al',
                      subtitle: 'Hızlı ve kolay kredi paketi al',
                      reward: '',
                      color: Colors.pink,
                      onTap: () => context.push('/market'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // ========================================
      // BOTTOM NAVIGATION BAR
      // ========================================
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 4, // Market sekmesi (Kredi Kazan buradan erişilir)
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

  void _handleBottomNavTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/stories');
        break;
      case 1:
        context.go('/discover');
        break;
      case 2:
        context.go('/conversations');
        break;
      case 3:
        context.go('/call-history');
        break;
      case 4:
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
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('Henüz bildirim yok', style: TextStyle(color: Colors.grey)),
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

  Widget _buildEarnOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required String reward,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            if (reward.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  reward,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _watchAd() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reklam yükleniyor...')),
    );
    // TODO: AdMob entegrasyonu
  }

  void _viewBannerAd() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Banner reklam gösteriliyor...')),
    );
    // TODO: AdMob entegrasyonu
  }

  void _inviteFriend() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Davet linki kopyalandı!')),
    );
    // TODO: Share entegrasyonu
  }

  void _claimDailyReward() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Günlük ödül alındı!')),
    );
    // TODO: API entegrasyonu
  }
}
