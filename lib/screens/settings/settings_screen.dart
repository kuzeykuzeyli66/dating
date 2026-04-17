import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/language_provider.dart';
import '../../services/translation_service.dart';

/// Ayarlar Ekranı
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageState = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('settings.title')),
        backgroundColor: AppTheme.cardColor,
      ),
      backgroundColor: AppTheme.backgroundColor,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Dil Ayarları
          _buildSectionHeader(tr('settings.language')),
          _buildLanguageCard(context, ref, languageState),

          const SizedBox(height: 24),

          // Story Bölümü
          _buildSectionHeader('Storyler'),
          _buildSettingTile(
            icon: Icons.photo_camera_outlined,
            title: 'Storyleri Gör',
            subtitle: 'Diğer kullanıcıların storylerini görüntüle',
            onTap: () => context.push('/stories'),
          ),
          _buildSettingTile(
            icon: Icons.add_photo_alternate_outlined,
            title: 'Story Yükle',
            subtitle: 'Yeni fotoğraf veya video paylaş',
            onTap: () => context.push('/stories/upload'),
          ),
          _buildSettingTile(
            icon: Icons.photo_library_outlined,
            title: 'Storylerim',
            subtitle: 'Kendi storylerini yönet',
            onTap: () => context.push('/stories/my'),
          ),

          const SizedBox(height: 24),

          // Diğer ayarlar buraya eklenebilir
          _buildSectionHeader(tr('settings.notifications')),
          _buildSettingTile(
            icon: Icons.notifications_outlined,
            title: tr('settings.push_notifications'),
            subtitle: tr('settings.push_notifications_desc'),
            trailing: Switch(
              value: true, // TODO: Provider'dan al
              onChanged: (value) {},
              activeColor: AppTheme.primaryColor,
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionHeader(tr('settings.privacy')),
          _buildSettingTile(
            icon: Icons.visibility_outlined,
            title: tr('settings.online_status'),
            subtitle: tr('settings.online_status_desc'),
            trailing: Switch(
              value: true,
              onChanged: (value) {},
              activeColor: AppTheme.primaryColor,
            ),
          ),
          _buildSettingTile(
            icon: Icons.location_off_outlined,
            title: tr('settings.hide_location'),
            subtitle: tr('settings.hide_location_desc'),
            trailing: Switch(
              value: false,
              onChanged: (value) {},
              activeColor: AppTheme.primaryColor,
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionHeader(tr('settings.about')),
          _buildSettingTile(
            icon: Icons.description_outlined,
            title: tr('settings.terms'),
            onTap: () {},
          ),
          _buildSettingTile(
            icon: Icons.privacy_tip_outlined,
            title: tr('settings.privacy_policy'),
            onTap: () {},
          ),
          _buildSettingTile(
            icon: Icons.info_outline,
            title: tr('settings.version'),
            subtitle: '1.0.0',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildLanguageCard(
    BuildContext context,
    WidgetRef ref,
    LanguageState state,
  ) {
    return Card(
      color: AppTheme.cardColor,
      child: state.isLoading
          ? const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          : Column(
              children: [
                for (final lang in state.availableLanguages)
                  RadioListTile<String>(
                    title: Text(
                      lang['native_name'] ?? lang['name'] ?? lang['code'],
                      style: const TextStyle(color: AppTheme.textPrimary),
                    ),
                    subtitle: Text(
                      lang['name'] ?? '',
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                    ),
                    value: lang['code'] as String,
                    groupValue: state.currentLanguage,
                    activeColor: AppTheme.primaryColor,
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(languageProvider.notifier).setLanguage(value);
                      }
                    },
                  ),
                if (state.availableLanguages.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      tr('error.language_not_found'),
                      style: const TextStyle(color: AppTheme.textMuted),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Card(
      color: AppTheme.cardColor,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.textSecondary),
        title: Text(
          title,
          style: const TextStyle(color: AppTheme.textPrimary),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
              )
            : null,
        trailing: trailing ??
            (onTap != null
                ? const Icon(Icons.chevron_right, color: AppTheme.textMuted)
                : null),
        onTap: onTap,
      ),
    );
  }
}
