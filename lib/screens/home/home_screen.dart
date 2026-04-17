import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:async';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../services/call_service.dart';
import '../../services/gift_service.dart';
import '../../services/message_service.dart';
import '../../services/api_client.dart';
import '../../services/translation_service.dart';
import '../../services/credit_service.dart';
import '../market/market_screen.dart';
import '../story/stories_screen.dart';
import '../match/discover_screen.dart';
import '../chat/conversations_screen.dart';
import '../chat/chat_screen.dart';
import '../call/call_history_screen.dart';
import '../profile/profile_screen.dart';

/// Home Screen - Ana sayfa
class HomeScreen extends ConsumerStatefulWidget {
  final int? initialTab;
  
  const HomeScreen({super.key, this.initialTab});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final UserService _userService = UserService();
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  int _selectedTabIndex = 2;
  int _selectedNavIndex = 0;
  List<UserListItem> _users = [];
  List<UserListItem> _highlightedUsers = []; // Öne çıkarılanlar
  bool _isLoading = true;
  bool _isSearching = false;
  String? _selectedGenderFilter;
  int _unreadNotificationCount = 0; // Dinamik bildirim sayacı
  int _unreadMessageCount = 0; // Okunmamış mesaj sayacı
  Timer? _unreadTimer; // Periyodik okunmamış mesaj kontrolü
  int? _openConversationId; // Web için açık sohbet ID'si
  int? _openProfileId; // Web için açık profil ID'si

  List<String> get _tabs => [
    tr('home.new_members'),     // 0
    tr('home.nearby'),          // 1
    tr('home.online'),          // 2
    tr('home.favorites'),       // 3
    tr('common.search'),        // 4 - Ara
    tr('home.earn_credits'),    // 5 - Kredi Kazan
    tr('home.market'),          // 6 - Market
  ];

  @override
  void initState() {
    super.initState();
    // Query param'dan gelen tab index'i kullan
    if (widget.initialTab != null && widget.initialTab! >= 0 && widget.initialTab! < 7) {
      _selectedTabIndex = widget.initialTab!;
    }
    _loadUsers();
    _loadUnreadNotificationCount();
    _loadUnreadMessageCount();
    // 30 saniyede bir okunmamış mesaj sayısını güncelle
    _unreadTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _loadUnreadMessageCount();
    });
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Tab parametresi değiştiyse tab'ı güncelle
    if (widget.initialTab != oldWidget.initialTab && 
        widget.initialTab != null && 
        widget.initialTab! >= 0 && 
        widget.initialTab! < 7) {
      setState(() {
        _selectedTabIndex = widget.initialTab!;
      });
      _loadUsers();
    }
  }

  @override
  void dispose() {
    _unreadTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers({String? filter, String? search, String? gender}) async {
    setState(() => _isLoading = true);

    final filterMap = {
      0: 'new',
      1: 'nearby',
      2: 'online',
      3: 'favorites',
    };

    final selectedFilter = filter ?? filterMap[_selectedTabIndex] ?? 'all';

    // Öne çıkarılanları çek
    try {
      final highlightedResult = await _userService.getHighlightedUsers();
      if (mounted) {
        setState(() {
          _highlightedUsers = highlightedResult;
        });
      }
    } catch (e) {
      // Hata olursa boş liste
      _highlightedUsers = [];
    }

    if (_selectedTabIndex == 3) {
      final result = await _userService.getFavorites();
      if (mounted) {
        setState(() {
          _users = result.users;
          _isLoading = false;
        });
      }
    } else {
      final result = await _userService.getUsers(
        filter: selectedFilter,
        search: search,
        gender: gender ?? _selectedGenderFilter,
      );

      // Fallback: Filtre sonucu boşsa ve arama yapılmamışsa, tüm kullanıcıları getir
      if (result.users.isEmpty && search == null && selectedFilter != 'all') {
        final fallbackResult = await _userService.getUsers(
          filter: 'all',
          gender: gender ?? _selectedGenderFilter,
        );
        if (mounted) {
          setState(() {
            _users = fallbackResult.users;
            _isLoading = false;
          });
        }
      } else if (mounted) {
        setState(() {
          _users = result.users;
          _isLoading = false;
        });
      }
    }
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      _loadUsers();
      return;
    }
    _loadUsers(search: query);
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        // StatefulBuilder ile modal kendi state'ini yönetebilir
        Future<List<Map<String, dynamic>>>? notifFuture;
        return StatefulBuilder(
          builder: (context, setModalState) {
            notifFuture ??= _loadNotificationsFromApi();
            return DraggableScrollableSheet(
              initialChildSize: 0.6,
              minChildSize: 0.3,
              maxChildSize: 0.9,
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
                        const Icon(Icons.notifications, color: AppTheme.primaryColor),
                        const SizedBox(width: 12),
                        Text(
                          tr('home.notifications'),
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () async {
                            final api = ApiClient.instance;
                            try {
                              await api.post('/notifications/read-all', data: {});
                              // Ana ekran bildirim sayacını güncelle
                              setState(() {
                                _unreadNotificationCount = 0;
                              });
                              // Modal içindeki listeyi yenile
                              setModalState(() {
                                notifFuture = _loadNotificationsFromApi();
                              });
                              if (mounted) {
                                ScaffoldMessenger.of(modalContext).showSnackBar(
                                  SnackBar(content: Text(tr('home.all_notifications_read'))),
                                );
                              }
                            } catch (_) {}
                          },
                          child: Text(tr('common.mark_all_read')),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: notifFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        final notifications = snapshot.data ?? [];

                        if (notifications.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.notifications_off, size: 64, color: AppTheme.textMuted),
                                const SizedBox(height: 16),
                                Text(
                                  tr('empty.no_notifications'),
                                  style: TextStyle(color: AppTheme.textMuted, fontSize: 16),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          controller: scrollController,
                          itemCount: notifications.length,
                          itemBuilder: (context, index) {
                            final notif = notifications[index];
                            final isRead = notif['is_read'] == true || notif['is_read'] == 1;
                            return _buildNotificationItem(
                              icon: _getNotificationIcon(notif['type']),
                              color: _getNotificationColor(notif['type']),
                              title: notif['title'] ?? 'Bildirim',
                              message: notif['body'] ?? '',
                              time: _formatNotificationTime(notif['created_at']),
                              isRead: isRead,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _loadUnreadNotificationCount() async {
    try {
      final api = ApiClient.instance;
      final response = await api.get('/notifications/unread-count');
      if (response.data['success'] == true && mounted) {
        setState(() {
          _unreadNotificationCount = response.data['data']['unread_count'] ?? 0;
        });
      }
    } catch (e) {
      // Hata durumunda sessizce geç
    }
  }

  Future<void> _loadUnreadMessageCount() async {
    try {
      final api = ApiClient.instance;
      final response = await api.get('/conversations');
      if (response.data['success'] == true && mounted) {
        setState(() {
          _unreadMessageCount = response.data['data']['total_unread'] ?? 0;
        });
      }
    } catch (e) {
      // Hata durumunda sessizce geç
    }
  }

  Future<List<Map<String, dynamic>>> _loadNotificationsFromApi() async {
    try {
      final api = ApiClient.instance;
      final response = await api.get('/notifications');
      if (response.data['success'] == true) {
        final List<dynamic> notifications = response.data['data']['notifications'] ?? [];
        return notifications.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  IconData _getNotificationIcon(String? type) {
    switch (type) {
      case 'like': return Icons.favorite;
      case 'message': return Icons.chat_bubble;
      case 'gift': return Icons.card_giftcard;
      case 'match': return Icons.favorite_border;
      case 'visit': return Icons.visibility;
      default: return Icons.notifications;
    }
  }

  Color _getNotificationColor(String? type) {
    switch (type) {
      case 'like': return AppTheme.primaryColor;
      case 'message': return AppTheme.accentBlue;
      case 'gift': return AppTheme.accentGold;
      case 'match': return Colors.purple;
      case 'visit': return Colors.teal;
      default: return AppTheme.textMuted;
    }
  }

  String _formatNotificationTime(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);
      
      if (diff.inMinutes < 60) {
        return tr('time.minutes_ago_tr', params: {'count': '${diff.inMinutes}'});
      } else if (diff.inHours < 24) {
        return tr('time.hours_ago_tr', params: {'count': '${diff.inHours}'});
      } else {
        return tr('time.days_ago', params: {'count': '${diff.inDays}'});
      }
    } catch (e) {
      return '';
    }
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
    required String time,
    bool isRead = false,
  }) {
    return ListTile(
      tileColor: isRead ? null : color.withOpacity(0.03),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color.withOpacity(isRead ? 0.05 : 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: isRead ? color.withOpacity(0.5) : color),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
          color: isRead ? AppTheme.textSecondary : null,
        ),
      ),
      subtitle: Text(message, style: TextStyle(color: AppTheme.textSecondary)),
      trailing: Text(time, style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
    );
  }

  void _showFilterDialog() {
    // Yaş aralığı değişkenleri
    RangeValues ageRange = const RangeValues(18, 50);
    String? selectedCountry;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr('filter.title'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Cinsiyet
              Text(
                tr('filter.gender'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildFilterChip(
                    label: tr('filter.all'),
                    isSelected: _selectedGenderFilter == null,
                    onTap: () => setModalState(() => _selectedGenderFilter = null),
                    gradient: const LinearGradient(colors: [Color(0xFF667eea), Color(0xFF764ba2)]),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: tr('common.male'),
                    isSelected: _selectedGenderFilter == 'male',
                    onTap: () => setModalState(() => _selectedGenderFilter = 'male'),
                    gradient: const LinearGradient(colors: [Color(0xFF11998e), Color(0xFF38ef7d)]),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: tr('common.female'),
                    isSelected: _selectedGenderFilter == 'female',
                    onTap: () => setModalState(() => _selectedGenderFilter = 'female'),
                    gradient: const LinearGradient(colors: [Color(0xFFFF006B), Color(0xFFFF6B9D)]),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Yaş Aralığı
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr('filter.age_range'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFFF006B), Color(0xFFAA00FF)]),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${ageRange.start.round()} - ${ageRange.end.round()}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: const Color(0xFFFF006B),
                  inactiveTrackColor: Colors.grey[200],
                  thumbColor: const Color(0xFFFF006B),
                  overlayColor: const Color(0xFFFF006B).withOpacity(0.2),
                  rangeThumbShape: const RoundRangeSliderThumbShape(enabledThumbRadius: 12),
                ),
                child: RangeSlider(
                  values: ageRange,
                  min: 18,
                  max: 70,
                  divisions: 52,
                  onChanged: (values) => setModalState(() => ageRange = values),
                ),
              ),
              const SizedBox(height: 24),
              
              // Ülke Seçimi
              Text(
                tr('filter.country'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildFilterChip(
                    label: tr('filter.all'),
                    isSelected: selectedCountry == null,
                    onTap: () => setModalState(() => selectedCountry = null),
                    gradient: const LinearGradient(colors: [Color(0xFF667eea), Color(0xFF764ba2)]),
                  ),
                  _buildFilterChip(
                    label: tr('country.turkey'),
                    isSelected: selectedCountry == 'TR',
                    onTap: () => setModalState(() => selectedCountry = 'TR'),
                  ),
                  _buildFilterChip(
                    label: tr('country.germany'),
                    isSelected: selectedCountry == 'DE',
                    onTap: () => setModalState(() => selectedCountry = 'DE'),
                  ),
                  _buildFilterChip(
                    label: tr('country.netherlands'),
                    isSelected: selectedCountry == 'NL',
                    onTap: () => setModalState(() => selectedCountry = 'NL'),
                  ),
                  _buildFilterChip(
                    label: tr('country.france'),
                    isSelected: selectedCountry == 'FR',
                    onTap: () => setModalState(() => selectedCountry = 'FR'),
                  ),
                  _buildFilterChip(
                    label: tr('country.uk'),
                    isSelected: selectedCountry == 'GB',
                    onTap: () => setModalState(() => selectedCountry = 'GB'),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              // Uygula Butonu
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  setState(() {});
                  _loadUsers(gender: _selectedGenderFilter);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF006B), Color(0xFFAA00FF)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF006B).withOpacity(0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Text(
                    tr('filter.apply'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Gradient? gradient,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected ? (gradient ?? const LinearGradient(colors: [Color(0xFFFF006B), Color(0xFFAA00FF)])) : null,
          color: isSelected ? null : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? null : Border.all(color: Colors.grey[300]!),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _showSettingsDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor,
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                tr('settings.title'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(tr('settings.language')),
              subtitle: Text(tr('common.turkish')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(tr('settings.language_info'))),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: Text(tr('settings.notifications')),
              trailing: Switch(
                value: true,
                onChanged: (value) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(tr(value ? 'settings.notifications_on' : 'settings.notifications_off'))),
                  );
                },
                activeColor: AppTheme.primaryColor,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode),
              title: Text(tr('settings.theme')),
              subtitle: Text(tr('settings.dark')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(tr('settings.privacy_policy')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(tr('settings.terms')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showHelpDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor,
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                tr('home.help'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.question_answer),
              title: Text(tr('home.faq')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: Text(tr('home.contact_us')),
              subtitle: const Text('destek@datingtp.com'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.bug_report_outlined),
              title: Text(tr('home.report_bug')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(tr('settings.version')),
              subtitle: const Text('1.0.0'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _handleBottomNavTap(int index) {
    setState(() => _selectedNavIndex = index);
    
    switch (index) {
      case 0:
        // Story
        context.push('/stories');
        break;
      case 1:
        // Eşleş - Discover
        context.push('/discover');
        break;
      case 2:
        // Mesajlar
        context.push('/conversations').then((_) {
          // Mesajlar ekranından dönünce sayacı güncelle
          _loadUnreadMessageCount();
        });
        break;
      case 3:
        // Arama geçmişi
        context.push('/call-history');
        break;
      case 4:
        // Market - Full screen aç
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const MarketScreen()),
        );
        break;
    }
  }

  void _showMarketDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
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
                  const Icon(Icons.shopping_bag, color: AppTheme.accentGold),
                  const SizedBox(width: 12),
                  Text(
                    tr('home.credit_store'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildCreditPackage(
                    credits: 50,
                    price: '₺29.99',
                    bonus: null,
                  ),
                  _buildCreditPackage(
                    credits: 100,
                    price: '₺49.99',
                    bonus: '+10 Bonus',
                  ),
                  _buildCreditPackage(
                    credits: 250,
                    price: '₺99.99',
                    bonus: '+50 Bonus',
                    isPopular: true,
                  ),
                  _buildCreditPackage(
                    credits: 500,
                    price: '₺179.99',
                    bonus: '+150 Bonus',
                  ),
                  _buildCreditPackage(
                    credits: 1000,
                    price: '₺299.99',
                    bonus: '+400 Bonus',
                    isBest: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreditPackage({
    required int credits,
    required String price,
    String? bonus,
    bool isPopular = false,
    bool isBest = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: isPopular || isBest
            ? LinearGradient(
                colors: isPopular
                    ? [AppTheme.primaryColor.withOpacity(0.2), AppTheme.secondaryColor.withOpacity(0.2)]
                    : [AppTheme.accentGold.withOpacity(0.2), AppTheme.accentGold.withOpacity(0.1)],
              )
            : null,
        color: isPopular || isBest ? null : AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPopular
              ? AppTheme.primaryColor
              : isBest
                  ? AppTheme.accentGold
                  : AppTheme.textMuted.withOpacity(0.3),
          width: isPopular || isBest ? 2 : 1,
        ),
      ),
      child: Stack(
        children: [
          if (isPopular || isBest)
            Positioned(
              top: 0,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isPopular ? AppTheme.primaryColor : AppTheme.accentGold,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                ),
                child: Text(
                  isPopular ? 'Popüler' : 'En İyi Değer',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.monetization_on,
                    color: AppTheme.accentGold,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trArgs('credit.balance', {'balance': credits.toString()}),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (bonus != null)
                        Text(
                          bonus,
                          style: const TextStyle(
                            color: AppTheme.successColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(trArgs('snackbar.credit_purchase_started', {'credits': credits.toString()}))),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isPopular || isBest ? null : AppTheme.surfaceColor,
                    foregroundColor: isPopular || isBest ? Colors.white : AppTheme.textPrimary,
                  ),
                  child: Text(price),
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
    // Web için özel tasarım
    if (kIsWeb) {
      return _buildWebLayout();
    }
    // Mobil için mevcut tasarım
    return _buildMobileLayout();
  }

  /// WEB LAYOUT - Responsive: Sidebar + Header + Content
  Widget _buildWebLayout() {
    final user = ref.watch(currentUserProvider);
    
    return Scaffold(
      key: _scaffoldKey,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final showSidebar = screenWidth >= 900;
          final sidebarWidth = screenWidth >= 1200 ? 260.0 : 200.0;
          
          if (showSidebar) {
            // SIDEBAR GÖRÜNÜR (>= 900px)
            return Row(
              children: [
                // SOL SIDEBAR
                _buildWebSidebar(width: sidebarWidth),
                // SAĞ TARAF - Header + Content
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFFFFFF),
                          Color(0xFFFCE4EC),
                          Color(0xFFF8BBD9),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        // HEADER
                        _buildWebHeader(user),
                        // CONTENT
                        Expanded(
                          child: _buildWebContent(screenWidth - sidebarWidth),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          } else {
            // SIDEBAR GİZLİ (< 900px) - Hamburger menü
            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFFFFF),
                    Color(0xFFFCE4EC),
                    Color(0xFFF8BBD9),
                  ],
                ),
              ),
              child: Column(
                children: [
                  // HEADER with hamburger menu
                  _buildWebHeaderCompact(user),
                  // CONTENT
                  Expanded(
                    child: _buildWebContent(screenWidth),
                  ),
                ],
              ),
            );
          }
        },
      ),
      // Drawer for mobile-like sidebar
      drawer: _buildWebDrawer(),
    );
  }
  
  /// Web content seçici - hangi içerik gösterilecek
  Widget _buildWebContent(double availableWidth) {
    if (_openProfileId != null) {
      return _buildWebProfileContent();
    }
    switch (_selectedTabIndex) {
      case 4:
        return _buildWebSearchContent(availableWidth);
      case 5:
        return _buildEarnCreditsContent();
      case 6:
        return _buildMarketContent();
      case 7:
        return _buildWebStoryContent();
      case 8:
        return _buildWebMatchContent();
      case 9:
        return _buildWebMessagesContent();
      case 10:
        return _buildWebCallsContent();
      default:
        return _buildWebProfileGrid(availableWidth);
    }
  }
  
  /// Grid sütun sayısı hesaplama
  int _getGridColumnCount(double width) {
    if (width < 500) return 2;
    if (width < 700) return 3;
    if (width < 1000) return 4;
    if (width < 1300) return 5;
    return 6;
  }
  
  /// Responsive padding hesaplama
  double _getResponsivePadding(double width) {
    if (width < 600) return 12.0;
    if (width < 900) return 16.0;
    return 20.0;
  }
  
  /// Compact header for narrow screens (< 900px)
  Widget _buildWebHeaderCompact(user) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
          ),
        ],
      ),
      child: Row(
        children: [
          // Hamburger menu
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.black87),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          // Logo
          Image.asset('images/assets/applogo.png', width: 36, height: 36),
          const Spacer(),
          // Notifications
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: Colors.black54),
                onPressed: _showNotifications,
              ),
              if (_unreadNotificationCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$_unreadNotificationCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
          // Profile
          GestureDetector(
            onTap: _showProfileMenu,
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.primaryColor,
              child: user != null && user.profilePhotoPath != null
                  ? ClipOval(
                      child: Image.network(
                        AppConstants.mediaUrl(user.profilePhotoPath!),
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.person, color: Colors.white, size: 20),
                      ),
                    )
                  : const Icon(Icons.person, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
  
  /// Web Drawer (sidebar as drawer for narrow screens)
  Widget _buildWebDrawer() {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFCE4EC)],
          ),
        ),
        child: Column(
          children: [
            // Logo
            Container(
              padding: const EdgeInsets.all(20),
              child: Image.asset('images/assets/applogo.png', width: 80, height: 80),
            ),
            const Divider(height: 1),
            // Menu items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _buildDrawerItem(0, Icons.fiber_new, tr('home.new_members')),
                  _buildDrawerItem(1, Icons.location_on, tr('home.nearby')),
                  _buildDrawerItem(2, Icons.circle, tr('home.online'), isOnline: true),
                  _buildDrawerItem(3, Icons.favorite, tr('home.favorites')),
                  _buildDrawerItem(4, Icons.search, tr('common.search')),
                  _buildDrawerItem(5, Icons.monetization_on, tr('home.earn_credits')),
                  const Divider(height: 20),
                  _buildDrawerItem(7, Icons.photo_camera, tr('home.story')),
                  _buildDrawerItem(8, Icons.swipe, tr('home.match')),
                  _buildDrawerItem(9, Icons.chat_bubble_outline, tr('home.messages')),
                  _buildDrawerItem(10, Icons.history, tr('home.calls')),
                ],
              ),
            ),
            // Settings
            ListTile(
              leading: const Icon(Icons.settings, color: Colors.black54),
              title: Text(tr('settings.title'), style: const TextStyle(color: Colors.black54)),
              onTap: () {
                Navigator.pop(context);
                _showProfileMenu();
              },
            ),
          ],
        ),
      ),
    );
  }
  
  /// Drawer menu item
  Widget _buildDrawerItem(int index, IconData icon, String label, {bool isOnline = false}) {
    final isSelected = _selectedTabIndex == index;
    return ListTile(
      leading: Icon(
        icon,
        color: isOnline ? Colors.green : (isSelected ? AppTheme.primaryColor : Colors.black54),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppTheme.primaryColor : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onTap: () {
        setState(() => _selectedTabIndex = index);
        Navigator.pop(context);
      },
    );
  }

  /// WEB SIDEBAR - Responsive genişlik
  Widget _buildWebSidebar({double width = 260}) {
    final isCompact = width < 220;
    return Container(
      width: width,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFFFF), // Beyaz
            Color(0xFFFCE4EC), // Açık pembe
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // App Logo
          Container(
            padding: const EdgeInsets.all(20),
            child: Image.asset(
              'images/assets/applogo.png',
              width: 80,
              height: 80,
            ),
          ),
          const Divider(height: 1),
          // Menü itemları
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildWebSidebarItem(0, Icons.fiber_new, tr('home.new_members')),
                _buildWebSidebarItem(1, Icons.location_on, tr('home.nearby')),
                _buildWebSidebarItem(2, Icons.circle, tr('home.online'), isOnline: true),
                _buildWebSidebarItem(3, Icons.favorite, tr('home.favorites')),
                _buildWebSidebarItem(4, Icons.search, tr('common.search')),
                _buildWebSidebarItem(5, Icons.monetization_on, tr('home.earn_credits')),
                const Divider(height: 20),
                // Bottom nav içerikleri - sidebar içinde kalacak
                _buildWebSidebarItem(7, Icons.photo_camera, tr('home.story')),
                _buildWebSidebarItem(8, Icons.swipe, tr('home.match')),
                _buildWebSidebarItem(9, Icons.chat_bubble_outline, tr('home.messages')),
                _buildWebSidebarItem(10, Icons.history, tr('home.calls')),
              ],
            ),
          ),
          // Alt kısım - Profil menü
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.white12)),
            ),
            child: InkWell(
              onTap: _showProfileMenu,
              child: Row(
                children: [
                  Icon(Icons.settings, color: Colors.black54),
                  const SizedBox(width: 12),
                  Text(tr('settings.title'), style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Web Sidebar Item
  Widget _buildWebSidebarItem(int index, IconData icon, String label, {bool isOnline = false, VoidCallback? onTap}) {
    final isSelected = _selectedTabIndex == index;
    return InkWell(
      onTap: onTap ?? () {
        setState(() => _selectedTabIndex = index);
        if (index >= 0 && index < 4) _loadUsers();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor.withOpacity(0.15) : null,
          border: Border(
            left: BorderSide(
              color: isSelected ? AppTheme.primaryColor : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: isOnline ? AppTheme.onlineColor : (isSelected ? const Color(0xFFE91E63) : Colors.black54),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFFE91E63) : Colors.black87,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// WEB HEADER - 60px yükseklik
  Widget _buildWebHeader(user) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 24),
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
      child: Row(
        children: [
          // Sol boşluk
          const Spacer(),
          // Sağ taraf - Market, Nick, Profil, Bildirim
          // Market
          InkWell(
            onTap: () => setState(() => _selectedTabIndex = 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _selectedTabIndex == 6 ? AppTheme.primaryColor.withOpacity(0.15) : null,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.shopping_bag_outlined, color: const Color(0xFFE91E63), size: 20),
                  const SizedBox(width: 8),
                  Text(tr('home.market'), style: const TextStyle(color: Color(0xFFE91E63), fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 24),
          // Nick
          Text(
            user?.nickname ?? '',
            style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500, fontSize: 15),
          ),
          const SizedBox(width: 16),
          // Profil fotosu
          GestureDetector(
            onTap: () => context.push('/profile'),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.purpleGradient,
              ),
              child: user?.profilePhotoPath != null
                  ? ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: AppConstants.mediaUrl(user!.profilePhotoPath),
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => const Icon(Icons.person, color: Colors.white, size: 18),
                      ),
                    )
                  : const Icon(Icons.person, color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 16),
          // Bildirim
          GestureDetector(
            onTap: _showNotifications,
            child: Stack(
              children: [
                Icon(Icons.notifications_outlined, color: AppTheme.textSecondary, size: 24),
                if (_unreadNotificationCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        _unreadNotificationCount > 99 ? '99+' : '$_unreadNotificationCount',
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// WEB SEARCH CONTENT - Responsive grid
  Widget _buildWebSearchContent(double availableWidth) {
    final padding = _getResponsivePadding(availableWidth);
    final columnCount = _getGridColumnCount(availableWidth);
    
    return Padding(
      padding: EdgeInsets.all(padding),
      child: Column(
        children: [
          // Arama alanı
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black12),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: Colors.black54),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.black87),
                    decoration: InputDecoration(
                      hintText: tr('home.search_by_nickname'),
                      hintStyle: const TextStyle(color: Colors.black38),
                      border: InputBorder.none,
                    ),
                    onSubmitted: _performSearch,
                    onChanged: (value) {
                      if (value.length >= 3) {
                        _performSearch(value);
                      }
                    },
                  ),
                ),
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear, color: Colors.black54),
                    onPressed: () {
                      _searchController.clear();
                      _loadUsers();
                    },
                  ),
                IconButton(
                  icon: const Icon(Icons.tune, color: Colors.black54),
                  onPressed: _showFilterDialog,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Cinsiyet filtresi chip
          if (_selectedGenderFilter != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Chip(
                label: Text(_selectedGenderFilter == 'male' ? 'Erkek' : 'Kadın'),
                deleteIcon: const Icon(Icons.close, size: 18),
                onDeleted: () {
                  setState(() => _selectedGenderFilter = null);
                  _loadUsers();
                },
              ),
            ),
          // Grid
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _users.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 64, color: Colors.black26),
                            const SizedBox(height: 16),
                            Text(tr('home.no_results'), style: const TextStyle(color: Colors.black54)),
                          ],
                        ),
                      )
                    : GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columnCount,
                          childAspectRatio: 265 / 400,
                          crossAxisSpacing: padding * 0.8,
                          mainAxisSpacing: padding * 0.8,
                        ),
                        itemCount: _users.length,
                        itemBuilder: (context, index) {
                          return _buildProfileCard(_users[index]);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  /// WEB PROFILE GRID - Responsive sütun sayısı
  Widget _buildWebProfileGrid(double availableWidth) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_users.isEmpty && _highlightedUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search, size: 64, color: AppTheme.textMuted),
            const SizedBox(height: 16),
            Text(tr('home.no_users_found'), style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      );
    }

    final columnCount = _getGridColumnCount(availableWidth);
    final padding = _getResponsivePadding(availableWidth);

    return RefreshIndicator(
      onRefresh: () => _loadUsers(),
      child: GridView.builder(
        padding: EdgeInsets.all(padding),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columnCount,
          childAspectRatio: 265 / 400,
          crossAxisSpacing: padding * 0.8,
          mainAxisSpacing: padding * 0.8,
        ),
        itemCount: _highlightedUsers.length + _users.length,
        itemBuilder: (context, index) {
          if (index < _highlightedUsers.length) {
            return _buildProfileCard(_highlightedUsers[index], isHighlighted: true);
          }
          final userIndex = index - _highlightedUsers.length;
          return _buildProfileCard(_users[userIndex]);
        },
      ),
    );
  }

  /// WEB STORY CONTENT - StoriesScreen embed
  Widget _buildWebStoryContent() {
    return const StoriesScreen();
  }

  /// WEB MATCH CONTENT - DiscoverScreen embed
  Widget _buildWebMatchContent() {
    return const DiscoverScreen();
  }

  /// WEB MESSAGES CONTENT - Sohbet açıksa ChatScreen, değilse ConversationsScreen
  Widget _buildWebMessagesContent() {
    // Sohbet açıksa ChatScreen göster
    if (_openConversationId != null) {
      return Column(
        children: [
          // Geri butonu
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black87),
                  onPressed: () {
                    setState(() => _openConversationId = null);
                  },
                ),
                const Text('Sohbetlere Dön', style: TextStyle(color: Colors.black87)),
              ],
            ),
          ),
          // ChatScreen
          Expanded(
            child: ChatScreen(
              conversationId: _openConversationId!,
            ),
          ),
        ],
      );
    }
    // Sohbet listesi
    return ConversationsScreen(
      onConversationTap: (conversationId) {
        setState(() => _openConversationId = conversationId);
      },
    );
  }

  /// WEB CALLS CONTENT - CallHistoryScreen embed
  Widget _buildWebCallsContent() {
    return const CallHistoryScreen();
  }

  /// MOBİL LAYOUT - Mevcut tasarım (değişmedi)
  Widget _buildMobileLayout() {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      body: Column(
        children: [
          // Status bar için boşluk
          SizedBox(height: MediaQuery.of(context).padding.top),
          _buildAppBar(user),
          Expanded(
            child: _selectedTabIndex == 4
                ? _buildSearchContent()
                : _buildProfileGrid(),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildAppBar(user) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMd,
        vertical: AppTheme.spacingSm,
      ),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. SATIR: Profil + Yeni Üyeler, Yakındakiler, Online, Favoriler + Bildirim
          Row(
            children: [
              // Sol - Profil resmi
              GestureDetector(
                onTap: () => context.push('/profile'),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppTheme.purpleGradient,
                  ),
                  child: user?.profilePhotoPath != null
                      ? ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: AppConstants.mediaUrl(user!.profilePhotoPath),
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) =>
                                const Icon(Icons.person, color: Colors.white, size: 16),
                          ),
                        )
                      : const Icon(Icons.person, color: Colors.white, size: 16),
                ),
              ),
              const SizedBox(width: 6),
              // Orta - 1. satır sekmeleri (ortadanık)
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTabChip(0, tr('home.new_members'), Icons.fiber_new),
                    const SizedBox(width: 6),
                    _buildTabChip(1, tr('home.nearby'), Icons.location_on),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // Sağ - Bildirim ikonu
              GestureDetector(
                onTap: _showNotifications,
                child: Stack(
                  children: [
                    Icon(Icons.notifications_outlined, 
                      color: AppTheme.purpleAccent, size: 24),
                    if (_unreadNotificationCount > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            _unreadNotificationCount > 99 ? '99+' : '$_unreadNotificationCount', 
                            style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // 2. SATIR: Ara, Kredi Kazan, Online, Favori (ikonsuz, ortalanmış)
          SizedBox(
            height: 32,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTextTabChip(4, tr('home.search')),
                const SizedBox(width: 6),
                _buildTextTabChip(5, tr('home.earn_credits')),
                const SizedBox(width: 6),
                _buildTextTabChip(2, tr('home.online')),
                const SizedBox(width: 6),
                _buildTextTabChip(3, tr('home.favorites')),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildTabChip(int index, String label, IconData icon, {bool isOnline = false}) {
    final isSelected = _selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedTabIndex = index);
        if (index < 4) _loadUsers();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.purpleAccent : AppTheme.lightBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.purpleAccent : AppTheme.lightTextMuted.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon, 
              size: 14, 
              color: isOnline && !isSelected 
                  ? AppTheme.onlineColor 
                  : (isSelected ? Colors.white : AppTheme.purpleAccent),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? Colors.white : AppTheme.lightTextPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // İkonsuz tab chip (2. satır için)
  Widget _buildTextTabChip(int index, String label) {
    final isSelected = _selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        if (index == 5) {
          // Kredi Kazan - EarnCreditsScreen'e yönlendir
          context.push('/earn-credits');
          return;
        }
        if (index == 6) {
          // Market - MarketScreen aç
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const MarketScreen()),
          );
          return;
        }
        setState(() => _selectedTabIndex = index);
        if (index < 4) _loadUsers();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.purpleAccent : AppTheme.lightBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.purpleAccent : AppTheme.lightTextMuted.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? Colors.white : AppTheme.lightTextPrimary,
          ),
        ),
      ),
    );
  }
  
  Widget _buildActionChip(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: AppTheme.purpleGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
        itemCount: _tabs.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedTabIndex == index;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(_tabs[index]),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() => _selectedTabIndex = index);
                  if (index < 4) _loadUsers();
                }
              },
              backgroundColor: AppTheme.surfaceColor,
              selectedColor: AppTheme.primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileGrid() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search, size: 64, color: AppTheme.textMuted),
            const SizedBox(height: 16),
            Text(tr('home.no_users_found'), style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadUsers(),
      child: GridView.builder(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65, // Daha uzun kartlar (0.75'ten küçük)
          crossAxisSpacing: 10,   // Yatay boşluk azaltıldı
          mainAxisSpacing: 10,    // Dikey boşluk azaltıldı
        ),
        // Öne çıkarılanlar EN ÖNDE + normal kullanıcılar
        itemCount: _highlightedUsers.length + _users.length,
        itemBuilder: (context, index) {
          // İlk sırada öne çıkarılanlar
          if (index < _highlightedUsers.length) {
            return _buildProfileCard(_highlightedUsers[index], isHighlighted: true);
          }
          // Sonra normal kullanıcılar
          final userIndex = index - _highlightedUsers.length;
          return _buildProfileCard(_users[userIndex]);
        },
      ),
    );
  }

  Widget _buildProfileCard(UserListItem user, {bool isHighlighted = false}) {
    final buttonColor = AppTheme.primaryColor; // Tek renk - mor/pembe
    
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightCard,
        borderRadius: BorderRadius.circular(16),
        // Öne çıkarılanlara altın çerçeve
        border: isHighlighted ? Border.all(color: Colors.amber, width: 3) : null,
        boxShadow: [
          BoxShadow(
            color: isHighlighted ? Colors.amber.withOpacity(0.3) : Colors.black.withOpacity(0.08),
            blurRadius: isHighlighted ? 16 : 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Profil fotoğrafı
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Profil fotoğrafı
                GestureDetector(
                  onTap: () {
                    if (kIsWeb) {
                      setState(() => _openProfileId = user.id);
                    } else {
                      context.push('/profile/${user.id}');
                    }
                  },
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: user.profilePhoto != null
                        ? CachedNetworkImage(
                            imageUrl: AppConstants.mediaUrl(user.profilePhoto),
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: AppTheme.lightBackground,
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppTheme.purpleAccent,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: AppTheme.lightBackground,
                              child: Icon(Icons.person, size: 60, color: AppTheme.lightTextMuted),
                            ),
                          )
                        : Container(
                            color: AppTheme.lightBackground,
                            child: Icon(Icons.person, size: 60, color: AppTheme.lightTextMuted),
                          ),
                  ),
                ),
                // Öne çıkarılmış badge - Sol üst
                if (isHighlighted)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Colors.amber, Colors.orange]),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.5),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            tr('home.highlighted'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Aksiyon butonları - SAĞ ALTTA HEPSİ
                // Favori üstte, Hediye ortada, Görüntülü+Sesli+Sohbet altta yanyana
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // 1. Favori
                      _buildCardActionButton(
                        _selectedTabIndex == 3 ? Icons.heart_broken : Icons.favorite,
                        buttonColor,
                        () => _toggleFavorite(user),
                      ),
                      const SizedBox(height: 4),
                      // 2. Hediye
                      _buildCardActionButton(Icons.card_giftcard, buttonColor, () => _showGiftDialog(user)),
                      const SizedBox(height: 4),
                      // 3. Görüntülü + Sesli + Sohbet (yanyana)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (user.canVideoCall) ...[
                            _buildCardActionButton(Icons.videocam, buttonColor, () => _initiateCall(user, 'video')),
                            const SizedBox(width: 4),
                          ],
                          if (user.canAudioCall) ...[
                            _buildCardActionButton(Icons.call, buttonColor, () => _initiateCall(user, 'audio')),
                            const SizedBox(width: 4),
                          ],
                          _buildCardActionButton(Icons.chat_bubble, buttonColor, () => _startChat(user)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Alt bilgi - Rumuz, yaş, ülke, mesafe, online
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.lightCard,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Rumuz, yaş
                      Text(
                        '${user.nickname}${user.age != null ? ', ${user.age}' : ''}',
                        style: TextStyle(
                          color: AppTheme.lightTextPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // Mesafe
                      if (user.distance != null)
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 12, color: AppTheme.purpleAccent),
                            const SizedBox(width: 2),
                            Text(
                              user.distance!.text,
                              style: TextStyle(
                                color: AppTheme.lightTextSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                // Ülke bayrağı
                if (user.countryFlag != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(user.countryFlag!, style: const TextStyle(fontSize: 18)),
                  ),
                // Online durumu
                if (user.isOnline)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(Icons.circle, size: 10, color: AppTheme.onlineColor),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCardActionButton(IconData icon, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.9),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
      ),
    );
  }
  
  // Arama başlatma
  Future<void> _initiateCall(UserListItem user, String callType) async {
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
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppTheme.purpleAccent,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Bağlanıyor...',
                style: TextStyle(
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
    
    final result = await callService.initiateCall(botId: user.id, callType: callType);
    
    if (!mounted) return;
    Navigator.of(context).pop(); // Loading kapat
    
    if (result.success && result.mediaFile != null) {
      // Arama ekranına yönlendir (callId ile - tekrar initiateCall çağrılmasın)
      if (callType == 'video') {
        context.push('/video-call', extra: {
          'botId': user.id,
          'botNickname': user.nickname,
          'botPhoto': user.profilePhoto,
          'videoUrl': result.mediaFile!,
          'callId': result.callId,
          'creditsSpent': result.creditsSpent,
        });
      } else {
        context.push('/audio-call', extra: {
          'botId': user.id,
          'botNickname': user.nickname,
          'botPhoto': user.profilePhoto,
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
  
  // Favoriye ekle/çıkar
  Future<void> _toggleFavorite(UserListItem user) async {
    // Favorites tabındaysa çıkar, değilse ekle
    if (_selectedTabIndex == 3) {
      // Favorites tab - çıkar
      final result = await _userService.removeFavorite(user.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result ? 'Favorilerden çıkarıldı' : 'İşlem başarısız'),
            backgroundColor: result ? AppTheme.purpleAccent : Colors.red,
          ),
        );
        // Listeyi yenile
        _loadUsers();
      }
    } else {
      // Diğer tablar - ekle
      final result = await _userService.addFavorite(user.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result ? 'Favorilere eklendi' : 'İşlem başarısız'),
            backgroundColor: result ? AppTheme.purpleAccent : Colors.red,
          ),
        );
      }
    }
  }
  
  // Sohbet başlat
  Future<void> _startChat(UserListItem user) async {
    // Loading göster
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
    
    try {
      final messageService = MessageService();
      final result = await messageService.getOrCreateConversation(user.id);
      
      if (!mounted) return;
      Navigator.of(context).pop(); // Loading kapat
      
      if (result.success && result.conversationId != null) {
        context.push('/chat/${result.conversationId}', extra: result.conversation);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Sohbet başlatılamadı'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hata: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  // Hediye dialog
  void _showGiftDialog(UserListItem user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _GiftBottomSheet(
        userId: user.id,
        userName: user.nickname,
      ),
    );
  }

  Widget _buildSearchContent() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: tr('home.search_by_nickname'),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _loadUsers();
                      },
                    ),
                  IconButton(
                    icon: const Icon(Icons.tune),
                    onPressed: _showFilterDialog,
                  ),
                ],
              ),
            ),
            onSubmitted: _performSearch,
            onChanged: (value) {
              if (value.length >= 3) {
                _performSearch(value);
              }
            },
          ),
          const SizedBox(height: 16),
          if (_selectedGenderFilter != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Chip(
                label: Text(_selectedGenderFilter == 'male' ? 'Erkek' : 'Kadın'),
                deleteIcon: const Icon(Icons.close, size: 18),
                onDeleted: () {
                  setState(() => _selectedGenderFilter = null);
                  _loadUsers();
                },
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _users.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 64, color: AppTheme.textMuted),
                            const SizedBox(height: 16),
                            Text(tr('home.no_results'), style: TextStyle(color: AppTheme.textSecondary)),
                          ],
                        ),
                      )
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 0.7,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: _users.length,
                        itemBuilder: (context, index) => _buildProfileCard(_users[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarnCreditsContent() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            ),
            child: Column(
              children: [
                const Icon(Icons.play_circle_filled, size: 64, color: Colors.white),
                const SizedBox(height: 16),
                const Text(
                  'Reklam İzle',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  tr('home.earn_per_ad'),
                  style: TextStyle(color: Colors.white.withOpacity(0.8)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(tr('home.ad_system_preparing'))),
                );
              },
              icon: const Icon(Icons.play_arrow),
              label: Text(tr('home.watch_ad_credits')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketContent() {
    // WEB için özel grid layout - API'den veri çekecek
    return FutureBuilder<CreditPackagesResult>(
      future: CreditService().getPackages(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF9B59B6)),
          );
        }

        final packages = snapshot.data?.packages ?? [];
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Başlık
              Row(
                children: [
                  Image.asset(
                    'images/assets/diamonds.png',
                    width: 40,
                    height: 40,
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Elmas Mağazası',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Elmas satın alarak tüm özelliklerin kilidini açın',
                style: TextStyle(color: Colors.black54, fontSize: 14),
              ),
              const SizedBox(height: 32),
              // Grid layout - 260x160 kartlar
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: packages.map((pkg) => _buildWebCreditCard(
                  id: pkg.id,
                  credits: pkg.credits,
                  bonusCredits: pkg.bonusCredits,
                  price: pkg.price,
                  currency: pkg.currency,
                  isPopular: pkg.isPopular,
                )).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Web için kredi kartı - 260x160 boyut
  Widget _buildWebCreditCard({
    required int id,
    required int credits,
    required int bonusCredits,
    required double price,
    required String currency,
    bool isPopular = false,
  }) {
    return Container(
      width: 260,
      height: 160,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPopular ? const Color(0xFFE91E63) : Colors.grey.shade200,
          width: isPopular ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isPopular
                ? const Color(0xFFE91E63).withOpacity(0.15)
                : Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Badge
          if (isPopular)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: const BoxDecoration(
                  color: Color(0xFFE91E63),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(14),
                    bottomLeft: Radius.circular(10),
                  ),
                ),
                child: const Text(
                  'POPÜLER',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          // İçerik - Yatay layout
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Sol: Elmas ikon (arka plansız)
                Image.asset(
                  'images/assets/diamonds.png',
                  width: 50,
                  height: 50,
                ),
                const SizedBox(width: 16),
                // Orta: Kredi bilgisi
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$credits',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const Text(
                        'Elmas',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                      if (bonusCredits > 0)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '+$bonusCredits Bonus',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Sağ: Fiyat butonu
                ElevatedButton(
                  onPressed: () async {
                    final result = await CreditService().purchase(id);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(result.success 
                          ? '+${result.creditsAdded} Elmas eklendi!'
                          : result.error ?? 'Satın alma başarısız'),
                        backgroundColor: result.success ? Colors.green : Colors.red,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9B59B6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    '${currency == 'TRY' ? '₺' : currency}${price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
        gradient: const LinearGradient(
          colors: [Color(0xFFE991DC), Color(0xFFB388EB)], // Pembe → Mor (Market ile aynı)
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          canvasColor: Colors.transparent,
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedNavIndex,
          onTap: _handleBottomNavTap,
          backgroundColor: Colors.transparent,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white70,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: [
            BottomNavigationBarItem(icon: const Icon(Icons.photo_camera), label: tr('home.story')),
            BottomNavigationBarItem(icon: const Icon(Icons.swipe), label: tr('home.match')),
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.chat_bubble_outline),
                  if (_unreadMessageCount > 0)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          _unreadMessageCount > 99 ? '99+' : '$_unreadMessageCount',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              label: tr('home.messages'),
            ),
            BottomNavigationBarItem(icon: const Icon(Icons.history), label: tr('home.calls')),
            BottomNavigationBarItem(icon: const Icon(Icons.shopping_bag_outlined), label: tr('home.market')),
          ],
        ),
      ),
    );
  }

  void _showProfileMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: kIsWeb ? Colors.white : AppTheme.cardColor,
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
                color: kIsWeb ? Colors.grey[300] : AppTheme.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.person_outline, color: kIsWeb ? Colors.black87 : null),
              title: Text(tr('home.my_profile'), style: TextStyle(color: kIsWeb ? Colors.black87 : null)),
              onTap: () {
                Navigator.pop(context);
                context.push('/profile/edit');
              },
            ),
            ListTile(
              leading: Icon(Icons.settings_outlined, color: kIsWeb ? Colors.black87 : null),
              title: Text(tr('settings.title'), style: TextStyle(color: kIsWeb ? Colors.black87 : null)),
              onTap: () {
                Navigator.pop(context);
                _showSettingsDialog();
              },
            ),
            ListTile(
              leading: Icon(Icons.help_outline, color: kIsWeb ? Colors.black87 : null),
              title: Text(tr('home.help'), style: TextStyle(color: kIsWeb ? Colors.black87 : null)),
              onTap: () {
                Navigator.pop(context);
                _showHelpDialog();
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppTheme.errorColor),
              title: Text(tr('auth.logout'), style: const TextStyle(color: AppTheme.errorColor)),
              onTap: () {
                Navigator.pop(context);
                ref.read(authProvider.notifier).logout();
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// WEB: Profile content - sidebar/header görünür şekilde
  Widget _buildWebProfileContent() {
    return Column(
      children: [
        // Geri butonu
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _openProfileId = null),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back, size: 20),
                      SizedBox(width: 8),
                      Text('Geri', style: TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Profile içeriği
        Expanded(
          child: ProfileScreen(userId: _openProfileId!),
        ),
      ],
    );
  }
}

/// Hediye gönderme bottom sheet
class _GiftBottomSheet extends StatefulWidget {
  final int userId;
  final String userName;

  const _GiftBottomSheet({
    required this.userId,
    required this.userName,
  });

  @override
  State<_GiftBottomSheet> createState() => _GiftBottomSheetState();
}

class _GiftBottomSheetState extends State<_GiftBottomSheet> {
  final GiftService _giftService = GiftService(ApiClient.instance);
  List<GiftItem> _gifts = [];
  bool _isLoading = true;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadGifts();
  }

  Future<void> _loadGifts() async {
    try {
      final result = await _giftService.getCatalog();
      if (mounted) {
        setState(() {
          _gifts = result['gifts'] as List<GiftItem>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _sendGift(GiftItem gift) async {
    setState(() => _isSending = true);
    try {
      await _giftService.sendGift(
        receiverId: widget.userId,
        giftItemId: gift.id,
      );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${gift.name} hediyesi gönderildi!'),
            backgroundColor: AppTheme.purpleAccent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          // Handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.lightTextMuted,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.card_giftcard, color: AppTheme.purpleAccent),
                const SizedBox(width: 8),
                Text(
                  '${widget.userName} için hediye seç',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTextPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Gifts Grid
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _gifts.isEmpty
                    ? const Center(child: Text('Hediye bulunamadı'))
                    : GridView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: _gifts.length,
                        itemBuilder: (context, index) {
                          final gift = _gifts[index];
                          return _buildGiftItem(gift);
                        },
                      ),
          ),
          // Loading overlay
          if (_isSending)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildGiftItem(GiftItem gift) {
    return GestureDetector(
      onTap: () => _sendGift(gift),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.lightBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.lightTextMuted.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              gift.emoji,
              style: const TextStyle(fontSize: 36),
            ),
            const SizedBox(height: 4),
            Text(
              gift.name,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppTheme.lightTextPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.monetization_on, size: 12, color: AppTheme.accentGold),
                const SizedBox(width: 2),
                Text(
                  '${gift.creditsCost}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.purpleAccent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
