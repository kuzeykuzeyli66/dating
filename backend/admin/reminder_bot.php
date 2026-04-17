<?php
/**
 * DatingTP - Hatırlatma Botu Yönetimi
 * 
 * Bu sayfa hatırlatma botu ayarlarını yönetir:
 * - Zaman dilimi ayarları (3, 6, 12 saat)
 * - Mesaj şablonları (ekleme, düzenleme, silme)
 * - Gönderim istatistikleri
 * - Log görüntüleme
 */
require_once 'auth_check.php';

$message = '';
$error = '';
$activeTab = $_GET['tab'] ?? 'settings';
$testOutput = '';

// ============================================================================
// TEST ÇALIŞTIRMA (ŞARTSIZ)
// ============================================================================
if (isset($_GET['test_run'])) {
    ob_start();
    
    // Test modunu aktifleştir
    define('REMINDER_BOT_TEST_MODE', true);
    require_once dirname(__DIR__) . '/cron/send_reminders.php';
    
    $testOutput = ob_get_clean();
    $message = 'Test çalıştırıldı! Sonuçları aşağıda görebilirsiniz.';
    $activeTab = 'logs';
}

// ============================================================================
// POST İŞLEMLERİ
// ============================================================================

// Yeni Ayar Ekle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_setting'])) {
    $hoursInactive = (int) $_POST['hours_inactive'];
    $minMessages = (int) $_POST['min_messages'];
    $maxMessages = (int) $_POST['max_messages'];
    $minInterval = (int) $_POST['min_interval'];
    $maxInterval = (int) $_POST['max_interval'];
    
    try {
        // Aynı saat ayarı var mı kontrol et
        $exists = $db->query("SELECT id FROM reminder_settings WHERE hours_inactive = ?", [$hoursInactive])->fetch();
        if ($exists) {
            $error = 'Bu saat ayarı zaten mevcut!';
        } else {
            $db->query("
                INSERT INTO reminder_settings (hours_inactive, min_messages, max_messages, min_interval_seconds, max_interval_seconds, is_active, priority)
                VALUES (?, ?, ?, ?, ?, 1, ?)
            ", [$hoursInactive, $minMessages, $maxMessages, $minInterval, $maxInterval, $hoursInactive]);
            $message = 'Yeni ayar eklendi!';
        }
    } catch (Exception $e) {
        $error = 'Ayar eklenemedi: ' . $e->getMessage();
    }
}

// Ayar Sil
if (isset($_GET['delete_setting'])) {
    $settingId = (int) $_GET['delete_setting'];
    try {
        $db->query("DELETE FROM reminder_settings WHERE id = ?", [$settingId]);
        $message = 'Ayar silindi!';
    } catch (Exception $e) {
        $error = 'Ayar silinemedi: ' . $e->getMessage();
    }
}

// Ayarları Kaydet
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['save_settings'])) {
    $settings = $_POST['settings'] ?? [];
    
    foreach ($settings as $id => $data) {
        try {
            $db->query("
                UPDATE reminder_settings SET
                    min_messages = ?,
                    max_messages = ?,
                    min_interval_seconds = ?,
                    max_interval_seconds = ?,
                    is_active = ?,
                    updated_at = NOW()
                WHERE id = ?
            ", [
                (int) $data['min_messages'],
                (int) $data['max_messages'],
                (int) $data['min_interval'],
                (int) $data['max_interval'],
                isset($data['is_active']) ? 1 : 0,
                (int) $id
            ]);
        } catch (Exception $e) {
            $error = 'Ayarlar kaydedilemedi: ' . $e->getMessage();
        }
    }
    
    if (!$error) {
        $message = 'Ayarlar başarıyla kaydedildi!';
    }
}

// Yeni Mesaj Ekle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_message'])) {
    $messageText = trim($_POST['message_text'] ?? '');
    $messageType = $_POST['message_type'] ?? 'text';
    $genderTarget = $_POST['gender_target'] ?? 'all';
    $settingId = $_POST['setting_id'] ?: null;
    
    if (empty($messageText)) {
        $error = 'Mesaj metni boş olamaz!';
    } else {
        try {
            // Medya yükleme
            $mediaPath = null;
            if ($messageType !== 'text' && isset($_FILES['media_file']) && $_FILES['media_file']['error'] === UPLOAD_ERR_OK) {
                $uploadDir = '../uploads/reminder_messages/';
                if (!is_dir($uploadDir)) {
                    mkdir($uploadDir, 0755, true);
                }
                
                $ext = pathinfo($_FILES['media_file']['name'], PATHINFO_EXTENSION);
                $fileName = 'reminder_' . time() . '_' . rand(1000, 9999) . '.' . strtolower($ext);
                move_uploaded_file($_FILES['media_file']['tmp_name'], $uploadDir . $fileName);
                $mediaPath = 'reminder_messages/' . $fileName;
            }
            
            $db->query("
                INSERT INTO reminder_messages 
                (setting_id, message_text, message_type, media_path, gender_target, is_active, sort_order)
                VALUES (?, ?, ?, ?, ?, 1, (SELECT IFNULL(MAX(sort_order), 0) + 1 FROM reminder_messages rm2))
            ", [$settingId, $messageText, $messageType, $mediaPath, $genderTarget]);
            
            $message = 'Yeni mesaj eklendi!';
            $activeTab = 'messages';
        } catch (Exception $e) {
            $error = 'Mesaj eklenemedi: ' . $e->getMessage();
        }
    }
}

// Mesaj Düzenle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['edit_message'])) {
    $messageId = (int) $_POST['message_id'];
    $messageText = trim($_POST['message_text'] ?? '');
    $genderTarget = $_POST['gender_target'] ?? 'all';
    $isActive = isset($_POST['is_active']) ? 1 : 0;
    
    if (empty($messageText)) {
        $error = 'Mesaj metni boş olamaz!';
    } else {
        try {
            $db->query("
                UPDATE reminder_messages SET
                    message_text = ?,
                    gender_target = ?,
                    is_active = ?,
                    updated_at = NOW()
                WHERE id = ?
            ", [$messageText, $genderTarget, $isActive, $messageId]);
            
            $message = 'Mesaj güncellendi!';
            $activeTab = 'messages';
        } catch (Exception $e) {
            $error = 'Mesaj güncellenemedi: ' . $e->getMessage();
        }
    }
}

// Mesaj Sil
if (isset($_GET['delete_message'])) {
    $messageId = (int) $_GET['delete_message'];
    try {
        $db->query("DELETE FROM reminder_messages WHERE id = ?", [$messageId]);
        $message = 'Mesaj silindi!';
        $activeTab = 'messages';
    } catch (Exception $e) {
        $error = 'Mesaj silinemedi: ' . $e->getMessage();
    }
}

// ============================================================================
// VERİLERİ ÇEK
// ============================================================================

// Ayarlar
$settings = $db->query("SELECT * FROM reminder_settings ORDER BY hours_inactive")->fetchAll();

// Mesajlar
$messages = $db->query("
    SELECT rm.*, rs.hours_inactive
    FROM reminder_messages rm
    LEFT JOIN reminder_settings rs ON rs.id = rm.setting_id
    ORDER BY rm.sort_order, rm.id
")->fetchAll();

// İstatistikler
$stats = [];

// Bugünkü gönderimler
$stats['today'] = $db->query("
    SELECT COUNT(*) as count FROM reminder_logs 
    WHERE DATE(created_at) = CURDATE() AND status = 'success'
")->fetch()['count'] ?? 0;

// Bu haftaki gönderimler
$stats['week'] = $db->query("
    SELECT COUNT(*) as count FROM reminder_logs 
    WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY) AND status = 'success'
")->fetch()['count'] ?? 0;

// Toplam gönderim
$stats['total'] = $db->query("
    SELECT COUNT(*) as count FROM reminder_logs WHERE status = 'success'
")->fetch()['count'] ?? 0;

// Son 10 log
$recentLogs = $db->query("
    SELECT rl.*, 
           u1.nickname as customer_name,
           u2.nickname as bot_name,
           rs.hours_inactive
    FROM reminder_logs rl
    LEFT JOIN users u1 ON u1.id = rl.customer_id
    LEFT JOIN users u2 ON u2.id = rl.bot_id
    LEFT JOIN reminder_settings rs ON rs.id = rl.setting_id
    ORDER BY rl.created_at DESC
    LIMIT 20
")->fetchAll();

// Zaman dilimi istatistikleri
$settingStats = [];
foreach ($settings as $s) {
    $settingStats[$s['id']] = $db->query("
        SELECT COUNT(*) as count FROM reminder_logs 
        WHERE setting_id = ? AND status = 'success' AND created_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR)
    ", [$s['id']])->fetch()['count'] ?? 0;
}
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hatırlatma Botu - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <style>
        .stat-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 15px;
            padding: 20px;
            text-align: center;
        }
        .stat-card.green {
            background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%);
        }
        .stat-card.orange {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
        }
        .stat-card h3 {
            font-size: 2.5rem;
            font-weight: bold;
            margin: 0;
        }
        .message-card {
            border-left: 4px solid #667eea;
            transition: all 0.3s;
        }
        .message-card:hover {
            transform: translateX(5px);
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }
        .message-card.inactive {
            opacity: 0.5;
            border-left-color: #ccc;
        }
        .setting-card {
            border-radius: 15px;
            overflow: hidden;
        }
        .setting-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 15px 20px;
        }
        .gender-badge {
            font-size: 0.75rem;
        }
    </style>
</head>

<body>
    <?php include 'includes/navbar.php'; ?>

    <div class="container-fluid">
        <div class="row">
            <?php include 'includes/sidebar.php'; ?>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 py-4">
                <!-- Başarı/Hata Mesajları -->
                <?php if ($message): ?>
                    <div class="alert alert-success alert-dismissible fade show">
                        <i class="bi bi-check-circle me-2"></i><?= htmlspecialchars($message) ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>
                
                <?php if ($error): ?>
                    <div class="alert alert-danger alert-dismissible fade show">
                        <i class="bi bi-exclamation-triangle me-2"></i><?= htmlspecialchars($error) ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <!-- Sayfa Başlığı -->
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h4><i class="bi bi-robot me-2"></i>Hatırlatma Botu Yönetimi</h4>
                    <div>
                        <a href="?test_run=1" class="btn btn-warning me-2" onclick="return confirm('Test çalıştırılacak. Onaylıyor musunuz?')">
                            <i class="bi bi-play-fill me-1"></i> Test Çalıştır
                        </a>
                        <button class="btn btn-outline-info me-2" data-bs-toggle="modal" data-bs-target="#cronModal">
                            <i class="bi bi-clock-history me-1"></i> Cron Bilgisi
                        </button>
                        <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addMessageModal">
                            <i class="bi bi-plus-circle me-1"></i> Yeni Mesaj
                        </button>
                    </div>
                </div>

                <!-- İstatistik Kartları -->
                <div class="row mb-4">
                    <div class="col-md-4">
                        <div class="stat-card">
                            <h3><?= $stats['today'] ?></h3>
                            <p class="mb-0"><i class="bi bi-calendar-day me-1"></i> Bugün Gönderilen</p>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="stat-card green">
                            <h3><?= $stats['week'] ?></h3>
                            <p class="mb-0"><i class="bi bi-calendar-week me-1"></i> Bu Hafta</p>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="stat-card orange">
                            <h3><?= $stats['total'] ?></h3>
                            <p class="mb-0"><i class="bi bi-envelope-check me-1"></i> Toplam Gönderim</p>
                        </div>
                    </div>
                </div>

                <!-- Tab Menüsü -->
                <ul class="nav nav-tabs mb-4" id="reminderTabs">
                    <li class="nav-item">
                        <a class="nav-link <?= $activeTab === 'settings' ? 'active' : '' ?>" 
                           href="?tab=settings">
                            <i class="bi bi-gear me-1"></i> Ayarlar
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link <?= $activeTab === 'messages' ? 'active' : '' ?>" 
                           href="?tab=messages">
                            <i class="bi bi-chat-text me-1"></i> Mesajlar
                            <span class="badge bg-secondary"><?= count($messages) ?></span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link <?= $activeTab === 'logs' ? 'active' : '' ?>" 
                           href="?tab=logs">
                            <i class="bi bi-list-task me-1"></i> Gönderim Logları
                        </a>
                    </li>
                </ul>

                <!-- TAB İÇERİKLERİ -->
                
                <!-- AYARLAR TAB -->
                <?php if ($activeTab === 'settings'): ?>
                <form method="POST">
                    <div class="row">
                        <?php foreach ($settings as $setting): ?>
                        <div class="col-md-4 mb-4">
                            <div class="card setting-card">
                                <div class="setting-header d-flex justify-content-between align-items-center">
                                    <div>
                                        <i class="bi bi-clock me-2"></i>
                                        <strong><?= $setting['hours_inactive'] ?> Saat</strong>
                                    </div>
                                    <div class="d-flex align-items-center gap-2">
                                        <div class="form-check form-switch mb-0">
                                            <input class="form-check-input" type="checkbox" 
                                                   name="settings[<?= $setting['id'] ?>][is_active]"
                                                   id="active_<?= $setting['id'] ?>"
                                                   <?= $setting['is_active'] ? 'checked' : '' ?>>
                                        </div>
                                        <a href="?delete_setting=<?= $setting['id'] ?>" class="text-white" onclick="return confirm('Bu ayarı silmek istiyor musunuz?')">
                                            <i class="bi bi-trash"></i>
                                        </a>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <p class="text-muted mb-3">
                                        Son 24 saatte <strong><?= $settingStats[$setting['id']] ?? 0 ?></strong> gönderim
                                    </p>
                                    
                                    <div class="mb-3">
                                        <label class="form-label fw-bold">Mesaj Sayısı</label>
                                        <div class="input-group">
                                            <input type="number" class="form-control" 
                                                   name="settings[<?= $setting['id'] ?>][min_messages]"
                                                   value="<?= $setting['min_messages'] ?>" min="1" max="10">
                                            <span class="input-group-text">ile</span>
                                            <input type="number" class="form-control" 
                                                   name="settings[<?= $setting['id'] ?>][max_messages]"
                                                   value="<?= $setting['max_messages'] ?>" min="1" max="10">
                                            <span class="input-group-text">arası</span>
                                        </div>
                                    </div>
                                    
                                    <div class="mb-0">
                                        <label class="form-label fw-bold">Mesaj Aralığı (saniye)</label>
                                        <div class="input-group">
                                            <input type="number" class="form-control" 
                                                   name="settings[<?= $setting['id'] ?>][min_interval]"
                                                   value="<?= $setting['min_interval_seconds'] ?>" min="10" max="600">
                                            <span class="input-group-text">ile</span>
                                            <input type="number" class="form-control" 
                                                   name="settings[<?= $setting['id'] ?>][max_interval]"
                                                   value="<?= $setting['max_interval_seconds'] ?>" min="10" max="600">
                                            <span class="input-group-text">sn</span>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <?php endforeach; ?>
                    </div>
                    
                    <div class="text-center mb-4">
                        <button type="submit" name="save_settings" class="btn btn-primary btn-lg">
                            <i class="bi bi-check-circle me-2"></i>Ayarları Kaydet
                        </button>
                    </div>
                </form>
                
                <!-- Yeni Ayar Ekle -->
                <div class="card">
                    <div class="card-header bg-success text-white">
                        <i class="bi bi-plus-circle me-2"></i>Yeni Ayar Ekle
                    </div>
                    <div class="card-body">
                        <form method="POST" class="row g-3">
                            <div class="col-md-2">
                                <label class="form-label">Saat</label>
                                <input type="number" name="hours_inactive" class="form-control" placeholder="24" min="1" max="168" required>
                                <small class="text-muted">Kaç saat inaktif</small>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label">Min Mesaj</label>
                                <input type="number" name="min_messages" class="form-control" value="1" min="1" max="10" required>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label">Max Mesaj</label>
                                <input type="number" name="max_messages" class="form-control" value="3" min="1" max="10" required>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label">Min Aralık (sn)</label>
                                <input type="number" name="min_interval" class="form-control" value="30" min="10" max="600" required>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label">Max Aralık (sn)</label>
                                <input type="number" name="max_interval" class="form-control" value="120" min="10" max="600" required>
                            </div>
                            <div class="col-md-2 d-flex align-items-end">
                                <button type="submit" name="add_setting" class="btn btn-success w-100">
                                    <i class="bi bi-plus"></i> Ekle
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
                <?php endif; ?>

                <!-- MESAJLAR TAB -->
                <?php if ($activeTab === 'messages'): ?>
                <div class="row">
                    <?php if (empty($messages)): ?>
                        <div class="col-12">
                            <div class="alert alert-info text-center">
                                <i class="bi bi-info-circle me-2"></i>
                                Henüz mesaj şablonu eklenmemiş. 
                                <button class="btn btn-primary btn-sm ms-2" data-bs-toggle="modal" data-bs-target="#addMessageModal">
                                    <i class="bi bi-plus"></i> Ekle
                                </button>
                            </div>
                        </div>
                    <?php else: ?>
                        <?php foreach ($messages as $msg): ?>
                        <div class="col-md-6 mb-3">
                            <div class="card message-card <?= $msg['is_active'] ? '' : 'inactive' ?>">
                                <div class="card-body">
                                    <div class="d-flex justify-content-between mb-2">
                                        <div>
                                            <?php if ($msg['gender_target'] === 'male'): ?>
                                                <span class="badge bg-primary gender-badge"><i class="bi bi-gender-male"></i> Erkekler</span>
                                            <?php elseif ($msg['gender_target'] === 'female'): ?>
                                                <span class="badge bg-danger gender-badge"><i class="bi bi-gender-female"></i> Kadınlar</span>
                                            <?php else: ?>
                                                <span class="badge bg-secondary gender-badge"><i class="bi bi-people"></i> Herkes</span>
                                            <?php endif; ?>
                                            
                                            <?php if ($msg['hours_inactive']): ?>
                                                <span class="badge bg-info"><?= $msg['hours_inactive'] ?> saat</span>
                                            <?php endif; ?>
                                            
                                            <?php if ($msg['message_type'] !== 'text'): ?>
                                                <span class="badge bg-warning"><?= ucfirst($msg['message_type']) ?></span>
                                            <?php endif; ?>
                                            
                                            <?php if (!$msg['is_active']): ?>
                                                <span class="badge bg-dark">Pasif</span>
                                            <?php endif; ?>
                                        </div>
                                        <small class="text-muted">
                                            <i class="bi bi-graph-up me-1"></i><?= $msg['usage_count'] ?> kullanım
                                        </small>
                                    </div>
                                    
                                    <p class="card-text mb-3"><?= htmlspecialchars($msg['message_text']) ?></p>
                                    
                                    <?php if ($msg['media_path']): ?>
                                        <p class="text-muted small mb-2">
                                            <i class="bi bi-file-earmark me-1"></i>
                                            <?= htmlspecialchars($msg['media_path']) ?>
                                        </p>
                                    <?php endif; ?>
                                    
                                    <div class="d-flex gap-2">
                                        <button class="btn btn-sm btn-outline-primary" 
                                                data-bs-toggle="modal" 
                                                data-bs-target="#editMessageModal"
                                                onclick="editMessage(<?= htmlspecialchars(json_encode($msg)) ?>)">
                                            <i class="bi bi-pencil"></i> Düzenle
                                        </button>
                                        <a href="?tab=messages&delete_message=<?= $msg['id'] ?>" 
                                           class="btn btn-sm btn-outline-danger"
                                           onclick="return confirm('Bu mesajı silmek istediğinize emin misiniz?')">
                                            <i class="bi bi-trash"></i> Sil
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <?php endforeach; ?>
                    <?php endif; ?>
                </div>
                <?php endif; ?>

                <!-- LOGLAR TAB -->
                <?php if ($activeTab === 'logs'): ?>
                <div class="card">
                    <div class="card-header">
                        <i class="bi bi-list-task me-2"></i>Son Gönderimler
                    </div>
                    <div class="card-body p-0">
                        <?php if (empty($recentLogs)): ?>
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-inbox display-1"></i>
                                <p class="mt-3">Henüz gönderim yapılmamış</p>
                            </div>
                        <?php else: ?>
                        <div class="table-responsive">
                            <table class="table table-hover mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th>Tarih</th>
                                        <th>Müşteri</th>
                                        <th>Bot</th>
                                        <th>Zaman Dilimi</th>
                                        <th>Mesaj Sayısı</th>
                                        <th>Durum</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <?php foreach ($recentLogs as $log): ?>
                                    <tr>
                                        <td>
                                            <small><?= date('d.m.Y H:i', strtotime($log['created_at'])) ?></small>
                                        </td>
                                        <td>
                                            <a href="customers.php?id=<?= $log['customer_id'] ?>">
                                                <?= htmlspecialchars($log['customer_name'] ?? 'N/A') ?>
                                            </a>
                                        </td>
                                        <td>
                                            <a href="bots.php?edit=<?= $log['bot_id'] ?>">
                                                <?= htmlspecialchars($log['bot_name'] ?? 'N/A') ?>
                                            </a>
                                        </td>
                                        <td>
                                            <span class="badge bg-info"><?= $log['hours_inactive'] ?? $log['hours_inactive'] ?> saat</span>
                                        </td>
                                        <td>
                                            <span class="badge bg-primary"><?= $log['messages_sent'] ?></span>
                                        </td>
                                        <td>
                                            <?php if ($log['status'] === 'success'): ?>
                                                <span class="badge bg-success">Başarılı</span>
                                            <?php elseif ($log['status'] === 'failed'): ?>
                                                <span class="badge bg-danger" title="<?= htmlspecialchars($log['error_message'] ?? '') ?>">Başarısız</span>
                                            <?php else: ?>
                                                <span class="badge bg-warning">Atlandı</span>
                                            <?php endif; ?>
                                        </td>
                                    </tr>
                                    <?php endforeach; ?>
                                </tbody>
                            </table>
                        </div>
                        <?php endif; ?>
                    </div>
                </div>
                
                <!-- TEST ÇIKTISI -->
                <?php if ($testOutput): ?>
                <div class="card mt-4">
                    <div class="card-header bg-warning">
                        <i class="bi bi-terminal me-2"></i>Test Çıktısı
                    </div>
                    <div class="card-body">
                        <pre class="bg-dark text-white p-3 rounded mb-0" style="max-height: 400px; overflow-y: auto;"><?= htmlspecialchars($testOutput) ?></pre>
                    </div>
                </div>
                <?php endif; ?>

                <?php endif; ?>

            </main>
        </div>
    </div>

    <!-- YENİ MESAJ MODAL -->
    <div class="modal fade" id="addMessageModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <form method="POST" enctype="multipart/form-data">
                    <div class="modal-header bg-primary text-white">
                        <h5 class="modal-title"><i class="bi bi-plus-circle me-2"></i>Yeni Mesaj Şablonu</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">Mesaj Metni *</label>
                            <textarea name="message_text" class="form-control" rows="3" required
                                      placeholder="Mesaj içeriğini yazın..."></textarea>
                            <small class="text-muted">Emoji kullanabilirsiniz 💕</small>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-4">
                                <label class="form-label">Mesaj Tipi</label>
                                <select name="message_type" class="form-select" id="addMsgType" onchange="toggleMediaUpload('add')">
                                    <option value="text">Metin</option>
                                    <option value="photo">Fotoğraf</option>
                                    <option value="video">Video</option>
                                    <option value="audio">Ses</option>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Hedef Cinsiyet</label>
                                <select name="gender_target" class="form-select">
                                    <option value="all">Herkese</option>
                                    <option value="male">Sadece Erkekler</option>
                                    <option value="female">Sadece Kadınlar</option>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Zaman Dilimi</label>
                                <select name="setting_id" class="form-select">
                                    <option value="">Tüm Zaman Dilimleri</option>
                                    <?php foreach ($settings as $s): ?>
                                        <option value="<?= $s['id'] ?>"><?= $s['hours_inactive'] ?> Saat</option>
                                    <?php endforeach; ?>
                                </select>
                            </div>
                        </div>
                        
                        <div class="mt-3" id="addMediaUpload" style="display:none;">
                            <label class="form-label">Medya Dosyası</label>
                            <input type="file" name="media_file" class="form-control" accept="image/*,video/*,audio/*">
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">İptal</button>
                        <button type="submit" name="add_message" class="btn btn-primary">
                            <i class="bi bi-plus-circle me-1"></i> Ekle
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- MESAJ DÜZENLE MODAL -->
    <div class="modal fade" id="editMessageModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <form method="POST">
                    <input type="hidden" name="message_id" id="editMsgId">
                    <div class="modal-header bg-warning">
                        <h5 class="modal-title"><i class="bi bi-pencil me-2"></i>Mesaj Düzenle</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">Mesaj Metni *</label>
                            <textarea name="message_text" class="form-control" rows="3" required id="editMsgText"></textarea>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <label class="form-label">Hedef Cinsiyet</label>
                                <select name="gender_target" class="form-select" id="editMsgGender">
                                    <option value="all">Herkese</option>
                                    <option value="male">Sadece Erkekler</option>
                                    <option value="female">Sadece Kadınlar</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Durum</label>
                                <div class="form-check form-switch mt-2">
                                    <input class="form-check-input" type="checkbox" name="is_active" id="editMsgActive">
                                    <label class="form-check-label" for="editMsgActive">Aktif</label>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">İptal</button>
                        <button type="submit" name="edit_message" class="btn btn-warning">
                            <i class="bi bi-check me-1"></i> Güncelle
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- CRON BİLGİSİ MODAL -->
    <div class="modal fade" id="cronModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header bg-info text-white">
                    <h5 class="modal-title"><i class="bi bi-clock-history me-2"></i>Cron Job Kurulumu</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="alert alert-info">
                        <i class="bi bi-info-circle me-2"></i>
                        Hatırlatma botunun çalışması için aşağıdaki cron job'u sunucunuza eklemeniz gerekmektedir.
                    </div>
                    
                    <h6>1. Cron Job Komutu (Her 15 dakikada bir):</h6>
                    <div class="bg-dark text-white p-3 rounded mb-3">
                        <code>*/15 * * * * php /path/to/your/backend/cron/send_reminders.php >> /var/log/reminder_bot.log 2>&1</code>
                    </div>
                    
                    <h6>2. cPanel üzerinden eklemek için:</h6>
                    <ol>
                        <li>cPanel → Cron Jobs bölümüne gidin</li>
                        <li>"Add New Cron Job" butonuna tıklayın</li>
                        <li>Minute: */15, Hour: *, Day: *, Month: *, Weekday: *</li>
                        <li>Command alanına yukarıdaki komutu yapıştırın</li>
                        <li>Kaydedin</li>
                    </ol>
                    
                    <div class="alert alert-warning mt-3">
                        <i class="bi bi-exclamation-triangle me-2"></i>
                        <strong>Önemli:</strong> /path/to/your/backend kısmını kendi sunucu yolunuzla değiştirin!
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Mesaj düzenleme
        function editMessage(msg) {
            document.getElementById('editMsgId').value = msg.id;
            document.getElementById('editMsgText').value = msg.message_text;
            document.getElementById('editMsgGender').value = msg.gender_target;
            document.getElementById('editMsgActive').checked = msg.is_active == 1;
        }
        
        // Medya upload toggle
        function toggleMediaUpload(prefix) {
            const type = document.getElementById(prefix + 'MsgType').value;
            const uploadDiv = document.getElementById(prefix + 'MediaUpload');
            uploadDiv.style.display = type !== 'text' ? 'block' : 'none';
        }
    </script>
</body>

</html>
