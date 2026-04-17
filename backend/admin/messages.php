<?php
/**
 * DatingTP - Admin Mesaj Yönetimi
 * Mesaj atama sistemi: Her mesaj tek bir admin'e atanır
 * + Admin online durumu, minimum karakter limiti, müşteri notları, medya gönderimi
 */
require_once 'auth_check.php';
require_once __DIR__ . '/../vendor/autoload.php';

use App\Services\TranslationHelper;

$action = $_GET['action'] ?? 'list';
$conversationId = $_GET['conversation_id'] ?? null;
$message = '';
$error = '';

// Admin online durumu al/oluştur
$adminOnline = $db->query("SELECT * FROM admin_online_status WHERE admin_id = ?", [$adminId])->fetch();
if (!$adminOnline) {
    $db->query("INSERT INTO admin_online_status (admin_id, is_accepting_messages) VALUES (?, 0)", [$adminId]);
    $adminOnline = ['is_accepting_messages' => 0];
}

// Minimum mesaj uzunluğu
try {
    $minMessageLength = $db->query("SELECT setting_value FROM settings WHERE setting_key = 'admin_min_message_length'")->fetch()['setting_value'] ?? 20;
} catch (Exception $e) {
    $minMessageLength = 20;
}

// Medya kilit fiyatı (varsayılan 5 kredi)
try {
    $mediaUnlockPrice = (int) ($db->query("SELECT credit_amount FROM credit_prices WHERE action_key = 'unlock_message' AND is_active = 1")->fetch()['credit_amount'] ?? 5);
} catch (Exception $e) {
    $mediaUnlockPrice = 5;
}

// Online durumu değiştir
if (isset($_GET['toggle_online'])) {
    $newStatus = $adminOnline['is_accepting_messages'] ? 0 : 1;
    $db->query(
        "UPDATE admin_online_status SET is_accepting_messages = ?, last_activity_at = NOW(), session_started_at = IF(? = 1, NOW(), NULL) WHERE admin_id = ?",
        [$newStatus, $newStatus, $adminId]
    );
    header('Location: messages.php');
    exit;
}

// Müşteri notu ekle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_note'])) {
    $customerId = (int) $_POST['customer_id'];
    $noteText = trim($_POST['note_text']);
    $isImportant = isset($_POST['is_important']) ? 1 : 0;

    if (!empty($noteText)) {
        $db->query(
            "INSERT INTO customer_notes (customer_id, admin_id, note, is_important) VALUES (?, ?, ?, ?)",
            [$customerId, $adminId, $noteText, $isImportant]
        );
        $message = 'Not eklendi';
    }
}

// Mesaj gönderme
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['send_message'])) {
    $convId = (int) $_POST['conversation_id'];
    $botId = (int) $_POST['bot_id'];
    $customerId = (int) $_POST['customer_id'];
    $content = trim($_POST['content']);
    $messageType = $_POST['message_type'] ?? 'text';
    $isLocked = isset($_POST['is_locked']) ? 1 : 0;
    $unlockPrice = isset($_POST['unlock_price']) ? (int) $_POST['unlock_price'] : 5;

    // Minimum karakter kontrolü (sadece text için)
    if ($messageType === 'text' && strlen($content) < $minMessageLength) {
        $error = "Mesaj en az $minMessageLength karakter olmalıdır.";
    } else {
        // Medya mesajı mı?
        if ($messageType !== 'text' && isset($_FILES['media_file']) && $_FILES['media_file']['error'] === UPLOAD_ERR_OK) {
            $uploadDir = '../uploads/messages/';
            if (!is_dir($uploadDir))
                mkdir($uploadDir, 0755, true);

            $ext = pathinfo($_FILES['media_file']['name'], PATHINFO_EXTENSION);
            $fileName = uniqid() . '.' . strtolower($ext);
            move_uploaded_file($_FILES['media_file']['tmp_name'], $uploadDir . $fileName);
            $content = 'messages/' . $fileName;
        }

        if (!empty($content)) {
            // Mesaj oluştur
            $db->query("
                INSERT INTO messages (conversation_id, sender_id, receiver_id, message_type, content, sent_by_admin_id, is_locked, unlock_price, created_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())
            ", [$convId, $botId, $customerId, $messageType, $content, $adminId, $isLocked, $isLocked ? $unlockPrice : 0]);

            $newMsgId = (int) $db->lastInsertId();

            // Müşterinin dilini al, Türkçe değilse mesajı o dile çevir
            if ($messageType === 'text' && $newMsgId > 0) {
                try {
                    $custLang = $db->query("SELECT language_code FROM users WHERE id = ?", [$customerId])->fetch();
                    $langCode = $custLang['language_code'] ?? 'tr';
                    if ($langCode !== 'tr') {
                        TranslationHelper::translate($content, $langCode, $newMsgId);
                    }
                } catch (\Exception $e) {
                    // Çeviri hatası mesaj gönderimini engellemez
                }
            }

            // Sohbet güncelle + müşterinin okunmamış sayısını artır
            $convInfo = $db->query("SELECT user1_id, user2_id FROM conversations WHERE id = ?", [$convId])->fetch();
            $unreadField = ($customerId == $convInfo['user1_id']) ? 'user1_unread_count' : 'user2_unread_count';
            $db->query("
                UPDATE conversations
                SET last_message_at = NOW(), last_message_preview = ?, {$unreadField} = {$unreadField} + 1
                WHERE id = ?
            ", [$messageType === 'text' ? substr($content, 0, 100) : "[$messageType]", $convId]);

            // Admin aktivite güncelle
            $db->query("UPDATE admin_online_status SET last_activity_at = NOW() WHERE admin_id = ?", [$adminId]);

            // Push Notification gönder
            try {
                require_once __DIR__ . '/../vendor/autoload.php';
                require_once __DIR__ . '/../Services/NotificationService.php';

                // Bot bilgilerini al
                $botInfo = $db->query("SELECT nickname FROM users WHERE id = ?", [$botId])->fetch();
                $botName = $botInfo['nickname'] ?? 'Birisi';

                // Mesaj türüne göre bildirim içeriği
                $notifTitle = $botName;
                switch ($messageType) {
                    case 'photo':
                        $notifBody = '📷 Fotoğraf gönderdi';
                        break;
                    case 'audio':
                        $notifBody = '🎤 Sesli mesaj gönderdi';
                        break;
                    case 'video':
                        $notifBody = '🎥 Video gönderdi';
                        break;
                    case 'gift':
                        $notifBody = '🎁 Hediye gönderdi';
                        break;
                    case 'gift':
                        $notifBody = '🎁 Hediye gönderdi';
                        break;
                    default:
                        // Kilitli mesaj bildirimi farklı olsun
                        if ($isLocked) {
                            $notifBody = $messageType == 'photo'
                                ? '🔒 Kilitli bir fotoğraf gönderdi'
                                : ($messageType == 'video' ? '🔒 Kilitli bir video gönderdi' : '🔒 Kilitli bir ses mesajı gönderdi');
                        } else {
                            $notifBody = substr($content, 0, 100);
                        }
                }

                \App\Services\NotificationService::sendMessageNotification(
                    $customerId,
                    $botId,
                    $botName,
                    $notifBody,
                    $convId
                );
            } catch (Exception $e) {
                // Bildirim hatası sessizce logla
                error_log("Push notification error: " . $e->getMessage());
            }

            header("Location: messages.php?action=chat&conversation_id=$convId");
            exit;
        }
    }
}

// Bot medya dosyasından mesaj gönder (fotoğraf/video/ses)
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['send_bot_media'])) {
    $convId = (int) $_POST['conversation_id'];
    $botId = (int) $_POST['bot_id'];
    $customerId = (int) $_POST['customer_id'];
    $content = $_POST['content']; // bot_media file_path
    $messageType = $_POST['message_type'] ?? 'photo';

    // Medya mesajları her zaman kilitli gönderilir
    $isLocked = 1;
    $unlockPrice = $mediaUnlockPrice;

    if (!empty($content) && $convId > 0) {
        // Mesaj oluştur (bot_media path'ini direkt kullan)
        $db->query("
            INSERT INTO messages (conversation_id, sender_id, receiver_id, message_type, content, sent_by_admin_id, is_locked, unlock_price, created_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())
        ", [$convId, $botId, $customerId, $messageType, $content, $adminId, $isLocked, $unlockPrice]);

        // Sohbet güncelle + müşterinin okunmamış sayısını artır
        $typeLabel = ['photo' => '📷 Fotoğraf', 'video' => '🎥 Video', 'audio' => '🎤 Ses'][$messageType] ?? $messageType;
        $convInfo2 = $db->query("SELECT user1_id, user2_id FROM conversations WHERE id = ?", [$convId])->fetch();
        $unreadField2 = ($customerId == $convInfo2['user1_id']) ? 'user1_unread_count' : 'user2_unread_count';
        $db->query("UPDATE conversations SET last_message_at = NOW(), last_message_preview = ?, {$unreadField2} = {$unreadField2} + 1 WHERE id = ?", [$typeLabel, $convId]);

        // Push Notification
        try {
            require_once __DIR__ . '/../vendor/autoload.php';
            require_once __DIR__ . '/../Services/NotificationService.php';
            $botInfo2 = $db->query("SELECT nickname FROM users WHERE id = ?", [$botId])->fetch();
            \App\Services\NotificationService::sendMessageNotification(
                $customerId, $botId, $botInfo2['nickname'] ?? 'Birisi', $typeLabel, $convId
            );
        } catch (Exception $e) {
            error_log("Push notification error: " . $e->getMessage());
        }

        header("Location: messages.php?action=chat&conversation_id=$convId");
        exit;
    }
}

// Hediye gönderme
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['send_gift'])) {
    $convId = (int) $_POST['conversation_id'];
    $botId = (int) $_POST['bot_id'];
    $customerId = (int) $_POST['customer_id'];
    $giftId = (int) $_POST['gift_id'];

    $gift = $db->query("SELECT * FROM gifts WHERE id = ?", [$giftId])->fetch();
    if ($gift) {
        // Hediye işlemi kaydet
        $db->query("
            INSERT INTO gift_transactions (sender_id, receiver_id, gift_id, created_at)
            VALUES (?, ?, ?, NOW())
        ", [$botId, $customerId, $giftId]);

        // Mesaj olarak da ekle
        $db->query("
            INSERT INTO messages (conversation_id, sender_id, receiver_id, message_type, content, sent_by_admin_id, created_at)
            VALUES (?, ?, ?, 'gift', ?, ?, NOW())
        ", [$convId, $botId, $customerId, json_encode(['gift_id' => $giftId, 'gift_name' => $gift['name']]), $adminId]);

        // Sohbet güncelle + müşterinin okunmamış sayısını artır
        $convInfo3 = $db->query("SELECT user1_id, user2_id FROM conversations WHERE id = ?", [$convId])->fetch();
        $unreadField3 = ($customerId == $convInfo3['user1_id']) ? 'user1_unread_count' : 'user2_unread_count';
        $db->query("
            UPDATE conversations
            SET last_message_at = NOW(), last_message_preview = ?, {$unreadField3} = {$unreadField3} + 1
            WHERE id = ?
        ", ["🎁 " . $gift['name'], $convId]);

        $message = 'Hediye gönderildi: ' . $gift['name'];
        header("Location: messages.php?action=chat&conversation_id=$convId&gift_sent=1");
        exit;
    }
}

// Like gönder (bot -> müşteri)
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['send_like'])) {
    $botId = (int) $_POST['bot_id'];
    $customerId = (int) $_POST['customer_id'];
    $convId = (int) $_POST['conversation_id'];

    $db->query("
        INSERT INTO user_swipes (user_id, target_id, swipe_type, created_at)
        VALUES (?, ?, 'like', NOW())
        ON DUPLICATE KEY UPDATE swipe_type = 'like'
    ", [$botId, $customerId]);

    header("Location: messages.php?action=chat&conversation_id=$convId&like_sent=1");
    exit;
}

// Super Like gönder (bot -> müşteri)
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['send_super_like'])) {
    $botId = (int) $_POST['bot_id'];
    $customerId = (int) $_POST['customer_id'];
    $convId = (int) $_POST['conversation_id'];

    $db->query("
        INSERT INTO user_swipes (user_id, target_id, swipe_type, created_at)
        VALUES (?, ?, 'super_like', NOW())
        ON DUPLICATE KEY UPDATE swipe_type = 'super_like'
    ", [$botId, $customerId]);

    header("Location: messages.php?action=chat&conversation_id=$convId&superlike_sent=1");
    exit;
}

// Hediyeler listesi
$gifts = $db->query("SELECT * FROM gifts WHERE is_active = 1 ORDER BY credit_cost ASC")->fetchAll();
// Müşteriyi üstlen - o müşterinin TÜM konuşmalarındaki okunmamış mesajları al
if (isset($_GET['assign']) && $_GET['assign']) {
    $customerId = (int) $_GET['assign'];

    // Bu müşterinin gönderdiği tüm okunmamış mesajları okundu yap
    $db->query("
        UPDATE messages
        SET is_read = 1, read_at = NOW()
        WHERE sender_id = ? AND is_read = 0
    ", [$customerId]);

    // En son konuşmayı bul ve oraya yönlendir
    $latestConv = $db->query("
        SELECT c.id FROM conversations c
        WHERE c.user1_id = ? OR c.user2_id = ?
        ORDER BY c.last_message_at DESC
        LIMIT 1
    ", [$customerId, $customerId])->fetch();

    if ($latestConv) {
        header("Location: messages.php?action=chat&conversation_id=" . $latestConv['id']);
    } else {
        header("Location: messages.php");
    }
    exit;
}

// Bekleyen sohbetler - müşteriye göre gruplanmış (aynı müşteri bir kez görünür)
// "Mesaj Al" kapalıyken bekleyen liste boş
if ($adminOnline['is_accepting_messages']) {
    $pendingChats = $db->query("
        SELECT
            customer.id as customer_id,
            customer.nickname as customer_nickname,
            up.profile_photo as customer_photo,
            pending.unread_count,
            pending.last_message_at,
            pending.last_message_preview
        FROM (
            SELECT
                m.sender_id as customer_id,
                COUNT(*) as unread_count,
                MAX(m.created_at) as last_message_at,
                (SELECT m2.content FROM messages m2 WHERE m2.sender_id = m.sender_id AND m2.is_read = 0 ORDER BY m2.created_at DESC LIMIT 1) as last_message_preview
            FROM messages m
            JOIN users u ON u.id = m.sender_id AND u.type = 'customer'
            WHERE m.is_read = 0
            GROUP BY m.sender_id
        ) pending
        JOIN users customer ON customer.id = pending.customer_id
        LEFT JOIN user_profiles up ON up.user_id = customer.id
        ORDER BY pending.last_message_at DESC
    ")->fetchAll();
} else {
    $pendingChats = [];
}

// Benim sohbetlerim (tüm konuşmalar) - bot + admin/superadmin (support)
$myChats = $db->query("
    SELECT DISTINCT
        c.id as conversation_id,
        c.last_message_at,
        c.last_message_preview,
        customer.id as customer_id,
        customer.nickname as customer_nickname,
        up.profile_photo as customer_photo,
        bot.id as bot_id,
        bot.nickname as bot_nickname,
        bot.type as bot_type,
        (SELECT COUNT(*) FROM messages WHERE conversation_id = c.id AND is_read = 0 AND receiver_id = bot.id) as unread_count
    FROM conversations c
    JOIN users customer ON customer.id = IF(
        (SELECT type FROM users WHERE id = c.user1_id) = 'customer', c.user1_id, c.user2_id
    )
    JOIN users bot ON bot.id = IF(
        (SELECT type FROM users WHERE id = c.user1_id) IN ('bot', 'admin', 'superadmin'), c.user1_id, c.user2_id
    )
    LEFT JOIN user_profiles up ON up.user_id = customer.id
    ORDER BY c.last_message_at DESC
")->fetchAll();

// Tüm sohbetler (history için) - bot + admin/superadmin (support)
$allChats = $db->query("
    SELECT 
        c.id as conversation_id,
        c.last_message_at,
        c.last_message_preview,
        c.created_at,
        customer.id as customer_id,
        customer.nickname as customer_nickname,
        up.profile_photo as customer_photo,
        bot.id as bot_id,
        bot.nickname as bot_nickname,
        bot.type as bot_type,
        (SELECT COUNT(*) FROM messages WHERE conversation_id = c.id) as message_count
    FROM conversations c
    JOIN users customer ON customer.id = IF(
        (SELECT type FROM users WHERE id = c.user1_id) = 'customer', c.user1_id, c.user2_id
    )
    JOIN users bot ON bot.id = IF(
        (SELECT type FROM users WHERE id = c.user1_id) IN ('bot', 'admin', 'superadmin'), c.user1_id, c.user2_id
    )
    LEFT JOIN user_profiles up ON up.user_id = customer.id
    ORDER BY c.last_message_at DESC
    LIMIT 100
")->fetchAll();

// Aktif sohbet mesajları
$activeConversation = null;
$messages = [];
$botInfo = null;
$customerInfo = null;


if ($action === 'chat' && $conversationId) {
    $activeConversation = $db->query("SELECT * FROM conversations WHERE id = ?", [$conversationId])->fetch();

    if ($activeConversation) {
        // Kullanıcı ve bot bilgisi
        $user1 = $db->query("SELECT * FROM users WHERE id = ?", [$activeConversation['user1_id']])->fetch();
        $user2 = $db->query("SELECT * FROM users WHERE id = ?", [$activeConversation['user2_id']])->fetch();

        if ($user1['type'] === 'customer') {
            $customerInfo = $user1;
            $botInfo = $user2;
        } else {
            $customerInfo = $user2;
            $botInfo = $user1;
        }

        // Mesajları okundu yap
        $db->query("
            UPDATE messages SET is_read = 1, read_at = NOW() 
            WHERE conversation_id = ? AND receiver_id = ? AND is_read = 0
        ", [$conversationId, $botInfo['id']]);

        // Mesajları getir
        $messages = $db->query("
            SELECT m.*, u.nickname as sender_nickname, u.type as sender_type
            FROM messages m
            JOIN users u ON u.id = m.sender_id
            WHERE m.conversation_id = ?
            ORDER BY m.created_at ASC
        ", [$conversationId])->fetchAll();
    }
}
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mesajlar - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <style>
        .messages-container {
            height: calc(100vh - 250px);
            overflow-y: auto;
        }

        .chat-input {
            position: sticky;
            bottom: 0;
            background: white;
            padding: 15px;
            border-top: 1px solid #eee;
        }

        .btn-xs {
            padding: 2px 8px;
            font-size: 0.75rem;
        }

        .bot-media-grid {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
        }

        .bot-media-thumb {
            width: 70px;
            height: 70px;
            object-fit: cover;
            border-radius: 6px;
            cursor: pointer;
            border: 2px solid transparent;
            transition: border-color 0.2s;
        }

        .bot-media-thumb:hover {
            border-color: #0d6efd;
        }

        .bot-media-audio-item {
            cursor: pointer;
            padding: 4px 8px;
            border-radius: 6px;
            background: #f8f9fa;
            font-size: 0.75rem;
            display: inline-block;
        }

        .bot-media-audio-item:hover {
            background: #e2e6ea;
        }

        .bot-media-video-thumb {
            width: 70px;
            height: 70px;
            position: relative;
            display: inline-block;
            cursor: pointer;
            border-radius: 6px;
            overflow: hidden;
            border: 2px solid transparent;
        }

        .bot-media-video-thumb:hover {
            border-color: #0d6efd;
        }

        .bot-media-video-thumb video {
            width: 70px;
            height: 70px;
            object-fit: cover;
        }

        .bot-media-video-thumb i {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            font-size: 1.5rem;
            color: white;
            text-shadow: 0 0 4px rgba(0,0,0,0.5);
        }

        .bot-media-browse {
            max-height: 180px;
            overflow-y: auto;
            padding: 4px;
        }

        .bot-media-folder {
            margin-bottom: 8px;
        }

        .bot-media-folder-title {
            font-size: 0.7rem;
            font-weight: 600;
            color: #666;
            margin-bottom: 4px;
        }

        #aiBotGroup .btn-success {
            animation: gptPulse 2s infinite;
        }

        #aiBotGroup .btn-primary {
            animation: grokPulse 2s infinite;
        }

        @keyframes gptPulse {
            0%, 100% { box-shadow: 0 0 0 0 rgba(25, 135, 84, 0.4); }
            50% { box-shadow: 0 0 0 6px rgba(25, 135, 84, 0); }
        }

        @keyframes grokPulse {
            0%, 100% { box-shadow: 0 0 0 0 rgba(13, 110, 253, 0.4); }
            50% { box-shadow: 0 0 0 6px rgba(13, 110, 253, 0); }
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
                        <?= htmlspecialchars($message) ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <?php if ($error): ?>
                    <div class="alert alert-danger alert-dismissible fade show">
                        <?= htmlspecialchars($error) ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <!-- Admin Online Toggle -->
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h4><i class="bi bi-chat-dots me-2"></i>Mesajlar</h4>
                    <a href="?toggle_online=1"
                        class="btn <?= $adminOnline['is_accepting_messages'] ? 'btn-success' : 'btn-outline-secondary' ?>">
                        <i
                            class="bi <?= $adminOnline['is_accepting_messages'] ? 'bi-check-circle-fill' : 'bi-circle' ?> me-1"></i>
                        <?= $adminOnline['is_accepting_messages'] ? 'Mesaj Alıyorum' : 'Mesaj Al' ?>
                    </a>
                </div>

                <div class="row">
                    <!-- Sol Panel - Sohbet Listesi -->
                    <div class="col-md-4 col-lg-3">
                        <div class="card">
                            <div class="card-header">
                                <ul class="nav nav-tabs card-header-tabs" id="chatTabs">
                                    <li class="nav-item">
                                        <a class="nav-link active" data-bs-toggle="tab" href="#pending">
                                            Bekleyen
                                            <?php if (count($pendingChats) > 0): ?>
                                                <span class="badge bg-danger"><?= count($pendingChats) ?></span>
                                            <?php endif; ?>
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" data-bs-toggle="tab" href="#mine">
                                            Benim (<?= count($myChats) ?>)
                                        </a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="nav-link" data-bs-toggle="tab" href="#all">
                                            Tümü (<?= count($allChats) ?>)
                                        </a>
                                    </li>
                                </ul>
                            </div>
                            <div class="card-body p-0 chat-list">
                                <div class="tab-content">
                                    <!-- Bekleyen Sohbetler -->
                                    <div class="tab-pane fade show active" id="pending">
                                        <?php if (empty($pendingChats)): ?>
                                            <p class="text-muted text-center py-4">Bekleyen mesaj yok</p>
                                        <?php else: ?>
                                            <?php foreach ($pendingChats as $chat): ?>
                                                <div class="chat-item <?= $chat['unread_count'] > 0 ? 'unread' : '' ?>">
                                                    <div class="d-flex align-items-center">
                                                        <img src="<?= $chat['customer_photo'] ? '../uploads/' . $chat['customer_photo'] : 'https://via.placeholder.com/50' ?>"
                                                            class="chat-avatar me-3">
                                                        <div class="flex-grow-1">
                                                            <div class="d-flex justify-content-between">
                                                                <strong><?= htmlspecialchars($chat['customer_nickname']) ?></strong>
                                                                <small
                                                                    class="text-muted"><?= date('H:i', strtotime($chat['last_message_at'])) ?></small>
                                                            </div>
                                                            <small
                                                                class="text-muted d-block"><?= htmlspecialchars(substr($chat['last_message_preview'] ?? '', 0, 30)) ?>...</small>
                                                        </div>
                                                        <?php if ($chat['unread_count'] > 0): ?>
                                                            <span class="badge bg-danger ms-2"><?= $chat['unread_count'] ?></span>
                                                        <?php endif; ?>
                                                    </div>
                                                    <a href="messages.php?assign=<?= $chat['customer_id'] ?>"
                                                        class="btn btn-sm btn-primary mt-2 w-100">
                                                        <i class="bi bi-person-plus"></i> Üstlen
                                                    </a>
                                                </div>
                                            <?php endforeach; ?>
                                        <?php endif; ?>
                                    </div>

                                    <!-- Benim Sohbetlerim -->
                                    <div class="tab-pane fade" id="mine">
                                        <?php if (empty($myChats)): ?>
                                            <p class="text-muted text-center py-4">Henüz sohbet yok</p>
                                        <?php else: ?>
                                            <?php foreach ($myChats as $chat): ?>
                                                <a href="messages.php?action=chat&conversation_id=<?= $chat['conversation_id'] ?>"
                                                    class="text-decoration-none">
                                                    <div
                                                        class="chat-item <?= $conversationId == $chat['conversation_id'] ? 'active' : '' ?>">
                                                        <div class="d-flex align-items-center">
                                                            <img src="<?= $chat['customer_photo'] ? '../uploads/' . $chat['customer_photo'] : 'https://via.placeholder.com/50' ?>"
                                                                class="chat-avatar me-3">
                                                            <div class="flex-grow-1">
                                                                <div class="d-flex justify-content-between">
                                                                    <strong
                                                                        class="text-dark"><?= htmlspecialchars($chat['customer_nickname']) ?></strong>
                                                                    <small
                                                                        class="text-muted"><?= date('H:i', strtotime($chat['last_message_at'])) ?></small>
                                                                </div>
                                                                <small
                                                                    class="text-muted d-block"><?= htmlspecialchars(substr($chat['last_message_preview'] ?? '', 0, 30)) ?>...</small>
                                                                <small
                                                                    class="text-info"><?= in_array($chat['bot_type'] ?? '', ['admin', 'superadmin']) ? 'Support' : 'Bot' ?>:
                                                                    <?= htmlspecialchars($chat['bot_nickname']) ?>
                                                                    <?php if (in_array($chat['bot_type'] ?? '', ['admin', 'superadmin'])): ?>
                                                                        <span class="badge bg-success ms-1">Support</span>
                                                                    <?php endif; ?></small>
                                                            </div>
                                                            <?php if ($chat['unread_count'] > 0): ?>
                                                                <span
                                                                    class="badge bg-danger ms-2"><?= $chat['unread_count'] ?></span>
                                                            <?php endif; ?>
                                                        </div>
                                                    </div>
                                                </a>
                                            <?php endforeach; ?>
                                        <?php endif; ?>
                                    </div>

                                    <!-- Tüm Sohbetler -->
                                    <div class="tab-pane fade" id="all">
                                        <?php if (empty($allChats)): ?>
                                            <p class="text-muted text-center py-4">Hiç sohbet yok</p>
                                        <?php else: ?>
                                            <?php foreach ($allChats as $chat): ?>
                                                <a href="messages.php?action=chat&conversation_id=<?= $chat['conversation_id'] ?>"
                                                    class="text-decoration-none">
                                                    <div
                                                        class="chat-item <?= $conversationId == $chat['conversation_id'] ? 'active' : '' ?>">
                                                        <div class="d-flex align-items-center">
                                                            <img src="<?= $chat['customer_photo'] ? '../uploads/' . $chat['customer_photo'] : 'https://via.placeholder.com/50' ?>"
                                                                class="chat-avatar me-3">
                                                            <div class="flex-grow-1">
                                                                <div class="d-flex justify-content-between">
                                                                    <strong
                                                                        class="text-dark"><?= htmlspecialchars($chat['customer_nickname']) ?></strong>
                                                                    <small
                                                                        class="text-muted"><?= date('d.m H:i', strtotime($chat['last_message_at'])) ?></small>
                                                                </div>
                                                                <small
                                                                    class="text-muted d-block"><?= htmlspecialchars(substr($chat['last_message_preview'] ?? '', 0, 30)) ?>...</small>
                                                                <div class="d-flex justify-content-between">
                                                                    <small
                                                                        class="text-info"><?= in_array($chat['bot_type'] ?? '', ['admin', 'superadmin']) ? 'Support' : 'Bot' ?>:
                                                                        <?= htmlspecialchars($chat['bot_nickname']) ?>
                                                                        <?php if (in_array($chat['bot_type'] ?? '', ['admin', 'superadmin'])): ?>
                                                                            <span class="badge bg-success ms-1">Support</span>
                                                                        <?php endif; ?></small>
                                                                    <span
                                                                        class="badge bg-secondary"><?= $chat['message_count'] ?>
                                                                        mesaj</span>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </a>
                                            <?php endforeach; ?>
                                        <?php endif; ?>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Sağ Panel - Mesajlar -->
                    <div class="col-md-8 col-lg-9">
                        <?php if ($activeConversation && $botInfo && $customerInfo): ?>
                            <?php
                            // AI Bot auto-reply durumu
                            $autoReplyStatus = false;
                            $autoReplyProvider = '';
                            try {
                                $arStatus = $db->query("SELECT is_active, provider FROM conversation_auto_reply WHERE conversation_id = ?", [$conversationId])->fetch();
                                $autoReplyStatus = (bool) ($arStatus['is_active'] ?? false);
                                $autoReplyProvider = $autoReplyStatus ? ($arStatus['provider'] ?? 'chatgpt') : '';
                            } catch (Exception $e) { /* tablo henüz yok */ }
                            ?>
                            <div class="card">
                                <div class="card-header">
                                    <div class="d-flex justify-content-between align-items-center">
                                        <div>
                                            <strong><?= htmlspecialchars($customerInfo['nickname']) ?></strong>
                                            <span class="text-muted">ile sohbet</span>
                                            <span class="badge bg-info"><?= htmlspecialchars($botInfo['nickname']) ?>
                                                olarak</span>
                                        </div>
                                        <div class="d-flex gap-1 align-items-center">
                                            <!-- AI Bot Ata Dropdown -->
                                            <div class="btn-group btn-group-sm" id="aiBotGroup">
                                                <button type="button" id="aiBotToggle"
                                                    class="btn <?php
                                                        if ($autoReplyProvider === 'grok') echo 'btn-primary';
                                                        elseif ($autoReplyProvider === 'chatgpt') echo 'btn-success';
                                                        else echo 'btn-outline-secondary';
                                                    ?>"
                                                    title="AI Bot otomatik yanıt">
                                                    <i class="bi bi-robot"></i>
                                                    <span id="aiBotLabel"><?php
                                                        if ($autoReplyProvider === 'grok') echo 'Grok Aktif';
                                                        elseif ($autoReplyProvider === 'chatgpt') echo 'GPT Aktif';
                                                        else echo 'Bot Ata';
                                                    ?></span>
                                                </button>
                                                <button type="button"
                                                    class="btn <?php
                                                        if ($autoReplyProvider === 'grok') echo 'btn-primary';
                                                        elseif ($autoReplyProvider === 'chatgpt') echo 'btn-success';
                                                        else echo 'btn-outline-secondary';
                                                    ?> dropdown-toggle dropdown-toggle-split"
                                                    data-bs-toggle="dropdown" id="aiBotDropdownToggle">
                                                    <span class="visually-hidden">Toggle Dropdown</span>
                                                </button>
                                                <ul class="dropdown-menu dropdown-menu-end">
                                                    <li><a class="dropdown-item" href="#" onclick="toggleAIBot('chatgpt'); return false;">
                                                        <i class="bi bi-chat-dots text-success"></i> ChatGPT
                                                    </a></li>
                                                    <li><a class="dropdown-item" href="#" onclick="toggleAIBot('grok'); return false;">
                                                        <i class="bi bi-lightning-charge text-primary"></i> Grok
                                                    </a></li>
                                                    <li><hr class="dropdown-divider"></li>
                                                    <li><a class="dropdown-item" href="#" onclick="deactivateAIBot(); return false;">
                                                        <i class="bi bi-stop-circle text-danger"></i> Durdur
                                                    </a></li>
                                                </ul>
                                            </div>
                                            <!-- Bots sayfasına link -->
                                            <a href="bots.php?action=edit&id=<?= $botInfo['id'] ?>"
                                                class="btn btn-sm btn-outline-success" target="_blank"
                                                title="Botun medya dosyalarını düzenle">
                                                <i class="bi bi-images"></i> Medya Düzenle
                                            </a>
                                            <a href="users.php?id=<?= $customerInfo['id'] ?>"
                                                class="btn btn-sm btn-outline-secondary">
                                                <i class="bi bi-person"></i> Profil
                                            </a>
                                            <button type="button" class="btn btn-sm btn-outline-info" data-bs-toggle="modal"
                                                data-bs-target="#notesModal">
                                                <i class="bi bi-sticky"></i> Notlar
                                            </button>
                                        </div>
                                    </div>
                                </div>
                                <div class="card-body messages-container" id="messagesContainer">
                                    <?php foreach ($messages as $msg): ?>
                                        <div
                                            class="d-flex <?= $msg['sender_type'] === 'bot' ? 'justify-content-end' : 'justify-content-start' ?> mb-2">
                                            <div
                                                class="message-bubble <?= $msg['sender_type'] === 'bot' ? 'sent' : 'received' ?>">
                                                <?php
                                                $msgType = $msg['message_type'] ?? 'text';
                                                $content = $msg['content'] ?? '';

                                                // Medya URL'si - serve_media.php üzerinden (403 hatası çözümü)
                                                $mediaUrl = "../serve_media.php?file=" . urlencode($content);

                                                if ($msgType === 'photo'): ?>
                                                    <div class="media-message">
                                                        <img src="<?= $mediaUrl ?>" class="img-fluid rounded"
                                                            style="max-width: 200px; cursor: pointer;"
                                                            onclick="window.open('<?= $mediaUrl ?>', '_blank')"
                                                            onerror="this.src='https://via.placeholder.com/200?text=Resim+Yok'">
                                                        <div class="mt-1"><i class="bi bi-image"></i> Fotoğraf</div>
                                                    </div>
                                                <?php elseif ($msgType === 'video'): ?>
                                                    <div class="media-message">
                                                        <video controls style="max-width: 250px; border-radius: 8px;">
                                                            <source src="<?= $mediaUrl ?>" type="video/mp4">
                                                            Video yüklenemedi
                                                        </video>
                                                        <div class="mt-1"><i class="bi bi-camera-video"></i> Video</div>
                                                    </div>
                                                <?php elseif ($msgType === 'audio'): ?>
                                                    <div class="media-message">
                                                        <audio controls style="max-width: 250px;">
                                                            <source src="<?= $mediaUrl ?>" type="audio/mpeg">
                                                            Ses yüklenemedi
                                                        </audio>
                                                        <div class="mt-1"><i class="bi bi-mic"></i> Ses</div>
                                                    </div>
                                                <?php elseif ($msgType === 'gift'): ?>
                                                    <div class="text-center">
                                                        <?php $giftData = json_decode($content, true); ?>
                                                        <i class="bi bi-gift display-6 text-danger"></i>
                                                        <div class="mt-1">🎁
                                                            <?= htmlspecialchars($giftData['gift_name'] ?? 'Hediye') ?>
                                                        </div>
                                                    </div>
                                                <?php else: ?>
                                                    <?= nl2br(htmlspecialchars($content)) ?>
                                                <?php endif; ?>
                                                <div
                                                    class="text-<?= $msg['sender_type'] === 'bot' ? 'light' : 'muted' ?> small mt-1">
                                                    <?= date('H:i', strtotime($msg['created_at'])) ?>
                                                    <?php if ($msg['sender_type'] === 'bot'): ?>
                                                        <?= $msg['is_read'] ? '<i class="bi bi-check2-all text-info"></i>' : '<i class="bi bi-check2"></i>' ?>
                                                    <?php endif; ?>
                                                </div>
                                            </div>
                                        </div>
                                    <?php endforeach; ?>
                                </div>
                                <div class="chat-input">
                                    <!-- Butonlar -->
                                    <div class="d-flex gap-2 mb-2 flex-wrap align-items-center">
                                        <div class="btn-group btn-group-sm" role="group" id="messageTypeGroup">
                                            <button type="button" class="btn btn-outline-primary active"
                                                onclick="setMessageType('text', this)">
                                                <i class="bi bi-chat-text"></i> Metin
                                            </button>
                                            <button type="button" class="btn btn-outline-success"
                                                onclick="setMessageType('photo', this)">
                                                <i class="bi bi-image"></i> Fotoğraf
                                            </button>
                                            <button type="button" class="btn btn-outline-info"
                                                onclick="setMessageType('video', this)">
                                                <i class="bi bi-camera-video"></i> Video
                                            </button>
                                            <button type="button" class="btn btn-outline-warning"
                                                onclick="setMessageType('audio', this)">
                                                <i class="bi bi-mic"></i> Ses
                                            </button>
                                        </div>
                                        <button type="button" class="btn btn-sm btn-outline-danger"
                                            data-bs-toggle="modal" data-bs-target="#giftModal">
                                            <i class="bi bi-gift"></i> Hediye
                                        </button>
                                        <button type="button" class="btn btn-sm btn-outline-danger"
                                            onclick="submitAction('send_like', 'Bot\'tan müşteriye Like gönderilsin mi?')">
                                            <i class="bi bi-heart-fill"></i>
                                        </button>
                                        <button type="button" class="btn btn-sm btn-outline-warning"
                                            onclick="submitAction('send_super_like', 'Bot\'tan müşteriye Super Like gönderilsin mi?')">
                                            <i class="bi bi-star-fill"></i>
                                        </button>
                                        <small class="text-muted ms-auto" id="charCounter">Min: <?= $minMessageLength ?> karakter</small>
                                    </div>

                                    <!-- Metin Girişi (sadece text modda görünür) -->
                                    <div id="textInput">
                                        <form method="POST" class="d-flex gap-2">
                                            <input type="hidden" name="conversation_id" value="<?= $conversationId ?>">
                                            <input type="hidden" name="bot_id" value="<?= $botInfo['id'] ?>">
                                            <input type="hidden" name="customer_id" value="<?= $customerInfo['id'] ?>">
                                            <input type="hidden" name="message_type" value="text">
                                            <input type="text" name="content" class="form-control" id="messageContent"
                                                placeholder="<?= htmlspecialchars($botInfo['nickname']) ?> olarak mesaj yaz... (min <?= $minMessageLength ?> karakter)"
                                                minlength="<?= $minMessageLength ?>" autofocus>
                                            <button type="submit" name="send_message" class="btn btn-primary">
                                                <i class="bi bi-send"></i>
                                            </button>
                                        </form>
                                    </div>

                                    <!-- Medya Seçici (fotoğraf/video/ses modunda görünür) - dosya seçici YOK, botun medyaları gösterilir -->
                                    <div id="mediaInput" style="display:none;">
                                        <div id="botMediaGrid" class="bot-media-browse">
                                            <p class="text-muted text-center small py-2"><i class="bi bi-hourglass-split"></i> Yükleniyor...</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        <?php else: ?>
                            <div class="card">
                                <div class="card-body text-center py-5">
                                    <i class="bi bi-chat-dots display-1 text-muted"></i>
                                    <h4 class="mt-3">Sohbet Seçin</h4>
                                    <p class="text-muted">Soldaki listeden bir sohbet seçin veya "Üstlen" butonuna tıklayın
                                    </p>
                                </div>
                            </div>
                        <?php endif; ?>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <!-- Müşteri Notları Modal -->
    <?php if ($customerInfo): ?>
        <?php
        $customerNotes = $db->query("
        SELECT cn.*, u.nickname as admin_name 
        FROM customer_notes cn 
        JOIN users u ON u.id = cn.admin_id 
        WHERE cn.customer_id = ? 
        ORDER BY cn.created_at DESC
    ", [$customerInfo['id']])->fetchAll();
        ?>
        <div class="modal fade" id="notesModal" tabindex="-1">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">
                            <i class="bi bi-sticky me-2"></i>
                            <?= htmlspecialchars($customerInfo['nickname']) ?> - Müşteri Notları
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <!-- Not Ekle -->
                        <form method="POST" class="mb-4">
                            <input type="hidden" name="customer_id" value="<?= $customerInfo['id'] ?>">
                            <div class="mb-2">
                                <textarea name="note_text" class="form-control" rows="2" placeholder="Yeni not ekle..."
                                    required></textarea>
                            </div>
                            <div class="d-flex justify-content-between">
                                <div class="form-check">
                                    <input type="checkbox" class="form-check-input" name="is_important" id="isImportant">
                                    <label class="form-check-label" for="isImportant">Önemli</label>
                                </div>
                                <button type="submit" name="add_note" class="btn btn-primary btn-sm">
                                    <i class="bi bi-plus"></i> Ekle
                                </button>
                            </div>
                        </form>

                        <!-- Mevcut Notlar -->
                        <?php if (empty($customerNotes)): ?>
                            <p class="text-muted text-center">Henüz not yok</p>
                        <?php else: ?>
                            <?php foreach ($customerNotes as $note): ?>
                                <div class="card mb-2 <?= $note['is_important'] ? 'border-warning' : '' ?>">
                                    <div class="card-body py-2">
                                        <?php if ($note['is_important']): ?>
                                            <span class="badge bg-warning text-dark float-end">Önemli</span>
                                        <?php endif; ?>
                                        <p class="mb-1"><?= nl2br(htmlspecialchars($note['note'])) ?></p>
                                        <small class="text-muted">
                                            <i class="bi bi-person"></i> <?= htmlspecialchars($note['admin_name']) ?>
                                            - <?= date('d.m.Y H:i', strtotime($note['created_at'])) ?>
                                        </small>
                                    </div>
                                </div>
                            <?php endforeach; ?>
                        <?php endif; ?>
                    </div>
                </div>
            </div>
        </div>
    <?php endif; ?>

    <!-- Hediye Modal -->
    <?php if ($conversationId && isset($botInfo) && isset($customerInfo)): ?>
        <div class="modal fade" id="giftModal" tabindex="-1">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header bg-danger text-white">
                        <h5 class="modal-title"><i class="bi bi-gift me-2"></i>Hediye Gönder</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-3">
                            <strong><?= htmlspecialchars($botInfo['nickname']) ?></strong> olarak
                            <strong><?= htmlspecialchars($customerInfo['nickname']) ?></strong>'e hediye gönder:
                        </p>
                        <div class="row">
                            <?php if (empty($gifts)): ?>
                                <div class="col-12 text-center text-muted py-4">
                                    <i class="bi bi-gift display-4"></i>
                                    <p class="mt-2">Henüz hediye tanımlı değil</p>
                                </div>
                            <?php else: ?>
                                <?php foreach ($gifts as $gift): ?>
                                    <div class="col-md-3 col-6 mb-3">
                                        <form method="POST">
                                            <input type="hidden" name="conversation_id" value="<?= $conversationId ?>">
                                            <input type="hidden" name="bot_id" value="<?= $botInfo['id'] ?>">
                                            <input type="hidden" name="customer_id" value="<?= $customerInfo['id'] ?>">
                                            <input type="hidden" name="gift_id" value="<?= $gift['id'] ?>">
                                            <div class="card text-center h-100">
                                                <div class="card-body p-2">
                                                    <?php if ($gift['icon_path']): ?>
                                                        <img src="../uploads/<?= htmlspecialchars($gift['icon_path']) ?>"
                                                            style="width:50px;height:50px;object-fit:contain;" class="mb-2">
                                                    <?php else: ?>
                                                        <i class="bi bi-gift display-6 text-danger mb-2"></i>
                                                    <?php endif; ?>
                                                    <p class="mb-1 small fw-bold"><?= htmlspecialchars($gift['name']) ?></p>
                                                    <small class="text-muted d-block mb-2"><?= $gift['credit_cost'] ?> kredi</small>
                                                    <button type="submit" name="send_gift"
                                                        class="btn btn-sm btn-outline-danger w-100">
                                                        <i class="bi bi-send"></i> Gönder
                                                    </button>
                                                </div>
                                            </div>
                                        </form>
                                    </div>
                                <?php endforeach; ?>
                            <?php endif; ?>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    <?php endif; ?>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Mesajları en alta kaydır
        const container = document.getElementById('messagesContainer');

        function scrollToBottom() {
            if (container) container.scrollTop = container.scrollHeight;
        }

        // İlk yüklemede en alta kaydır
        scrollToBottom();

        // AJAX Polling - Append mantığı (yeni mesajlar eklenir, mevcut içerik bozulmaz)
        const conversationId = <?= $conversationId ? $conversationId : 'null' ?>;
        let isUserScrolling = false;
        let lastKnownId = <?= $conversationId && !empty($messages) ? (int)(end($messages)['id'] ?? 0) : 0 ?>;

        // Scroll durumunu takip et
        if (container) {
            container.addEventListener('scroll', () => {
                isUserScrolling = (container.scrollHeight - container.scrollTop - container.clientHeight > 50);
            });
        }

        async function fetchMessages() {
            try {
                const url = `ajax_messages.php?conversation_id=${conversationId ?? ''}&last_id=${lastKnownId}`;
                const response = await fetch(url);
                const data = await response.json();

                // 1. Sidebar listelerini güncelle
                updateList('pending', data.lists.pending, data.counts.pending);
                updateList('mine', data.lists.mine, data.counts.mine);
                updateList('all', data.lists.all, data.counts.all);

                // 2. Yeni mesajları chat'e ekle (append - mevcut içerik bozulmaz)
                if (conversationId && data.new_count > 0 && data.last_id > lastKnownId) {
                    lastKnownId = data.last_id;
                    const chatContainer = document.getElementById('messagesContainer');
                    if (chatContainer) {
                        chatContainer.insertAdjacentHTML('beforeend', data.new_messages);
                        if (!isUserScrolling) {
                            scrollToBottom();
                        }
                    }
                }

            } catch (error) {
                console.error('Polling error:', error);
            }
        }

        function updateList(id, html, count) {
            const pane = document.getElementById(id);
            if (pane) pane.innerHTML = html;
        }

        // 2 saniyede bir güncelle
        setInterval(fetchMessages, 2000);


        // ========================================
        // Like/Super Like helper
        // ========================================
        function submitAction(name, confirmMsg) {
            if (confirm(confirmMsg)) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.style.display = 'none';

                const fields = {
                    'conversation_id': '<?= $conversationId ?>',
                    'bot_id': '<?= isset($botInfo) ? $botInfo['id'] : '' ?>',
                    'customer_id': '<?= isset($customerInfo) ? $customerInfo['id'] : '' ?>',
                };
                fields[name] = '1';

                for (const [key, val] of Object.entries(fields)) {
                    const input = document.createElement('input');
                    input.type = 'hidden';
                    input.name = key;
                    input.value = val;
                    form.appendChild(input);
                }
                document.body.appendChild(form);
                form.submit();
            }
        }

        // Medya mesajları her zaman kilitli gönderilir
        const mediaAlwaysLocked = true;
        const mediaLockPrice = <?= $mediaUnlockPrice ?>;

        // ========================================
        // Mesaj tipi ve medya gösterimi
        // ========================================
        let mediaData = null;
        let currentMediaType = 'photo_message';
        const botId = <?= isset($botInfo) ? $botInfo['id'] : 'null' ?>;

        const mediaTypeMap = {
            'photo': 'photo_message',
            'video': 'video_message',
            'audio': 'audio_message'
        };

        function setMessageType(type, btn) {
            // Butonları güncelle
            const group = document.getElementById('messageTypeGroup');
            if (group) {
                group.querySelectorAll('button').forEach(b => b.classList.remove('active'));
            }
            btn.classList.add('active');

            if (type === 'text') {
                document.getElementById('textInput').style.display = 'block';
                document.getElementById('mediaInput').style.display = 'none';
            } else {
                document.getElementById('textInput').style.display = 'none';
                document.getElementById('mediaInput').style.display = 'block';
                // Bot medyalarını yükle ve göster
                currentMediaType = mediaTypeMap[type] || 'photo_message';
                if (!mediaData) {
                    fetchBotMedia(currentMediaType);
                } else {
                    renderBotMedia(currentMediaType);
                }
            }
        }

        // ========================================
        // Bot Medya - AJAX ile yükle ve göster
        // ========================================
        async function fetchBotMedia(showType) {
            if (!botId) return;
            const grid = document.getElementById('botMediaGrid');
            if (grid) grid.innerHTML = '<p class="text-muted text-center small py-2"><i class="bi bi-hourglass-split"></i> Yükleniyor...</p>';

            try {
                const resp = await fetch(`ajax_bot_media.php?bot_id=${botId}`);
                mediaData = await resp.json();
                if (mediaData.success) {
                    renderBotMedia(showType || currentMediaType);
                } else {
                    if (grid) grid.innerHTML = '<p class="text-danger small text-center">Hata: ' + (mediaData.message || '') + '</p>';
                }
            } catch (err) {
                console.error('Bot media fetch error:', err);
                if (grid) grid.innerHTML = '<p class="text-danger small text-center">Yükleme hatası</p>';
            }
        }

        function renderBotMedia(type) {
            const grid = document.getElementById('botMediaGrid');
            if (!grid || !mediaData) return;

            const data = mediaData.organized[type];
            if (!data) {
                grid.innerHTML = '<p class="text-muted small text-center py-2">Bu tipte medya yok</p>';
                return;
            }

            let html = '';

            // Klasörsüz dosyalar
            const noFolder = data['_none'] || [];
            if (noFolder.length > 0) {
                html += buildMediaSection(noFolder, type, null);
            }

            // Klasörlerdeki dosyalar
            for (const [key, val] of Object.entries(data)) {
                if (key === '_none') continue;
                const items = val.items || (Array.isArray(val) ? val : []);
                const fname = val.folder_name || 'Klasör';
                if (items.length > 0) {
                    html += buildMediaSection(items, type, fname);
                }
            }

            if (!html) {
                const typeLabel = {photo_message: 'fotoğraf', video_message: 'video', audio_message: 'ses'}[type] || 'medya';
                html = `<div class="text-center py-3">
                    <p class="text-muted small mb-1">Bu botta ${typeLabel} dosyası yok</p>
                    <a href="bots.php?action=edit&id=${botId}" target="_blank" class="btn btn-sm btn-outline-success">
                        <i class="bi bi-plus-circle"></i> Medya Ekle
                    </a>
                </div>`;
            }

            grid.innerHTML = html;
        }

        function buildMediaSection(items, type, folderName) {
            let html = '<div class="bot-media-folder">';
            if (folderName) {
                html += `<div class="bot-media-folder-title"><i class="bi bi-folder-fill text-warning"></i> ${folderName} (${items.length})</div>`;
            }
            html += '<div class="bot-media-grid">';

            items.forEach(item => {
                const mediaUrl = `serve_media.php?path=${encodeURIComponent(item.file_path)}`;
                const escapedPath = item.file_path.replace(/'/g, "\\'");

                if (type === 'photo_message') {
                    html += `<img src="${mediaUrl}" class="bot-media-thumb"
                        onclick="sendBotMedia('${escapedPath}', 'photo')"
                        title="Tıkla gönder">`;
                } else if (type === 'video_message') {
                    html += `<div class="bot-media-video-thumb" onclick="sendBotMedia('${escapedPath}', 'video')">
                        <video src="${mediaUrl}" muted></video>
                        <i class="bi bi-play-circle-fill"></i>
                    </div>`;
                } else if (type === 'audio_message') {
                    const fileName = item.file_path.split('/').pop().substring(0, 20);
                    html += `<span class="bot-media-audio-item" onclick="sendBotMedia('${escapedPath}', 'audio')">
                        <i class="bi bi-play-fill text-primary"></i> ${fileName}
                    </span>`;
                }
            });

            html += '</div></div>';
            return html;
        }

        function sendBotMedia(filePath, msgType) {
            const form = document.createElement('form');
            form.method = 'POST';
            form.style.display = 'none';

            const fields = {
                'conversation_id': '<?= $conversationId ?>',
                'bot_id': '<?= isset($botInfo) ? $botInfo['id'] : '' ?>',
                'customer_id': '<?= isset($customerInfo) ? $customerInfo['id'] : '' ?>',
                'message_type': msgType,
                'content': filePath,
                'send_bot_media': '1',
            };

            // Medya her zaman kilitli
            fields['is_locked'] = '1';
            fields['unlock_price'] = mediaLockPrice;

            for (const [key, val] of Object.entries(fields)) {
                const input = document.createElement('input');
                input.type = 'hidden';
                input.name = key;
                input.value = val;
                form.appendChild(input);
            }

            document.body.appendChild(form);
            form.submit();
        }

        // ========================================
        // Karakter sayacı
        // ========================================
        const messageInput = document.getElementById('messageContent');
        const charCounter = document.getElementById('charCounter');
        const minLength = <?= $minMessageLength ?? 20 ?>;

        if (messageInput) {
            messageInput.addEventListener('input', function () {
                const len = this.value.length;
                if (len < minLength) {
                    charCounter.textContent = `${len}/${minLength} karakter`;
                    charCounter.classList.add('text-danger');
                    charCounter.classList.remove('text-success');
                } else {
                    charCounter.textContent = `${len} karakter ✓`;
                    charCounter.classList.remove('text-danger');
                    charCounter.classList.add('text-success');
                }
            });
        }

        // ========================================
        // AI Bot Auto-Reply System (ChatGPT + Grok)
        // ========================================
        let aiBotActive = <?= isset($autoReplyStatus) && $autoReplyStatus ? 'true' : 'false' ?>;
        let currentProvider = '<?= $autoReplyProvider ?? '' ?>';
        let aiBotProcessing = false;

        async function toggleAIBot(provider) {
            if (!conversationId) return;
            try {
                const resp = await fetch(`ajax_chatgpt.php?action=toggle&conversation_id=${conversationId}&provider=${provider}`);
                const data = await resp.json();
                if (data.success) {
                    aiBotActive = data.is_active;
                    currentProvider = data.provider || '';
                    updateAIBotButton();
                }
            } catch (err) {
                console.error('AI Bot toggle error:', err);
            }
        }

        async function deactivateAIBot() {
            if (!conversationId) return;
            try {
                const resp = await fetch(`ajax_chatgpt.php?action=toggle&conversation_id=${conversationId}&provider=`);
                const data = await resp.json();
                if (data.success) {
                    aiBotActive = false;
                    currentProvider = '';
                    updateAIBotButton();
                }
            } catch (err) {
                console.error('AI Bot deactivate error:', err);
            }
        }

        function updateAIBotButton() {
            const mainBtn = document.getElementById('aiBotToggle');
            const dropdownBtn = document.getElementById('aiBotDropdownToggle');
            const label = document.getElementById('aiBotLabel');
            if (!mainBtn) return;

            let btnClass, labelText;
            if (aiBotActive && currentProvider === 'grok') {
                btnClass = 'btn btn-sm btn-primary';
                labelText = 'Grok Aktif';
            } else if (aiBotActive && currentProvider === 'chatgpt') {
                btnClass = 'btn btn-sm btn-success';
                labelText = 'GPT Aktif';
            } else {
                btnClass = 'btn btn-sm btn-outline-secondary';
                labelText = 'Bot Ata';
            }

            mainBtn.className = btnClass;
            if (dropdownBtn) {
                dropdownBtn.className = btnClass + ' dropdown-toggle dropdown-toggle-split';
            }
            label.textContent = labelText;
        }

        async function processAIBot() {
            if (!aiBotActive || !conversationId || aiBotProcessing) return;
            aiBotProcessing = true;
            try {
                const resp = await fetch(`ajax_chatgpt.php?action=process&conversation_id=${conversationId}`);
                const data = await resp.json();
                if (data.replied) {
                    console.log(`AI Bot (${data.provider || currentProvider}) replied:`, data.message);
                }
                if (data.is_active === false) {
                    aiBotActive = false;
                    currentProvider = '';
                    updateAIBotButton();
                }
            } catch (err) {
                console.error('AI Bot process error:', err);
            }
            aiBotProcessing = false;
        }

        // AI Bot: 3 saniyede bir kontrol
        if (conversationId) {
            setInterval(processAIBot, 3000);
        }
    </script>
</body>

</html>