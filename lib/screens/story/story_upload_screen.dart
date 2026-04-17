/// DatingTP - Story Upload Screen
/// Story yükleme ekranı
library;

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../services/story_service.dart';
import '../../services/translation_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/credit_costs_provider.dart';

class StoryUploadScreen extends ConsumerStatefulWidget {
  const StoryUploadScreen({super.key});

  @override
  ConsumerState<StoryUploadScreen> createState() => _StoryUploadScreenState();
}

class _StoryUploadScreenState extends ConsumerState<StoryUploadScreen> {
  final StoryService _storyService = StoryService();
  final TextEditingController _captionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  File? _selectedMedia;
  XFile? _selectedXFile; // Web için XFile tutuyoruz
  Uint8List? _selectedBytes; // Web için bytes
  bool _isVideo = false;
  bool _isUploading = false;
  VideoPlayerController? _videoController;

  int get _storyCost => ref.read(creditCostsProvider).profile.updateStory;

  @override
  void dispose() {
    _captionController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1080,
      maxHeight: 1920,
      imageQuality: 85,
    );

    if (image != null) {
      _videoController?.dispose();
      _videoController = null;
      
      if (kIsWeb) {
        // Web: bytes olarak al
        final bytes = await image.readAsBytes();
        setState(() {
          _selectedXFile = image;
          _selectedBytes = bytes;
          _selectedMedia = null;
          _isVideo = false;
        });
      } else {
        // Mobile: File olarak al
        setState(() {
          _selectedMedia = File(image.path);
          _selectedXFile = image;
          _selectedBytes = null;
          _isVideo = false;
        });
      }
    }
  }

  Future<void> _pickVideo() async {
    final XFile? video = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(seconds: 30),
    );

    if (video != null) {
      if (kIsWeb) {
        // Web: Video preview desteklenmiyor, sadece XFile sakla
        final bytes = await video.readAsBytes();
        setState(() {
          _selectedXFile = video;
          _selectedBytes = bytes;
          _selectedMedia = null;
          _isVideo = true;
        });
      } else {
        // Mobile: VideoPlayerController kullan
        setState(() {
          _selectedMedia = File(video.path);
          _selectedXFile = video;
          _selectedBytes = null;
          _isVideo = true;
        });

        _videoController?.dispose();
        _videoController = VideoPlayerController.file(_selectedMedia!)
          ..initialize().then((_) {
            setState(() {});
            _videoController?.setLooping(true);
            _videoController?.play();
          });
      }
    }
  }

  Future<void> _takePhoto() async {
    // Web'de kamera genellikle desteklenmez, mobil için
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('story.camera_not_supported_web'))),
      );
      return;
    }
    
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1080,
      maxHeight: 1920,
      imageQuality: 85,
    );

    if (image != null) {
      _videoController?.dispose();
      _videoController = null;
      setState(() {
        _selectedMedia = File(image.path);
        _selectedXFile = image;
        _selectedBytes = null;
        _isVideo = false;
      });
    }
  }

  Future<void> _recordVideo() async {
    // Web'de kamera genellikle desteklenmez, mobil için
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('story.video_not_supported_web'))),
      );
      return;
    }
    
    final XFile? video = await _picker.pickVideo(
      source: ImageSource.camera,
      maxDuration: const Duration(seconds: 30),
    );

    if (video != null) {
      setState(() {
        _selectedMedia = File(video.path);
        _selectedXFile = video;
        _selectedBytes = null;
        _isVideo = true;
      });

      _videoController?.dispose();
      _videoController = VideoPlayerController.file(_selectedMedia!)
        ..initialize().then((_) {
          setState(() {});
          _videoController?.setLooping(true);
          _videoController?.play();
        });
    }
  }

  void _clearMedia() {
    _videoController?.dispose();
    _videoController = null;
    setState(() {
      _selectedMedia = null;
      _selectedXFile = null;
      _selectedBytes = null;
      _isVideo = false;
    });
  }

  Future<void> _uploadStory() async {
    // Web veya mobile kontrolü
    final hasMedia = kIsWeb ? _selectedXFile != null : _selectedMedia != null;
    if (!hasMedia) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('story.select_media_error'))),
      );
      return;
    }

    final currentUser = ref.read(currentUserProvider);
    if ((currentUser?.credits ?? 0) < _storyCost) {
      _showInsufficientCreditsDialog();
      return;
    }

    // Modern Confirm dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Gradient icon
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.upload_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(height: 20),
              // Title
              Text(
                tr('story.upload_title'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              // Content
              Text(
                tr('story.upload_cost_warning', params: {'cost': '$_storyCost'}),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              // Buttons
              Row(
                children: [
                  // Cancel button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(color: Colors.grey[300]!),
                      ),
                      child: Text(
                        tr('common.cancel'),
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Confirm button
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.upload, size: 18, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              tr('story.upload_button', params: {'cost': '$_storyCost'}),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isUploading = true;
    });

    final result = await _storyService.uploadStory(
      mediaFile: _selectedMedia,
      xFile: _selectedXFile,
      bytes: _selectedBytes,
      caption: _captionController.text.trim().isEmpty ? null : _captionController.text.trim(),
    );

    if (!mounted) return;

    setState(() {
      _isUploading = false;
    });

    if (result.success) {
      // Update credits
      if (result.remainingCredits != null) {
        ref.read(authProvider.notifier).updateCredits(result.remainingCredits!);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('story.upload_success')),
          backgroundColor: Colors.green,
        ),
      );

      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? tr('story.upload_error')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showInsufficientCreditsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('common.insufficient_credits')),
        content: Text(
          tr('story.insufficient_credits_message', params: {'cost': '$_storyCost'})
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('common.ok')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push('/credits');
            },
            child: Text(tr('common.buy_credits')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text(
          tr('story.upload_title'),
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_selectedMedia != null || _selectedXFile != null)
            Container(
              margin: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: _isUploading ? null : _uploadStory,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: _isUploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        tr('common.share'),
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Credit info
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('story.story_cost', params: {'cost': '$_storyCost'}),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            tr('story.current_credits', params: {'credits': '${currentUser?.credits ?? 0}'}),
                            style: TextStyle(color: Colors.grey[600], fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Media preview or selection
            if (_selectedMedia == null && _selectedXFile == null)
              _buildMediaSelection()
            else
              _buildMediaPreview(),

            const SizedBox(height: 20),

            // Caption
            TextField(
              controller: _captionController,
              maxLength: 500,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: tr('story.caption_label'),
                hintText: tr('story.caption_hint'),
                border: const OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            // Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber, color: Colors.orange),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tr('story.approval_warning'),
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaSelection() {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_photo_alternate_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(tr('story.select_media_hint'), style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _pickPhoto,
                icon: const Icon(Icons.photo_library),
                label: Text(tr('edit_profile.gallery')),
              ),
              ElevatedButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Icons.camera_alt),
                label: Text(tr('edit_profile.camera')),
              ),
              OutlinedButton.icon(
                onPressed: _pickVideo,
                icon: const Icon(Icons.video_library),
                label: Text(tr('story.video')),
              ),
              OutlinedButton.icon(
                onPressed: _recordVideo,
                icon: const Icon(Icons.videocam),
                label: Text(tr('story.record')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMediaPreview() {
    return Stack(
      children: [
        Container(
          height: 400,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: _isVideo
              ? (kIsWeb
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.videocam, size: 64, color: Colors.white),
                          const SizedBox(height: 16),
                          Text(tr('story.video_selected'), style: const TextStyle(color: Colors.white)),
                          Text(_selectedXFile?.name ?? '', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    )
                  : (_videoController != null && _videoController!.value.isInitialized
                      ? Center(
                          child: AspectRatio(
                            aspectRatio: _videoController!.value.aspectRatio,
                            child: VideoPlayer(_videoController!),
                          ),
                        )
                      : const Center(child: CircularProgressIndicator())))
              : (kIsWeb && _selectedBytes != null
                  ? Image.memory(
                      _selectedBytes!,
                      fit: BoxFit.contain,
                      width: double.infinity,
                    )
                  : Image.file(
                      _selectedMedia!,
                      fit: BoxFit.contain,
                      width: double.infinity,
                    )),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: IconButton(
            onPressed: _clearMedia,
            icon: const Icon(Icons.close, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: Colors.black54,
            ),
          ),
        ),
        if (_isVideo)
          Positioned(
            bottom: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.videocam, size: 16, color: Colors.white),
                  SizedBox(width: 4),
                  Text(tr('story.video'), style: const TextStyle(color: Colors.white, fontSize: 12)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // Header chip builder - home screen ile aynı stil
  Widget _buildHeaderChip(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // 1. satır tab chip - ikonlu (home screen ile aynı)
  Widget _buildTabChip(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 2. satır text chip - ikonsuz (home screen ile aynı)
  Widget _buildTextChip(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.purpleAccent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.purpleAccent,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
