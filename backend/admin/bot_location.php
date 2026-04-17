<?php
/**
 * DatingTP - Lokasyon Bazlı Bot Seçimi (Admin)
 * Müşteriye en yakın botları listeler ve işlem yapma imkanı sağlar
 */
require_once 'auth_check.php';

$message = '';
$error = '';

// Seçili müşteri
$customerId = $_GET['customer_id'] ?? null;
$customerInfo = null;
$nearbyBots = [];

if ($customerId) {
    // Müşteri bilgisini al
    $customerInfo = $db->query("
        SELECT u.*, up.*, c.name as city_name, c.latitude as city_lat, c.longitude as city_lng,
               d.name as district_name
        FROM users u
        LEFT JOIN user_profiles up ON up.user_id = u.id
        LEFT JOIN cities c ON c.id = u.city_id
        LEFT JOIN districts d ON d.id = u.district_id
        WHERE u.id = ? AND u.type = 'customer'
    ", [$customerId])->fetch();

    if ($customerInfo && $customerInfo['city_lat'] && $customerInfo['city_lng']) {
        // Yakındaki botları getir (haversine distance ile)
        $nearbyBots = $db->query("
            SELECT 
                u.id, u.nickname, u.is_online, u.age,
                up.profile_photo, up.biography,
                c.name as city_name, c.latitude as bot_lat, c.longitude as bot_lng,
                d.name as district_name,
                ROUND(
                    haversine_distance(?, ?, c.latitude, c.longitude), 
                    1
                ) as distance_km,
                (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'video_call') as video_count,
                (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'audio_call') as audio_count,
                (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type IN ('video_message', 'audio_message', 'photo_message')) as message_media_count
            FROM users u
            LEFT JOIN user_profiles up ON up.user_id = u.id
            LEFT JOIN cities c ON c.id = u.city_id
            LEFT JOIN districts d ON d.id = u.district_id
            WHERE u.type = 'bot' 
            AND u.deleted_at IS NULL 
            AND c.latitude IS NOT NULL
            ORDER BY distance_km ASC
            LIMIT 50
        ", [$customerInfo['city_lat'], $customerInfo['city_lng']])->fetchAll();
    }
}

// Bot üzerinden işlem yap
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = $_POST['action'];
    $botId = (int) $_POST['bot_id'];
    $targetCustomerId = (int) $_POST['customer_id'];

    // Bot bilgisi
    $bot = $db->query("SELECT * FROM users WHERE id = ? AND type = 'bot'", [$botId])->fetch();
    $customer = $db->query("SELECT * FROM users WHERE id = ? AND type = 'customer'", [$targetCustomerId])->fetch();

    if ($bot && $customer) {
        switch ($action) {
            case 'send_message':
                $content = trim($_POST['message_content'] ?? '');
                if (!empty($content)) {
                    // Sohbet var mı kontrol et
                    $conv = $db->query("
                        SELECT id FROM conversations 
                        WHERE (user1_id = ? AND user2_id = ?) OR (user1_id = ? AND user2_id = ?)
                    ", [$botId, $targetCustomerId, $targetCustomerId, $botId])->fetch();

                    if (!$conv) {
                        $db->query(
                            "INSERT INTO conversations (user1_id, user2_id, created_at) VALUES (?, ?, NOW())",
                            [$botId, $targetCustomerId]
                        );
                        $convId = $db->lastInsertId();
                    } else {
                        $convId = $conv['id'];
                    }

                    // Mesaj gönder
                    $db->query("
                        INSERT INTO messages (conversation_id, sender_id, receiver_id, message_type, content, sent_by_admin_id, created_at)
                        VALUES (?, ?, ?, 'text', ?, ?, NOW())
                    ", [$convId, $botId, $targetCustomerId, $content, $adminId]);

                    // Conversation güncelle + unread count artır
                    $convRow = $db->query("SELECT user1_id, user2_id FROM conversations WHERE id = ?", [$convId])->fetch();
                    $unreadF = ($targetCustomerId == $convRow['user1_id']) ? 'user1_unread_count' : 'user2_unread_count';
                    $db->query(
                        "UPDATE conversations SET last_message_at = NOW(), last_message_preview = ?, {$unreadF} = {$unreadF} + 1 WHERE id = ?",
                        [substr($content, 0, 100), $convId]
                    );

                    // Push notification gönder
                    try {
                        require_once __DIR__ . '/../Services/NotificationService.php';
                        \App\Services\NotificationService::sendMessageNotification(
                            $targetCustomerId, $botId, $bot['nickname'], substr($content, 0, 100), $convId
                        );
                    } catch (\Exception $e) {
                        error_log("bot_location notification error: " . $e->getMessage());
                    }

                    $message = "Mesaj gönderildi: " . htmlspecialchars($bot['nickname']);
                }
                break;

            case 'send_like':
                $db->query("
                    INSERT INTO user_swipes (user_id, target_id, swipe_type, created_at)
                    VALUES (?, ?, 'like', NOW())
                    ON DUPLICATE KEY UPDATE swipe_type = 'like'
                ", [$botId, $targetCustomerId]);

                // Push notification gönder
                try {
                    require_once __DIR__ . '/../Services/NotificationService.php';
                    \App\Services\NotificationService::sendLikeNotification(
                        $targetCustomerId, $botId, $bot['nickname'], 'like'
                    );
                } catch (\Exception $e) {
                    error_log("bot_location like notification error: " . $e->getMessage());
                }

                $message = "Like gönderildi: " . htmlspecialchars($bot['nickname']);
                break;

            case 'send_super_like':
                $db->query("
                    INSERT INTO user_swipes (user_id, target_id, swipe_type, created_at)
                    VALUES (?, ?, 'super_like', NOW())
                    ON DUPLICATE KEY UPDATE swipe_type = 'super_like'
                ", [$botId, $targetCustomerId]);

                // Push notification gönder
                try {
                    require_once __DIR__ . '/../Services/NotificationService.php';
                    \App\Services\NotificationService::sendLikeNotification(
                        $targetCustomerId, $botId, $bot['nickname'], 'super_like'
                    );
                } catch (\Exception $e) {
                    error_log("bot_location super_like notification error: " . $e->getMessage());
                }

                $message = "Super Like gönderildi: " . htmlspecialchars($bot['nickname']);
                break;

            case 'send_gift':
                $giftId = (int) $_POST['gift_id'];
                $gift = $db->query("SELECT * FROM gifts WHERE id = ?", [$giftId])->fetch();
                if ($gift) {
                    $db->query("
                        INSERT INTO gift_transactions (sender_id, receiver_id, gift_id, created_at)
                        VALUES (?, ?, ?, NOW())
                    ", [$botId, $targetCustomerId, $giftId]);

                    // Push notification gönder
                    try {
                        require_once __DIR__ . '/../Services/NotificationService.php';
                        \App\Services\NotificationService::sendGiftNotification(
                            $targetCustomerId, $botId, $bot['nickname'], $gift['name']
                        );
                    } catch (\Exception $e) {
                        error_log("bot_location gift notification error: " . $e->getMessage());
                    }

                    $message = "Hediye gönderildi: " . htmlspecialchars($gift['name']);
                }
                break;

            case 'bulk_like':
                // Toplu like/super_like gönder
                $maxKm = (int) ($_POST['max_km'] ?? 25);
                $likeType = $_POST['like_type'] === 'super_like' ? 'super_like' : 'like';
                $maxCount = min(25, max(1, (int) ($_POST['max_count'] ?? 5)));

                // Müşteri koordinatlarını al
                $custInfo = $db->query("
                    SELECT c.latitude, c.longitude FROM users u
                    JOIN cities c ON c.id = u.city_id
                    WHERE u.id = ?
                ", [$targetCustomerId])->fetch();

                if ($custInfo && $custInfo['latitude'] && $custInfo['longitude']) {
                    // KM içindeki botları al (daha önce like atmamış olanlar)
                    $botsToLike = $db->query("
                        SELECT u.id, u.nickname,
                               ROUND(haversine_distance(?, ?, c.latitude, c.longitude), 1) as distance_km
                        FROM users u
                        JOIN cities c ON c.id = u.city_id
                        WHERE u.type = 'bot' 
                        AND u.deleted_at IS NULL
                        AND c.latitude IS NOT NULL
                        AND haversine_distance(?, ?, c.latitude, c.longitude) <= ?
                        AND u.id NOT IN (
                            SELECT user_id FROM user_swipes WHERE target_id = ?
                        )
                        ORDER BY distance_km ASC
                        LIMIT ?
                    ", [
                        $custInfo['latitude'],
                        $custInfo['longitude'],
                        $custInfo['latitude'],
                        $custInfo['longitude'],
                        $maxKm,
                        $targetCustomerId,
                        $maxCount
                    ])->fetchAll();

                    $sentCount = 0;
                    require_once __DIR__ . '/../Services/NotificationService.php';
                    foreach ($botsToLike as $b) {
                        $db->query("
                            INSERT INTO user_swipes (user_id, target_id, swipe_type, created_at)
                            VALUES (?, ?, ?, NOW())
                            ON DUPLICATE KEY UPDATE swipe_type = ?
                        ", [$b['id'], $targetCustomerId, $likeType, $likeType]);

                        // Her bot için push notification gönder
                        try {
                            \App\Services\NotificationService::sendLikeNotification(
                                $targetCustomerId, $b['id'], $b['nickname'], $likeType
                            );
                        } catch (\Exception $e) {
                            error_log("bot_location bulk_like notification error for bot {$b['id']}: " . $e->getMessage());
                        }

                        $sentCount++;
                    }

                    $typeLabel = $likeType === 'super_like' ? 'Super Like' : 'Like';
                    $message = "$sentCount bottan $typeLabel gönderildi ({$maxKm} km içinde)";
                } else {
                    $error = "Müşteri koordinatı bulunamadı";
                }
                break;
        }
    }
}

// Müşteri listesi (arama için)
$customers = $db->query("
    SELECT u.id, u.nickname, u.email, c.name as city_name
    FROM users u
    LEFT JOIN cities c ON c.id = u.city_id
    WHERE u.type = 'customer' AND u.deleted_at IS NULL
    ORDER BY u.created_at DESC
    LIMIT 100
")->fetchAll();

// Hediyeler (modal için)
$gifts = $db->query("SELECT * FROM gifts WHERE is_active = 1 ORDER BY credit_cost ASC")->fetchAll();
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lokasyon Bazlı Bot - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <style>
        .bot-card {
            transition: transform 0.2s;
        }

        .bot-card:hover {
            transform: translateY(-5px);
        }

        .distance-badge {
            position: absolute;
            top: 10px;
            right: 10px;
            background: rgba(0, 0, 0, 0.7);
            color: white;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 0.8rem;
        }

        .bot-avatar {
            width: 80px;
            height: 80px;
            object-fit: cover;
            border-radius: 50%;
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
                        <?= $message ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <?php if ($error): ?>
                    <div class="alert alert-danger alert-dismissible fade show">
                        <?= $error ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <h1 class="h2 mb-4"><i class="bi bi-geo-alt me-2"></i>Lokasyon Bazlı Bot Seçimi</h1>

                <!-- Müşteri Seçimi -->
                <div class="card mb-4">
                    <div class="card-header">
                        <i class="bi bi-person-check me-2"></i>Müşteri Seç
                    </div>
                    <div class="card-body">
                        <form method="GET" class="row g-3">
                            <div class="col-md-8">
                                <select name="customer_id" class="form-select" onchange="this.form.submit()">
                                    <option value="">-- Müşteri Seçin --</option>
                                    <?php foreach ($customers as $c): ?>
                                        <option value="<?= $c['id'] ?>" <?= $customerId == $c['id'] ? 'selected' : '' ?>>
                                            <?= htmlspecialchars($c['nickname']) ?> - <?= htmlspecialchars($c['email']) ?>
                                            <?= $c['city_name'] ? "({$c['city_name']})" : '' ?>
                                        </option>
                                    <?php endforeach; ?>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <button type="submit" class="btn btn-primary w-100">
                                    <i class="bi bi-search me-1"></i> Yakın Botları Göster
                                </button>
                            </div>
                        </form>
                    </div>
                </div>

                <?php if ($customerInfo): ?>
                    <!-- Müşteri Bilgisi -->
                    <div class="alert alert-info">
                        <strong><i class="bi bi-person me-2"></i><?= htmlspecialchars($customerInfo['nickname']) ?></strong>
                        - <?= htmlspecialchars($customerInfo['city_name'] ?? 'Şehir yok') ?>
                        <?= $customerInfo['district_name'] ? ', ' . htmlspecialchars($customerInfo['district_name']) : '' ?>
                        <span class="badge bg-primary ms-2"><?= count($nearbyBots) ?> yakın bot</span>
                    </div>

                    <!-- KM Filtreli Toplu Like/Super Like -->
                    <div class="card mb-4 border-warning">
                        <div class="card-header bg-warning text-dark">
                            <i class="bi bi-heart-fill me-2"></i>Toplu Like/Super Like Gönder (KM Filtreli)
                        </div>
                        <div class="card-body">
                            <form method="POST" class="row g-3">
                                <input type="hidden" name="action" value="bulk_like">
                                <input type="hidden" name="customer_id" value="<?= $customerId ?>">

                                <div class="col-md-3">
                                    <label class="form-label">Maksimum Mesafe</label>
                                    <select name="max_km" class="form-select">
                                        <option value="5">5 km</option>
                                        <option value="10">10 km</option>
                                        <option value="25" selected>25 km</option>
                                        <option value="50">50 km</option>
                                        <option value="100">100 km</option>
                                        <option value="250">250 km</option>
                                        <option value="500">500 km</option>
                                        <option value="9999">Tüm Botlar</option>
                                    </select>
                                </div>

                                <div class="col-md-3">
                                    <label class="form-label">Gönderim Tipi</label>
                                    <select name="like_type" class="form-select">
                                        <option value="like">❤️ Like</option>
                                        <option value="super_like">⭐ Super Like</option>
                                    </select>
                                </div>

                                <div class="col-md-3">
                                    <label class="form-label">Maksimum Bot Sayısı</label>
                                    <select name="max_count" class="form-select">
                                        <option value="1">1 bot</option>
                                        <option value="3">3 bot</option>
                                        <option value="5" selected>5 bot</option>
                                        <option value="10">10 bot</option>
                                        <option value="25">25 bot</option>
                                    </select>
                                </div>

                                <div class="col-md-3 d-flex align-items-end">
                                    <button type="submit" class="btn btn-warning w-100"
                                        onclick="return confirm('Seçilen botlardan toplu like/super_like gönderilecek. Onaylıyor musunuz?')">
                                        <i class="bi bi-send-fill me-1"></i> Gönder
                                    </button>
                                </div>
                            </form>

                            <?php
                            // Bu km içindeki bot sayısını göster
                            $kmCounts = [5 => 0, 10 => 0, 25 => 0, 50 => 0, 100 => 0];
                            foreach ($nearbyBots as $b) {
                                foreach ($kmCounts as $km => &$cnt) {
                                    if ($b['distance_km'] <= $km)
                                        $cnt++;
                                }
                            }
                            ?>
                            <div class="mt-3">
                                <small class="text-muted">
                                    Yakındaki botlar:
                                    <?php foreach ($kmCounts as $km => $cnt): ?>
                                        <span class="badge bg-secondary"><?= $km ?> km: <?= $cnt ?></span>
                                    <?php endforeach; ?>
                                    <span class="badge bg-primary">Toplam: <?= count($nearbyBots) ?></span>
                                </small>
                            </div>
                        </div>
                    </div>

                    <?php if (empty($nearbyBots)): ?>
                        <div class="alert alert-warning">
                            <i class="bi bi-exclamation-triangle me-2"></i>
                            Müşterinin şehrinde koordinat bilgisi yok veya yakında bot bulunamadı.
                        </div>
                    <?php else: ?>
                        <!-- Yakın Botlar -->
                        <div class="row">
                            <?php foreach ($nearbyBots as $bot): ?>
                                <div class="col-md-4 col-lg-3 mb-4">
                                    <div class="card bot-card h-100 position-relative">
                                        <span class="distance-badge">
                                            <i class="bi bi-geo-alt"></i>
                                            <?php
                                            if ($bot['distance_km'] < 1) {
                                                echo round($bot['distance_km'] * 1000) . ' m';
                                            } else {
                                                echo $bot['distance_km'] . ' km';
                                            }
                                            ?>
                                        </span>
                                        <div class="card-body text-center">
                                            <img src="<?= $bot['profile_photo'] ? '../uploads/' . $bot['profile_photo'] : 'https://via.placeholder.com/80' ?>"
                                                class="bot-avatar mb-3">
                                            <h5 class="card-title mb-1">
                                                <?= htmlspecialchars($bot['nickname']) ?>
                                                <?php if ($bot['is_online']): ?>
                                                    <span class="badge bg-success">Online</span>
                                                <?php endif; ?>
                                            </h5>
                                            <p class="text-muted small mb-2">
                                                <?= htmlspecialchars($bot['city_name']) ?>
                                                <?= $bot['district_name'] ? ', ' . htmlspecialchars($bot['district_name']) : '' ?>
                                            </p>
                                            <?php if ($bot['age']): ?>
                                                <p class="mb-2"><?= $bot['age'] ?> yaş</p>
                                            <?php endif; ?>

                                            <!-- Medya Bilgisi -->
                                            <div class="d-flex justify-content-center gap-2 mb-3">
                                                <span class="badge bg-primary" title="Video Arama">
                                                    🎥 <?= $bot['video_count'] ?>
                                                </span>
                                                <span class="badge bg-success" title="Sesli Arama">
                                                    🎤 <?= $bot['audio_count'] ?>
                                                </span>
                                                <span class="badge bg-info" title="Mesaj Medya">
                                                    💬 <?= $bot['message_media_count'] ?>
                                                </span>
                                            </div>

                                            <!-- İşlem Butonları -->
                                            <div class="btn-group-vertical w-100">
                                                <button type="button" class="btn btn-outline-primary btn-sm" data-bs-toggle="modal"
                                                    data-bs-target="#messageModal"
                                                    onclick="setBot(<?= $bot['id'] ?>, '<?= htmlspecialchars($bot['nickname']) ?>')">
                                                    <i class="bi bi-chat"></i> Mesaj
                                                </button>
                                                <form method="POST" class="d-inline">
                                                    <input type="hidden" name="bot_id" value="<?= $bot['id'] ?>">
                                                    <input type="hidden" name="customer_id" value="<?= $customerId ?>">
                                                    <button type="submit" name="action" value="send_like"
                                                        class="btn btn-outline-danger btn-sm w-100">
                                                        <i class="bi bi-heart"></i> Like
                                                    </button>
                                                </form>
                                                <form method="POST" class="d-inline">
                                                    <input type="hidden" name="bot_id" value="<?= $bot['id'] ?>">
                                                    <input type="hidden" name="customer_id" value="<?= $customerId ?>">
                                                    <button type="submit" name="action" value="send_super_like"
                                                        class="btn btn-outline-warning btn-sm w-100">
                                                        <i class="bi bi-star"></i> Super Like
                                                    </button>
                                                </form>
                                                <button type="button" class="btn btn-outline-success btn-sm" data-bs-toggle="modal"
                                                    data-bs-target="#giftModal"
                                                    onclick="setBot(<?= $bot['id'] ?>, '<?= htmlspecialchars($bot['nickname']) ?>')">
                                                    <i class="bi bi-gift"></i> Hediye
                                                </button>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            <?php endforeach; ?>
                        </div>
                    <?php endif; ?>
                <?php else: ?>
                    <div class="card">
                        <div class="card-body text-center py-5">
                            <i class="bi bi-geo-alt display-1 text-muted"></i>
                            <h4 class="mt-3">Müşteri Seçin</h4>
                            <p class="text-muted">Üst taraftan bir müşteri seçerek ona yakın botları görüntüleyin.</p>
                        </div>
                    </div>
                <?php endif; ?>
            </main>
        </div>
    </div>

    <!-- Mesaj Modal -->
    <div class="modal fade" id="messageModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <form method="POST">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="bi bi-chat me-2"></i>Mesaj Gönder</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" name="action" value="send_message">
                        <input type="hidden" name="bot_id" id="messageBotId">
                        <input type="hidden" name="customer_id" value="<?= $customerId ?>">
                        <p>Bot: <strong id="messageBotName"></strong></p>
                        <div class="mb-3">
                            <label class="form-label">Mesaj</label>
                            <textarea name="message_content" class="form-control" rows="4" required minlength="20"
                                placeholder="En az 20 karakter..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">İptal</button>
                        <button type="submit" class="btn btn-primary">
                            <i class="bi bi-send"></i> Gönder
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Hediye Modal -->
    <div class="modal fade" id="giftModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <form method="POST">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="bi bi-gift me-2"></i>Hediye Gönder</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" name="action" value="send_gift">
                        <input type="hidden" name="bot_id" id="giftBotId">
                        <input type="hidden" name="customer_id" value="<?= $customerId ?>">
                        <p>Bot: <strong id="giftBotName"></strong></p>
                        <div class="row">
                            <?php foreach ($gifts as $gift): ?>
                                <div class="col-md-3 mb-3">
                                    <div class="card text-center">
                                        <div class="card-body">
                                            <img src="../uploads/<?= $gift['icon_path'] ?>"
                                                style="width:60px;height:60px;object-fit:contain;">
                                            <p class="mb-1 mt-2"><?= htmlspecialchars($gift['name']) ?></p>
                                            <small class="text-muted"><?= $gift['credit_cost'] ?> kredi</small>
                                            <div class="mt-2">
                                                <button type="submit" name="gift_id" value="<?= $gift['id'] ?>"
                                                    class="btn btn-sm btn-outline-success">
                                                    Gönder
                                                </button>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            <?php endforeach; ?>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function setBot(botId, botName) {
            document.getElementById('messageBotId').value = botId;
            document.getElementById('messageBotName').textContent = botName;
            document.getElementById('giftBotId').value = botId;
            document.getElementById('giftBotName').textContent = botName;
        }
    </script>
</body>

</html>