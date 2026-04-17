<?php
/**
 * DatingTP - Admin Sistem Ayarları
 * Superadmin tarafından kontrol edilebilir kredi maliyetleri, reklam ödülleri ve bonus ayarları
 */
require_once 'auth_check.php';

// Superadmin kontrolü
if ($_SESSION['admin_type'] !== 'superadmin') {
    header('Location: dashboard.php?error=unauthorized');
    exit;
}

// Ayarları getir  
try {
    $settings = $db->query("
        SELECT * FROM system_settings 
        ORDER BY category, sort_order, setting_key
    ")->fetchAll();
} catch (Exception $e) {
    $settings = [];
}

// Kategorilere göre grupla (system_settings.category sütununu kullan)
$grouped = [];
foreach ($settings as $setting) {
    $category = $setting['category'] ?? 'general';
    if (!isset($grouped[$category])) {
        $grouped[$category] = [
            'label' => getCategoryLabel($category),
            'icon' => getCategoryIcon($category),
            'settings' => []
        ];
    }
    $grouped[$category]['settings'][] = $setting;
}

function getCategoryLabel($category) {
    $labels = [
        'message_send_costs' => 'Mesaj Gönderim Maliyetleri',
        'message_read_costs' => 'Mesaj Okuma Maliyetleri',
        'media_unlock_costs' => 'Medya Açma Maliyetleri',
        'call_costs' => 'Arama Maliyetleri',
        'profile_costs' => 'Profil Maliyetleri',
        'social_costs' => 'Sosyal Etkileşim Maliyetleri',
        'gift_costs' => 'Hediye Ayarları',
        'ad_settings' => 'Reklam Ayarları',
        'bonus_settings' => 'Bonus Ayarları',
        'chatgpt_settings' => 'ChatGPT Bot Ayarları',
        'general' => 'Genel Ayarlar',
    ];
    return $labels[$category] ?? ucfirst($category);
}

function getCategoryIcon($category) {
    $icons = [
        'message_send_costs' => 'chat-dots',
        'message_read_costs' => 'envelope-open',
        'media_unlock_costs' => 'unlock',
        'call_costs' => 'telephone',
        'profile_costs' => 'person',
        'social_costs' => 'heart',
        'gift_costs' => 'gift',
        'ad_settings' => 'display',
        'bonus_settings' => 'percent',
        'chatgpt_settings' => 'robot',
        'general' => 'gear',
    ];
    return $icons[$category] ?? 'sliders';
}

// Setting key'leri için Türkçe isimler
function getSettingLabel($key) {
    $labels = [
        // Mesaj Gönderim Maliyetleri
        'cost_message_text' => 'Text Mesaj Gönderme',
        'cost_message_photo' => 'Fotoğraf Mesaj Gönderme',
        'cost_message_audio' => 'Sesli Mesaj Gönderme',
        'cost_message_video' => 'Video Mesaj Gönderme',
        
        // Mesaj Okuma Maliyetleri
        'cost_read_message_photo' => 'Fotoğraf Mesaj Okuma',
        'cost_read_message_audio' => 'Sesli Mesaj Okuma',
        'cost_read_message_video' => 'Video Mesaj Okuma',
        
        // Medya Açma Maliyetleri
        'cost_unlock_photo' => 'Fotoğraf Açma Kredisi',
        'cost_unlock_video' => 'Video Açma Kredisi',
        'cost_unlock_audio' => 'Ses Açma Kredisi',
        
        // Arama Maliyetleri
        'cost_call_video_start' => 'Video Arama Başlatma',
        'cost_call_video_per_minute' => 'Video Arama (Dakika Başı)',
        'cost_call_audio_start' => 'Sesli Arama Başlatma',
        'cost_call_audio_per_minute' => 'Sesli Arama (Dakika Başı)',
        
        // Profil Maliyetleri
        'cost_update_biography' => 'Biyografi Güncelleme',
        'cost_read_biography' => 'Biyografi Okuma',
        'cost_update_story' => 'Hikaye Güncelleme',
        'cost_read_story' => 'Hikaye Okuma',
        'cost_view_photo' => 'Fotoğraf Görüntüleme',
        'cost_add_profile_photo' => 'Profil Fotoğrafı Ekleme',
        'cost_story_upload' => 'Story Yükleme',
        
        // Sosyal Etkileşim Maliyetleri
        'cost_swipe_like' => 'Beğeni (Like)',
        'cost_super_like' => 'Süper Beğeni (Super Like)',
        'cost_like_profile' => 'Profil Beğenme',
        'cost_match_search' => 'Eşleşme Araması',
        
        // Hediye Ayarları
        'gift_min_credits' => 'Minimum Hediye Kredisi',
        'gift_max_credits' => 'Maximum Hediye Kredisi',
        'gift_commission_percent' => 'Komisyon Yüzdesi (%)',
        
        // Reklam Ayarları
        'reward_watch_ad' => 'Reklam İzleme Ödülü',
        'daily_ad_limit' => 'Günlük Reklam Limiti',
        'ad_cooldown_seconds' => 'Reklam Bekleme Süresi (sn)',
        
        // Bonus Ayarları
        'bonus_tier_100' => '100+ Kredi Bonus (%)',
        'bonus_tier_250' => '250+ Kredi Bonus (%)',
        'bonus_tier_500' => '500+ Kredi Bonus (%)',
        'bonus_tier_1000' => '1000+ Kredi Bonus (%)',
        
        // ChatGPT Bot Ayarları
        'chatgpt_reply_min_delay' => 'Minimum Yanıt Gecikmesi',
        'chatgpt_reply_max_delay' => 'Maksimum Yanıt Gecikmesi',

        // Genel Ayarlar
        'welcome_credits' => 'Hoşgeldin Kredisi',
        'max_message_length' => 'Maksimum Mesaj Uzunluğu',
    ];
    
    // Eğer mapping yoksa key'i okunabilir hale getir
    if (isset($labels[$key])) {
        return $labels[$key];
    }
    
    // cost_message_text -> Mesaj Text Maliyeti gibi dönüştür
    $readable = str_replace(['cost_', 'reward_', '_'], ['', '', ' '], $key);
    return ucwords($readable);
}

// Ayar güncelleme
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['save_settings'])) {
    $updates = $_POST['settings'] ?? [];
    $adminId = $_SESSION['admin_id'];

    // Sadece değişen ayarları filtrele
    $changed = [];
    foreach ($updates as $key => $value) {
        $current = $db->query("SELECT setting_value FROM system_settings WHERE setting_key = ?", [$key])->fetch();
        if ($current && $current['setting_value'] != (string) $value) {
            $changed[$key] = $value;
        }
    }

    $success = 0;
    if (!empty($changed)) {
        require_once __DIR__ . '/../Services/SettingsService.php';
        $results = \App\Services\SettingsService::setMultiple($changed, $adminId);
        $success = count($results['success']);
    }

    header("Location: settings.php?success=$success");
    exit;
}

// Audit log tablosu yoksa oluştur
try {
    $db->query("CREATE TABLE IF NOT EXISTS `settings_audit_log` (
        `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
        `setting_key` VARCHAR(100) NOT NULL,
        `old_value` VARCHAR(255) DEFAULT NULL,
        `new_value` VARCHAR(255) NOT NULL,
        `changed_by` INT NOT NULL,
        `changed_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        `ip_address` VARCHAR(45) DEFAULT NULL,
        `user_agent` VARCHAR(255) DEFAULT NULL,
        INDEX `idx_setting_key` (`setting_key`),
        INDEX `idx_changed_by` (`changed_by`),
        INDEX `idx_changed_at` (`changed_at`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");
} catch (Exception $e) {
    // Tablo zaten varsa sorun yok
}

// Ayar geçmişi
try {
    $auditLogs = $db->query("
        SELECT sal.*, u.email as admin_email
        FROM settings_audit_log sal
        LEFT JOIN users u ON u.id = sal.changed_by
        ORDER BY sal.changed_at DESC
        LIMIT 20
    ")->fetchAll();
} catch (Exception $e) {
    $auditLogs = [];
}
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sistem Ayarları - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <style>
        .settings-category {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 10px 15px;
            border-radius: 8px 8px 0 0;
            margin-bottom: 0;
        }
        .settings-card {
            border: none;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 20px;
        }
        .setting-row {
            display: flex;
            align-items: center;
            padding: 12px 15px;
            border-bottom: 1px solid #eee;
        }
        .setting-row:last-child {
            border-bottom: none;
        }
        .setting-label {
            flex: 1;
        }
        .setting-label h6 {
            margin: 0;
            font-weight: 600;
        }
        .setting-label small {
            color: #6c757d;
        }
        .setting-input {
            width: 120px;
        }
        .setting-unit {
            margin-left: 8px;
            color: #6c757d;
            font-size: 0.875rem;
        }
    </style>
</head>

<body>
    <?php include 'includes/navbar.php'; ?>

    <div class="container-fluid">
        <div class="row">
            <?php include 'includes/sidebar.php'; ?>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 py-4">
                <?php if (isset($_GET['success'])): ?>
                    <div class="alert alert-success alert-dismissible fade show">
                        <?= (int)$_GET['success'] ?> ayar başarıyla güncellendi.
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h4><i class="bi bi-gear-wide-connected"></i> Sistem Ayarları</h4>
                    <div>
                        <button class="btn btn-outline-secondary me-2" data-bs-toggle="modal" data-bs-target="#auditLogModal">
                            <i class="bi bi-clock-history"></i> Değişiklik Geçmişi
                        </button>
                        <button type="submit" form="settingsForm" name="save_settings" class="btn btn-primary">
                            <i class="bi bi-check-lg"></i> Tüm Ayarları Kaydet
                        </button>
                    </div>
                </div>

                <form method="POST" id="settingsForm">
                    <div class="row">
                        <?php foreach ($grouped as $category => $data): ?>
                            <div class="col-md-6">
                                <div class="card settings-card">
                                    <div class="settings-category">
                                        <i class="bi bi-<?= $data['icon'] ?? 'gear' ?>"></i> <?= $data['label'] ?? 'Ayarlar' ?>
                                    </div>
                                    <div class="card-body p-0">
                                        <?php foreach ($data['settings'] as $setting): ?>
                                            <div class="setting-row">
                                                <div class="setting-label">
                                                    <h6><?= htmlspecialchars($setting['label'] ?? getSettingLabel($setting['setting_key'] ?? '')) ?></h6>
                                                    <small class="text-muted"><?= htmlspecialchars($setting['description'] ?? $setting['setting_key'] ?? '') ?></small>
                                                </div>
                                                <div class="d-flex align-items-center">
                                                    <?php if (($setting['setting_type'] ?? 'string') === 'boolean'): ?>
                                                        <div class="form-check form-switch">
                                                            <input type="hidden" name="settings[<?= $setting['setting_key'] ?>]" value="0">
                                                            <input class="form-check-input" type="checkbox"
                                                                name="settings[<?= $setting['setting_key'] ?>]"
                                                                value="1"
                                                                <?= ($setting['setting_value'] ?? '') ? 'checked' : '' ?>>
                                                        </div>
                                                    <?php else: ?>
                                                        <input type="<?= ($setting['setting_type'] ?? 'string') === 'integer' ? 'number' : 'text' ?>" 
                                                            class="form-control setting-input" 
                                                            name="settings[<?= $setting['setting_key'] ?>]"
                                                            value="<?= htmlspecialchars($setting['setting_value'] ?? '') ?>"
                                                            <?= ($setting['setting_type'] ?? 'string') === 'integer' ? 'step="1"' : '' ?>>
                                                        <span class="setting-unit">
                                                            <?php
                                                            $key = $setting['setting_key'] ?? '';
                                                            if (strpos($key, 'cost_') === 0 || strpos($key, 'reward_') === 0) {
                                                                echo 'kredi';
                                                            } elseif (strpos($key, 'tier') !== false || strpos($key, 'percent') !== false) {
                                                                echo '%';
                                                            } elseif (strpos($key, 'seconds') !== false || strpos($key, 'delay') !== false) {
                                                                echo 'sn';
                                                            } elseif (strpos($key, 'limit') !== false) {
                                                                echo 'adet';
                                                            } elseif (strpos($setting['setting_key'], 'rate') !== false) {
                                                                echo 'TL';
                                                            }
                                                            ?>
                                                        </span>
                                                    <?php endif; ?>
                                                </div>
                                            </div>
                                        <?php endforeach; ?>
                                    </div>
                                </div>
                            </div>
                        <?php endforeach; ?>
                    </div>
                    
                    <div class="text-center mb-4">
                        <button type="submit" name="save_settings" class="btn btn-primary btn-lg">
                            <i class="bi bi-check-circle"></i> Tüm Ayarları Kaydet
                        </button>
                    </div>
                </form>
            </main>
        </div>
    </div>

    <!-- Değişiklik Geçmişi Modal -->
    <div class="modal fade" id="auditLogModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="bi bi-clock-history"></i> Değişiklik Geçmişi</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <?php if (empty($auditLogs)): ?>
                        <p class="text-muted text-center py-4">Henüz değişiklik yapılmamış.</p>
                    <?php else: ?>
                        <div class="table-responsive">
                            <table class="table table-sm">
                                <thead>
                                    <tr>
                                        <th>Tarih</th>
                                        <th>Ayar</th>
                                        <th>Eski Değer</th>
                                        <th>Yeni Değer</th>
                                        <th>Değiştiren</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <?php foreach ($auditLogs as $log): ?>
                                        <tr>
                                            <td><?= date('d.m.Y H:i', strtotime($log['changed_at'])) ?></td>
                                            <td><code><?= htmlspecialchars($log['setting_key']) ?></code></td>
                                            <td><span class="text-danger"><?= htmlspecialchars($log['old_value']) ?></span></td>
                                            <td><span class="text-success"><?= htmlspecialchars($log['new_value']) ?></span></td>
                                            <td><?= htmlspecialchars($log['admin_email'] ?? 'N/A') ?></td>
                                        </tr>
                                    <?php endforeach; ?>
                                </tbody>
                            </table>
                        </div>
                    <?php endif; ?>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>

</html>
