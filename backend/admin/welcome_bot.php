<?php
/**
 * DatingTP - Karşılama Botu Yönetimi
 * 
 * Online kullanıcılara mesaj gönderme:
 * - Yeni online olanlara
 * - 15 dakika online olanlara
 * - 30 dakika online olanlara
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
    
    // Test modunu etkinleştir
    define('WELCOME_BOT_TEST_MODE', true);
    require_once dirname(__DIR__) . '/cron/send_welcomes.php';
    
    $testOutput = ob_get_clean();
    $message = 'Test çalıştırıldı! Sonuçları aşağıda görebilirsiniz.';
    $activeTab = 'logs';
}

// ============================================================================
// POST İŞLEMLERİ
// ============================================================================

// Yeni Ayar Ekle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_setting'])) {
    $minutesOnline = (int) $_POST['minutes_online'];
    $minMessages = (int) $_POST['min_messages'];
    $maxMessages = (int) $_POST['max_messages'];
    $minInterval = (int) $_POST['min_interval'];
    $maxInterval = (int) $_POST['max_interval'];
    
    try {
        // Aynı dakika ayarı var mı kontrol et
        $exists = $db->query("SELECT id FROM welcome_settings WHERE minutes_online = ?", [$minutesOnline])->fetch();
        if ($exists) {
            $error = 'Bu dakika ayarı zaten mevcut!';
        } else {
            $db->query("
                INSERT INTO welcome_settings (minutes_online, min_messages, max_messages, min_interval_seconds, max_interval_seconds, is_active, priority)
                VALUES (?, ?, ?, ?, ?, 1, ?)
            ", [$minutesOnline, $minMessages, $maxMessages, $minInterval, $maxInterval, $minutesOnline]);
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
        $db->query("DELETE FROM welcome_settings WHERE id = ?", [$settingId]);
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
                UPDATE welcome_settings SET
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
    $genderTarget = $_POST['gender_target'] ?? 'all';
    $settingId = $_POST['setting_id'] ?: null;
    
    if (empty($messageText)) {
        $error = 'Mesaj metni boş olamaz!';
    } else {
        try {
            $db->query("
                INSERT INTO welcome_messages 
                (setting_id, message_text, message_type, gender_target, is_active, sort_order)
                VALUES (?, ?, 'text', ?, 1, (SELECT IFNULL(MAX(sort_order), 0) + 1 FROM welcome_messages wm2))
            ", [$settingId, $messageText, $genderTarget]);
            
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
                UPDATE welcome_messages SET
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
        $db->query("DELETE FROM welcome_messages WHERE id = ?", [$messageId]);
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
$settings = $db->query("SELECT * FROM welcome_settings ORDER BY minutes_online")->fetchAll();

// Mesajlar
$messages = $db->query("
    SELECT wm.*, ws.minutes_online
    FROM welcome_messages wm
    LEFT JOIN welcome_settings ws ON ws.id = wm.setting_id
    ORDER BY wm.sort_order, wm.id
")->fetchAll();

// İstatistikler
$stats = [];
$stats['today'] = $db->query("
    SELECT COUNT(*) as count FROM welcome_logs 
    WHERE DATE(created_at) = CURDATE() AND status = 'success'
")->fetch()['count'] ?? 0;

$stats['week'] = $db->query("
    SELECT COUNT(*) as count FROM welcome_logs 
    WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY) AND status = 'success'
")->fetch()['count'] ?? 0;

$stats['total'] = $db->query("
    SELECT COUNT(*) as count FROM welcome_logs WHERE status = 'success'
")->fetch()['count'] ?? 0;

// Son loglar
$recentLogs = $db->query("
    SELECT wl.*, 
           u1.nickname as customer_name,
           u2.nickname as bot_name,
           ws.minutes_online
    FROM welcome_logs wl
    LEFT JOIN users u1 ON u1.id = wl.customer_id
    LEFT JOIN users u2 ON u2.id = wl.bot_id
    LEFT JOIN welcome_settings ws ON ws.id = wl.setting_id
    ORDER BY wl.created_at DESC
    LIMIT 20
")->fetchAll();

// Ayar istatistikleri
$settingStats = [];
foreach ($settings as $s) {
    $settingStats[$s['id']] = $db->query("
        SELECT COUNT(*) as count FROM welcome_logs 
        WHERE setting_id = ? AND status = 'success' AND created_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR)
    ", [$s['id']])->fetch()['count'] ?? 0;
}
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Karşılama Botu - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <style>
        .stat-card {
            background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%);
            color: white;
            border-radius: 15px;
            padding: 20px;
            text-align: center;
        }
        .stat-card.purple {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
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
            border-left: 4px solid #11998e;
            transition: all 0.3s;
        }
        .message-card:hover {
            transform: translateX(5px);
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
            background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%);
            color: white;
            padding: 15px 20px;
        }
    </style>
</head>

<body>
    <?php include 'includes/navbar.php'; ?>

    <div class="container-fluid">
        <div class="row">
            <?php include 'includes/sidebar.php'; ?>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 py-4">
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

                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h4><i class="bi bi-hand-wave me-2"></i>Karşılama Botu Yönetimi</h4>
                    <div>
                        <a href="?test_run=1" class="btn btn-success me-2" onclick="return confirm('Test çalıştırılacak (şartlar olmadan). Onaylıyor musunuz?')">
                            <i class="bi bi-play-fill me-1"></i> Test Çalıştır
                        </a>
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
                        <div class="stat-card purple">
                            <h3><?= $stats['week'] ?></h3>
                            <p class="mb-0"><i class="bi bi-calendar-week me-1"></i> Bu Hafta</p>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="stat-card orange">
                            <h3><?= $stats['total'] ?></h3>
                            <p class="mb-0"><i class="bi bi-envelope-check me-1"></i> Toplam</p>
                        </div>
                    </div>
                </div>

                <!-- Tab Menüsü -->
                <ul class="nav nav-tabs mb-4">
                    <li class="nav-item">
                        <a class="nav-link <?= $activeTab === 'settings' ? 'active' : '' ?>" href="?tab=settings">
                            <i class="bi bi-gear me-1"></i> Ayarlar
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link <?= $activeTab === 'messages' ? 'active' : '' ?>" href="?tab=messages">
                            <i class="bi bi-chat-text me-1"></i> Mesajlar
                            <span class="badge bg-secondary"><?= count($messages) ?></span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link <?= $activeTab === 'logs' ? 'active' : '' ?>" href="?tab=logs">
                            <i class="bi bi-list-task me-1"></i> Loglar
                        </a>
                    </li>
                </ul>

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
                                        <strong><?= $setting['minutes_online'] == 0 ? 'Yeni Online' : $setting['minutes_online'] . ' Dakika' ?></strong>
                                    </div>
                                    <div class="d-flex align-items-center gap-2">
                                        <div class="form-check form-switch mb-0">
                                            <input class="form-check-input" type="checkbox" 
                                                   name="settings[<?= $setting['id'] ?>][is_active]"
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
                                        <label class="form-label fw-bold">Aralık (saniye)</label>
                                        <div class="input-group">
                                            <input type="number" class="form-control" 
                                                   name="settings[<?= $setting['id'] ?>][min_interval]"
                                                   value="<?= $setting['min_interval_seconds'] ?>" min="10" max="300">
                                            <span class="input-group-text">ile</span>
                                            <input type="number" class="form-control" 
                                                   name="settings[<?= $setting['id'] ?>][max_interval]"
                                                   value="<?= $setting['max_interval_seconds'] ?>" min="10" max="300">
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <?php endforeach; ?>
                    </div>
                    
                    <div class="text-center mb-4">
                        <button type="submit" name="save_settings" class="btn btn-primary btn-lg">
                            <i class="bi bi-check-circle me-2"></i>Kaydet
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
                                <label class="form-label">Dakika</label>
                                <input type="number" name="minutes_online" class="form-control" placeholder="15" min="0" max="120" required>
                                <small class="text-muted">0 = Yeni Online</small>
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
                                <input type="number" name="min_interval" class="form-control" value="30" min="10" max="300" required>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label">Max Aralık (sn)</label>
                                <input type="number" name="max_interval" class="form-control" value="120" min="10" max="300" required>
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
                                <i class="bi bi-info-circle me-2"></i>Henüz mesaj yok.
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
                                                <span class="badge bg-primary"><i class="bi bi-gender-male"></i> Erkekler</span>
                                            <?php elseif ($msg['gender_target'] === 'female'): ?>
                                                <span class="badge bg-danger"><i class="bi bi-gender-female"></i> Kadınlar</span>
                                            <?php else: ?>
                                                <span class="badge bg-secondary"><i class="bi bi-people"></i> Herkes</span>
                                            <?php endif; ?>
                                            
                                            <?php if ($msg['minutes_online'] !== null): ?>
                                                <span class="badge bg-info"><?= $msg['minutes_online'] == 0 ? 'Yeni' : $msg['minutes_online'] . ' dk' ?></span>
                                            <?php endif; ?>
                                        </div>
                                        <small class="text-muted"><?= $msg['usage_count'] ?> kullanım</small>
                                    </div>
                                    
                                    <p class="card-text mb-3"><?= htmlspecialchars($msg['message_text']) ?></p>
                                    
                                    <div class="d-flex gap-2">
                                        <button class="btn btn-sm btn-outline-primary" 
                                                data-bs-toggle="modal" data-bs-target="#editMessageModal"
                                                onclick="editMessage(<?= htmlspecialchars(json_encode($msg)) ?>)">
                                            <i class="bi bi-pencil"></i>
                                        </button>
                                        <a href="?tab=messages&delete_message=<?= $msg['id'] ?>" 
                                           class="btn btn-sm btn-outline-danger"
                                           onclick="return confirm('Silmek istiyor musunuz?')">
                                            <i class="bi bi-trash"></i>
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
                
                <?php if ($testOutput): ?>
                <div class="card mb-4">
                    <div class="card-header bg-success text-white">
                        <i class="bi bi-terminal me-2"></i>Test Çıktısı
                    </div>
                    <div class="card-body">
                        <pre class="bg-dark text-white p-3 rounded mb-0" style="max-height: 400px; overflow-y: auto;"><?= htmlspecialchars($testOutput) ?></pre>
                    </div>
                </div>
                <?php endif; ?>
                
                <div class="card">
                    <div class="card-header">
                        <i class="bi bi-list-task me-2"></i>Son Gönderimler
                    </div>
                    <div class="card-body p-0">
                        <?php if (empty($recentLogs)): ?>
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-inbox display-1"></i>
                                <p class="mt-3">Henüz gönderim yok</p>
                            </div>
                        <?php else: ?>
                        <div class="table-responsive">
                            <table class="table table-hover mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th>Tarih</th>
                                        <th>Müşteri</th>
                                        <th>Bot</th>
                                        <th>Online Süresi</th>
                                        <th>Mesaj</th>
                                        <th>Durum</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <?php foreach ($recentLogs as $log): ?>
                                    <tr>
                                        <td><small><?= date('d.m.Y H:i', strtotime($log['created_at'])) ?></small></td>
                                        <td><?= htmlspecialchars($log['customer_name'] ?? 'N/A') ?></td>
                                        <td><?= htmlspecialchars($log['bot_name'] ?? 'N/A') ?></td>
                                        <td><span class="badge bg-info"><?= $log['minutes_online'] ?? 0 ?> dk</span></td>
                                        <td><span class="badge bg-primary"><?= $log['messages_sent'] ?></span></td>
                                        <td>
                                            <?php if ($log['status'] === 'success'): ?>
                                                <span class="badge bg-success">Başarılı</span>
                                            <?php else: ?>
                                                <span class="badge bg-danger"><?= $log['status'] ?></span>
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
                <?php endif; ?>

            </main>
        </div>
    </div>

    <!-- MESAJ EKLE MODAL -->
    <div class="modal fade" id="addMessageModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <form method="POST">
                    <div class="modal-header bg-primary text-white">
                        <h5 class="modal-title"><i class="bi bi-plus-circle me-2"></i>Yeni Mesaj</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">Mesaj *</label>
                            <textarea name="message_text" class="form-control" rows="3" required></textarea>
                        </div>
                        <div class="row">
                            <div class="col-md-6">
                                <label class="form-label">Cinsiyet</label>
                                <select name="gender_target" class="form-select">
                                    <option value="all">Herkese</option>
                                    <option value="male">Erkekler</option>
                                    <option value="female">Kadınlar</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Zaman</label>
                                <select name="setting_id" class="form-select">
                                    <option value="">Tümü</option>
                                    <?php foreach ($settings as $s): ?>
                                        <option value="<?= $s['id'] ?>"><?= $s['minutes_online'] == 0 ? 'Yeni Online' : $s['minutes_online'] . ' Dakika' ?></option>
                                    <?php endforeach; ?>
                                </select>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">İptal</button>
                        <button type="submit" name="add_message" class="btn btn-primary">Ekle</button>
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
                        <h5 class="modal-title"><i class="bi bi-pencil me-2"></i>Düzenle</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">Mesaj *</label>
                            <textarea name="message_text" class="form-control" rows="3" required id="editMsgText"></textarea>
                        </div>
                        <div class="row">
                            <div class="col-md-6">
                                <label class="form-label">Cinsiyet</label>
                                <select name="gender_target" class="form-select" id="editMsgGender">
                                    <option value="all">Herkese</option>
                                    <option value="male">Erkekler</option>
                                    <option value="female">Kadınlar</option>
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
                        <button type="submit" name="edit_message" class="btn btn-warning">Güncelle</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function editMessage(msg) {
            document.getElementById('editMsgId').value = msg.id;
            document.getElementById('editMsgText').value = msg.message_text;
            document.getElementById('editMsgGender').value = msg.gender_target;
            document.getElementById('editMsgActive').checked = msg.is_active == 1;
        }
    </script>
</body>

</html>
