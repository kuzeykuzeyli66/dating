import 'package:flutter/material.dart';
import '../../models/nearby_bot.dart';
import '../../services/user_service.dart';
import '../../core/theme/app_theme.dart';
import '../profile/profile_screen.dart';

/// NearbyBotsWidget - Yakındaki botları gösteren widget
/// Mesafe gösterimi ile birlikte (km/m)
class NearbyBotsWidget extends StatefulWidget {
  final int maxCount;
  final double maxDistance;

  const NearbyBotsWidget({
    super.key,
    this.maxCount = 10,
    this.maxDistance = 100,
  });

  @override
  State<NearbyBotsWidget> createState() => _NearbyBotsWidgetState();
}

class _NearbyBotsWidgetState extends State<NearbyBotsWidget> {
  final UserService _userService = UserService();
  List<NearbyBot> _bots = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNearbyBots();
  }

  Future<void> _loadNearbyBots() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _userService.getNearbyBots(
        limit: widget.maxCount,
        maxDistance: widget.maxDistance,
      );

      if (response != null) {
        setState(() {
          _bots = response.bots;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Yakındaki botlar yüklenemedi';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Bir hata oluştu';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return SizedBox(
        height: 100,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_off, color: Colors.grey[400], size: 40),
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: Colors.grey[600])),
            ],
          ),
        ),
      );
    }

    if (_bots.isEmpty) {
      return SizedBox(
        height: 100,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_search, color: Colors.grey[400], size: 40),
              const SizedBox(height: 8),
              Text(
                'Yakınında online kimse yok',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Icon(Icons.location_on, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Yakınındakiler',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${_bots.length} kişi',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _bots.length,
            itemBuilder: (context, index) {
              return _buildBotCard(_bots[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBotCard(NearbyBot bot) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProfileScreen(userId: bot.id),
          ),
        );
      },
      child: Container(
        width: 130,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile photo + distance badge
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: Image.network(
                    bot.profilePhotoUrl,
                    height: 100,
                    width: 130,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 100,
                        width: 130,
                        color: Colors.grey[200],
                        child: const Icon(Icons.person, size: 40),
                      );
                    },
                  ),
                ),
                // Online indicator
                if (bot.isOnline)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                // Distance badge
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.white,
                          size: 12,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          bot.distance.text,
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
              ],
            ),
            // Name + Age
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Text(
                    bot.nickname,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bot.age > 0 ? '${bot.age} yaş' : '',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  if (bot.city != null)
                    Text(
                      bot.city!,
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 10,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

/// NearbyBotsScreen - Tüm yakındaki botları gösteren tam sayfa
class NearbyBotsScreen extends StatefulWidget {
  const NearbyBotsScreen({super.key});

  @override
  State<NearbyBotsScreen> createState() => _NearbyBotsScreenState();
}

class _NearbyBotsScreenState extends State<NearbyBotsScreen> {
  final UserService _userService = UserService();
  List<NearbyBot> _bots = [];
  bool _isLoading = true;
  String? _error;
  double _maxDistance = 100;

  @override
  void initState() {
    super.initState();
    _loadNearbyBots();
  }

  Future<void> _loadNearbyBots() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _userService.getNearbyBots(
        limit: 100,
        maxDistance: _maxDistance,
      );

      if (response != null) {
        setState(() {
          _bots = response.bots;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Yakındaki botlar yüklenemedi';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Bir hata oluştu';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yakınımdakiler'),
        actions: [
          PopupMenuButton<double>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _maxDistance = value;
              });
              _loadNearbyBots();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 10,
                child: Text('10 km içinde${_maxDistance == 10 ? ' ✓' : ''}'),
              ),
              PopupMenuItem(
                value: 50,
                child: Text('50 km içinde${_maxDistance == 50 ? ' ✓' : ''}'),
              ),
              PopupMenuItem(
                value: 100,
                child: Text('100 km içinde${_maxDistance == 100 ? ' ✓' : ''}'),
              ),
              PopupMenuItem(
                value: 500,
                child: Text('500 km içinde${_maxDistance == 500 ? ' ✓' : ''}'),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          color: Colors.grey[400], size: 60),
                      const SizedBox(height: 16),
                      Text(_error!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadNearbyBots,
                        child: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                )
              : _bots.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_search,
                              color: Colors.grey[400], size: 60),
                          const SizedBox(height: 16),
                          const Text('Yakınında kimse yok'),
                          const SizedBox(height: 8),
                          Text(
                            '${_maxDistance.toInt()} km içinde',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadNearbyBots,
                      child: GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: _bots.length,
                        itemBuilder: (context, index) {
                          return _buildBotGridCard(_bots[index]);
                        },
                      ),
                    ),
    );
  }

  Widget _buildBotGridCard(NearbyBot bot) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProfileScreen(userId: bot.id),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: Image.network(
                      bot.profilePhotoUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.person, size: 50),
                        );
                      },
                    ),
                  ),
                  // Online indicator
                  if (bot.isOnline)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Online',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  // Distance badge
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Colors.white,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            bot.distance.text,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Call icons
                  if (bot.canVideoCall || bot.canAudioCall)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Row(
                        children: [
                          if (bot.canVideoCall)
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.videocam,
                                size: 16,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          if (bot.canAudioCall) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.phone,
                                size: 16,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
            // Info
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${bot.nickname}, ${bot.age}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (bot.city != null)
                      Text(
                        bot.city!,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
}
