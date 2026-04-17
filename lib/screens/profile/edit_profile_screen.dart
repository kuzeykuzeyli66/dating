import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/credit_costs_provider.dart';
import '../../services/user_service.dart';
import '../../services/translation_service.dart';
import '../../services/api_client.dart';

/// Edit Profile Screen - Profil düzenleme
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final UserService _userService = UserService();
  final ImagePicker _imagePicker = ImagePicker();
  
  final _nicknameController = TextEditingController();
  final _biographyController = TextEditingController();
  final _storyController = TextEditingController();
  
  bool _isLoading = false;
  bool _isUploadingPhoto = false;
  
  // Maliyetler provider'dan okunacak
  int get _bioCost => ref.read(creditCostsProvider).profile.updateBiography;
  int get _storyCost => ref.read(creditCostsProvider).profile.updateStory;
  
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }
  
  void _loadUserData() {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      _nicknameController.text = user.nickname;
      _biographyController.text = user.profile?.biography ?? '';
      _storyController.text = user.profile?.interestingStory ?? '';
    }
  }
  
  @override
  void dispose() {
    _nicknameController.dispose();
    _biographyController.dispose();
    _storyController.dispose();
    super.dispose();
  }
  
  int get _photoCost => ref.read(creditCostsProvider).profile.addProfilePhoto;

  Future<void> _changeProfilePhoto() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    // İlk fotoğraf mı kontrol et (mevcut profil fotoğrafı var mı)
    final hasExistingPhoto = user.profile?.profilePhoto != null;

    // İlk fotoğraf değilse kredi kontrolü ve onay iste
    if (hasExistingPhoto) {
      if (user.credits < _photoCost) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(trArgs('snackbar.photo_upload_credit_required', {'cost': _photoCost.toString()}))),
        );
        return;
      }

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppTheme.cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(tr('edit_profile.change_photo')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(trArgs('dialog.photo_upload_confirm', {'cost': _photoCost.toString()})),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.orange, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr('edit_profile.photo_admin_approval_note'),
                        style: const TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(tr('common.cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text(trArgs('dialog.update_button', {'cost': _photoCost.toString()})),
            ),
          ],
        ),
      );

      if (confirmed != true) return;
    }

    final source = await showModalBottomSheet<ImageSource>(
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                tr('edit_profile.select_photo'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.camera_alt, color: AppTheme.primaryColor),
              ),
              title: Text(tr('edit_profile.camera'), style: const TextStyle(color: Colors.black87)),
              subtitle: Text(tr('edit_profile.take_new_photo'), style: const TextStyle(color: Colors.black54)),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.secondaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.photo_library, color: AppTheme.secondaryColor),
              ),
              title: Text(tr('edit_profile.gallery'), style: const TextStyle(color: Colors.black87)),
              subtitle: Text(tr('edit_profile.select_from_gallery'), style: const TextStyle(color: Colors.black54)),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );

    if (source == null) return;

    // İzin kontrolü ve isteme
    if (source == ImageSource.camera) {
      final cameraStatus = await Permission.camera.request();
      if (!cameraStatus.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr('edit_profile.camera_permission_required'))),
          );
        }
        return;
      }
    } else {
      final photoStatus = await Permission.photos.request();
      if (!photoStatus.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr('edit_profile.gallery_permission_required'))),
          );
        }
        return;
      }
    }

    if (source == null) return;

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image == null) return;

      setState(() => _isUploadingPhoto = true);

      // Gerçek upload - Dio ile MultipartFile
      final apiClient = ApiClient.instance;
      final multipartFile = await MultipartFile.fromFile(
        image.path,
        filename: image.name,
      );

      final response = await apiClient.post(
        '/media/photos',
        data: FormData.fromMap({
          'photo': multipartFile,
          'is_primary': true,
        }),
      );
      
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
       
        if (response.data['success'] == true) {
          final isFirstPhoto = response.data['data']?['credits_spent'] == 0;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isFirstPhoto 
                  ? tr('edit_profile.photo_uploaded') 
                  : tr('edit_profile.photo_uploaded_pending')
              ),
              backgroundColor: Colors.green,
            ),
          );
          // User refresh
          ref.read(authProvider.notifier).refreshUser();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.data['message'] ?? tr('common.error_occurred')),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('edit_profile.photo_upload_failed', params: {'error': '$e'}))),
        );
      }
    }
  }
  
  Future<void> _updateBiography() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    
    final currentBio = user.profile?.biography ?? '';
    final newBio = _biographyController.text.trim();
    
    if (currentBio == newBio) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('edit_profile.biography_not_changed'))),
      );
      return;
    }
    
    
    // Her zaman ücretli (Sunucu ayarına göre)
    final willCharge = true;
    
    if (user.credits < _bioCost) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(trArgs('snackbar.bio_credit_required', {'cost': _bioCost.toString()}))),
      );
      return;
    }
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kIsWeb ? Colors.white : AppTheme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          tr('edit_profile.update_biography'),
          style: TextStyle(color: kIsWeb ? Colors.black87 : null),
        ),
        content: Text(
          trArgs('dialog.bio_update_confirm', {'cost': _bioCost.toString()}),
          style: TextStyle(color: kIsWeb ? Colors.black54 : null),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('common.cancel'), style: TextStyle(color: kIsWeb ? Colors.grey : null)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE91E63),
              foregroundColor: Colors.white,
            ),
            child: Text(trArgs('dialog.update_button', {'cost': _bioCost.toString()})),
          ),
        ],
      ),
    );
    
    if (confirmed != true) return;
    
    setState(() => _isLoading = true);
    
    final result = await _userService.updateBiography(newBio);
    
    if (mounted) {
      setState(() => _isLoading = false);
      
      if (result.success) {
        if (willCharge) {
          ref.read(authProvider.notifier).updateCredits(user.credits - _bioCost);
        }
        ref.read(authProvider.notifier).refreshUser();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('edit_profile.biography_updated'))),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message ?? tr('error.update_failed'))),
        );
      }
    }
  }
  
  Future<void> _updateStory() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    
    final currentStory = user.profile?.interestingStory ?? '';

    final newStory = _storyController.text.trim();
    
    if (currentStory == newStory) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('edit_profile.story_not_changed'))),
      );
      return;
    }
    
    // Her zaman ücretli (Sunucu ayarına göre)
    final willCharge = true;
    
    if (user.credits < _storyCost) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(trArgs('snackbar.story_update_credit_required', {'cost': _storyCost.toString()}))),
      );
      return;
    }
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kIsWeb ? Colors.white : AppTheme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          tr('edit_profile.update_story'),
          style: TextStyle(color: kIsWeb ? Colors.black87 : null),
        ),
        content: Text(
          trArgs('dialog.story_update_confirm', {'cost': _storyCost.toString()}),
          style: TextStyle(color: kIsWeb ? Colors.black54 : null),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('common.cancel'), style: TextStyle(color: kIsWeb ? Colors.grey : null)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE91E63),
              foregroundColor: Colors.white,
            ),
            child: Text(trArgs('dialog.update_button', {'cost': _storyCost.toString()})),
          ),
        ],
      ),
    );
    
    if (confirmed != true) return;
    
    setState(() => _isLoading = true);
    
    final result = await _userService.updateStory(newStory);
    
    if (mounted) {
      setState(() => _isLoading = false);
      
      if (result.success) {
        if (willCharge) {
          ref.read(authProvider.notifier).updateCredits(user.credits - _storyCost);
        }
        ref.read(authProvider.notifier).refreshUser();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('edit_profile.story_updated'))),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message ?? tr('error.update_failed'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    
    // WEB için özel layout
    if (kIsWeb) {
      return _buildWebLayout(context, user);
    }
    
    // MOBİL layout
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('edit_profile.title')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacingLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Photo
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.primaryColor, width: 3),
                          ),
                          child: ClipOval(
                            child: _isUploadingPhoto
                                ? Container(
                                    color: AppTheme.surfaceColor,
                                    child: const Center(child: CircularProgressIndicator()),
                                  )
                                : user?.profile?.profilePhoto != null
                                    ? CachedNetworkImage(
                                        imageUrl: AppConstants.mediaUrl(user!.profile!.profilePhoto),
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => Container(
                                          color: AppTheme.surfaceColor,
                                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                        ),
                                        errorWidget: (context, url, error) => Container(
                                          color: AppTheme.surfaceColor,
                                          child: const Icon(Icons.person, size: 48),
                                        ),
                                      )
                                    : Container(
                                        color: AppTheme.surfaceColor,
                                        child: Icon(Icons.person, size: 48, color: AppTheme.textMuted),
                                      ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _isUploadingPhoto ? null : _changeProfilePhoto,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppTheme.backgroundColor, width: 3),
                              ),
                              child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: _isUploadingPhoto ? null : _changeProfilePhoto,
                      child: Text(
                        tr('edit_profile.change_photo'),
                        style: TextStyle(color: _isUploadingPhoto ? AppTheme.textMuted : AppTheme.primaryColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Credits Display
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.monetization_on, color: Colors.amber, size: 32),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr('edit_profile.current_credits'), style: const TextStyle(color: Colors.black54)),
                            Text(
                              '${user?.credits ?? 0} ${tr('common.credits')}',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Nickname
                  Text(tr('auth.nickname'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nicknameController,
                    enabled: false, // Rumuz değiştirilemez
                    decoration: InputDecoration(
                      helperText: tr('edit_profile.nickname_readonly'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Biography
                  Row(
                    children: [
                      Expanded(
                        child: Text(tr('profile.about'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.monetization_on, color: AppTheme.accentGold, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              '$_bioCost ${tr('common.credits')}',
                              style: const TextStyle(fontSize: 12, color: AppTheme.accentGold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _biographyController,
                    maxLines: 4,
                    maxLength: 500,
                    decoration: InputDecoration(
                      hintText: tr('edit_profile.bio_hint'),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _updateBiography,
                      child: Text(tr('edit_profile.save_bio')),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Interesting Story
                  Row(
                    children: [
                      Expanded(
                        child: Text(tr('profile.interesting_story'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.monetization_on, color: AppTheme.accentGold, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              '$_storyCost ${tr('common.credits')}',
                              style: const TextStyle(fontSize: 12, color: AppTheme.accentGold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _storyController,
                    maxLines: 6,
                    maxLength: 2000,
                    decoration: InputDecoration(
                      hintText: tr('edit_profile.story_hint'),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _updateStory,
                      child: Text(tr('edit_profile.save_story')),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  /// WEB LAYOUT - 2 sütunlu yatay tasarım
  Widget _buildWebLayout(BuildContext context, dynamic user) {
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
                  tr('edit_profile.title'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          // İçerik
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFE91E63)))
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final screenWidth = constraints.maxWidth;
                      final isWideScreen = screenWidth >= 900;
                      final leftPanelWidth = isWideScreen 
                          ? (screenWidth >= 1200 ? 400.0 : 320.0) 
                          : screenWidth * 0.9;
                      final padding = screenWidth < 600 ? 16.0 : 24.0;
                      
                      if (isWideScreen) {
                        // 2 SÜTUN LAYOUT
                        return SingleChildScrollView(
                          padding: EdgeInsets.all(padding),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // SOL PANEL - Profil foto, kredi, rumuz
                              Container(
                                width: leftPanelWidth,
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
                                child: _buildLeftPanelContent(user, leftPanelWidth),
                              ),
                              SizedBox(width: padding),
                              // SAĞ PANEL - Formlar
                              Expanded(
                                child: _buildRightPanelContent(user),
                              ),
                            ],
                          ),
                        );
                      } else {
                        // TEK SÜTUN LAYOUT
                        // Content width = screenWidth - (outer padding * 2) - (inner padding * 2)
                        final contentWidth = screenWidth - (padding * 4);
                        return SingleChildScrollView(
                          padding: EdgeInsets.all(padding),
                          child: Column(
                            children: [
                              // Üst panel - Profil foto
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
                                child: _buildLeftPanelContent(user, contentWidth),
                              ),
                              SizedBox(height: padding),
                              // Alt panel - Formlar
                              _buildRightPanelContent(user),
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
  
  /// Sol panel içeriği
  Widget _buildLeftPanelContent(dynamic user, double width) {
    final photoSize = (width * 0.4).clamp(100.0, 180.0);
    
    return Column(
      children: [
        // Profil fotoğrafı
        Stack(
          children: [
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
                child: _isUploadingPhoto
                    ? Container(
                        color: Colors.grey[200],
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    : user?.profile?.profilePhoto != null
                        ? CachedNetworkImage(
                            imageUrl: AppConstants.mediaUrl(user!.profile!.profilePhoto),
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: Colors.grey[200],
                            child: Icon(Icons.person, size: photoSize * 0.4, color: Colors.grey[400]),
                          ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: _isUploadingPhoto ? null : _changeProfilePhoto,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF006B), Color(0xFFAA00FF)],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 22),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: _isUploadingPhoto ? null : _changeProfilePhoto,
          child: Text(
            tr('edit_profile.change_photo'),
            style: TextStyle(
              color: _isUploadingPhoto ? Colors.grey : const Color(0xFFE91E63),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Kredi bilgisi
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.amber.withOpacity(0.1), Colors.orange.withOpacity(0.1)],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amber.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.diamond, color: Colors.amber, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('common.credits'),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Text(
                      '${user?.credits ?? 0}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Rumuz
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
                  Icon(Icons.person_outline, size: 18, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    tr('auth.nickname'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                user?.nickname ?? '',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tr('edit_profile.nickname_readonly'),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  /// Sağ panel içeriği
  Widget _buildRightPanelContent(dynamic user) {
    return Column(
      children: [
        // Biyografi kartı
        _buildWebFormCard(
          title: tr('profile.about'),
          icon: Icons.info_outline,
          cost: (user?.profile?.biography?.isEmpty ?? true) ? tr('common.free') : tr('edit_profile.bio_cost'),
          child: Column(
            children: [
              TextField(
                controller: _biographyController,
                maxLines: 5,
                maxLength: 500,
                style: const TextStyle(color: Colors.black87),
                decoration: InputDecoration(
                  hintText: tr('edit_profile.bio_hint'),
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  filled: true,
                  fillColor: Colors.grey[50],
                  counterStyle: const TextStyle(color: Colors.black54),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[200]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[200]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE91E63)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _updateBiography,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE91E63),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(tr('edit_profile.save_bio')),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // İlginç hikaye kartı
        _buildWebFormCard(
          title: tr('profile.interesting_story'),
          icon: Icons.auto_stories,
          cost: (user?.profile?.interestingStory?.isEmpty ?? true) ? tr('common.free') : tr('edit_profile.story_cost'),
          child: Column(
            children: [
              TextField(
                controller: _storyController,
                maxLines: 8,
                maxLength: 2000,
                style: const TextStyle(color: Colors.black87),
                decoration: InputDecoration(
                  hintText: tr('edit_profile.story_hint'),
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  filled: true,
                  fillColor: Colors.grey[50],
                  counterStyle: const TextStyle(color: Colors.black54),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[200]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[200]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE91E63)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _updateStory,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE91E63),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(tr('edit_profile.save_story')),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  /// Web form kartı
  Widget _buildWebFormCard({
    required String title,
    required IconData icon,
    required String cost,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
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
          Row(
            children: [
              Icon(icon, size: 22, color: const Color(0xFFE91E63)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.diamond, color: Colors.amber.shade700, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      cost,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.amber.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // İçerik
          child,
        ],
      ),
    );
  }
}
