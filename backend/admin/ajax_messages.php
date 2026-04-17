<?php
/**
 * DatingTP - Admin Mesajlar AJAX Endpoint
 * Bu dosya messages.php tarafından 1 saniyede bir çağrılır.
 */
require_once 'auth_check.php';
require_once __DIR__ . '/../vendor/autoload.php';

use App\Services\TranslationHelper;

$conversationId = isset($_GET['conversation_id']) ? (int) $_GET['conversation_id'] : null;
$lastId = isset($_GET['last_id']) ? (int) $_GET['last_id'] : 0;

// Admin online durumu kontrol
$adminOnline = $db->query("SELECT is_accepting_messages FROM admin_online_status WHERE admin_id = ?", [$adminId])->fetch();
$isAccepting = (bool) ($adminOnline['is_accepting_messages'] ?? 0);

// Helper: Zaman formatı
function formatTime($date)
{
    return date('H:i', strtotime($date));
}

// Helper: Tarih formatı
function formatDate($date)
{
    return date('d.m H:i', strtotime($date));
}

// 1. Bekleyen Sohbetler - müşteriye göre gruplanmış
if ($isAccepting) {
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

// 2. Benim Sohbetlerim (Şimdilik tümü gibi davranıyor, orijinal koda sadık kalındı)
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

// 3. Tüm Sohbetler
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


// HTML Render Fonksiyonları
function renderChatList($chats, $activeId, $type = 'normal')
{
    if (empty($chats)) {
        $label = ($type == 'pending') ? 'Bekleyen mesaj yok' : 'Sohbet yok';
        return '<p class="text-muted text-center py-4">' . $label . '</p>';
    }

    $html = '';
    foreach ($chats as $chat) {
        if ($type == 'pending') {
            // Müşteriye göre gruplanmış pending listesi
            $unreadClass = ($chat['unread_count'] > 0) ? 'unread' : '';
            $avatar = $chat['customer_photo'] ? '../uploads/' . $chat['customer_photo'] : 'https://via.placeholder.com/50';
            $time = formatTime($chat['last_message_at']);
            $preview = htmlspecialchars(substr($chat['last_message_preview'] ?? '', 0, 30)) . '...';

            $html .= '<div class="chat-item ' . $unreadClass . '">';
            $html .= '<div class="d-flex align-items-center">';
            $html .= '<img src="' . $avatar . '" class="chat-avatar me-3">';
            $html .= '<div class="flex-grow-1">';
            $html .= '<div class="d-flex justify-content-between">';
            $html .= '<strong class="text-dark">' . htmlspecialchars($chat['customer_nickname']) . '</strong>';
            $html .= '<small class="text-muted">' . $time . '</small>';
            $html .= '</div>';
            $html .= '<small class="text-muted d-block">' . $preview . '</small>';
            $html .= '</div>';
            if ($chat['unread_count'] > 0) {
                $html .= '<span class="badge bg-danger ms-2">' . $chat['unread_count'] . '</span>';
            }
            $html .= '</div>';
            $html .= '<a href="messages.php?assign=' . $chat['customer_id'] . '" class="btn btn-sm btn-primary mt-2 w-100"><i class="bi bi-person-plus"></i> Üstlen</a>';
            $html .= '</div>';
        } else {
            // Konuşma bazlı liste (Benim, Tümü)
            $isActive = ($activeId == $chat['conversation_id']) ? 'active' : '';
            $unreadClass = (isset($chat['unread_count']) && $chat['unread_count'] > 0) ? 'unread' : '';
            $avatar = $chat['customer_photo'] ? '../uploads/' . $chat['customer_photo'] : 'https://via.placeholder.com/50';
            $time = ($type == 'all') ? formatDate($chat['last_message_at']) : formatTime($chat['last_message_at']);
            $preview = htmlspecialchars(substr($chat['last_message_preview'] ?? '', 0, 30)) . '...';
            $botTypeLabel = in_array($chat['bot_type'] ?? '', ['admin', 'superadmin']) ? 'Support' : 'Bot';
            $supportBadge = in_array($chat['bot_type'] ?? '', ['admin', 'superadmin']) ? '<span class="badge bg-success ms-1">Support</span>' : '';

            $html .= '<a href="messages.php?action=chat&conversation_id=' . $chat['conversation_id'] . '" class="text-decoration-none">';
            $html .= '<div class="chat-item ' . $isActive . ' ' . $unreadClass . '">';
            $html .= '<div class="d-flex align-items-center">';
            $html .= '<img src="' . $avatar . '" class="chat-avatar me-3">';
            $html .= '<div class="flex-grow-1">';
            $html .= '<div class="d-flex justify-content-between">';
            $html .= '<strong class="text-dark">' . htmlspecialchars($chat['customer_nickname']) . '</strong>';
            $html .= '<small class="text-muted">' . $time . '</small>';
            $html .= '</div>';
            $html .= '<small class="text-muted d-block">' . $preview . '</small>';

            if ($type == 'all') {
                $html .= '<div class="d-flex justify-content-between">';
                $html .= '<small class="text-info">' . $botTypeLabel . ': ' . htmlspecialchars($chat['bot_nickname']) . $supportBadge . '</small>';
                $html .= '<span class="badge bg-secondary">' . $chat['message_count'] . ' mesaj</span>';
                $html .= '</div>';
            } else {
                $html .= '<small class="text-info">' . $botTypeLabel . ': ' . htmlspecialchars($chat['bot_nickname']) . $supportBadge . '</small>';
            }

            $html .= '</div>';
            if (isset($chat['unread_count']) && $chat['unread_count'] > 0) {
                $html .= '<span class="badge bg-danger ms-2">' . $chat['unread_count'] . '</span>';
            }
            $html .= '</div>';
            $html .= '</div>';
            $html .= '</a>';
        }
    }
    return $html;
}

// Aktif Sohbet - Sadece yeni mesajları getir (last_id varsa)
$newMessagesHtml = '';
$chatLastId = 0;
$newMessageCount = 0;

if ($conversationId) {
    // translated_content sütunu yoksa ekle
    try {
        $db->query("SELECT translated_content FROM messages LIMIT 0");
    } catch (\Exception $e) {
        $db->query("ALTER TABLE messages ADD COLUMN translated_content TEXT DEFAULT NULL AFTER content");
    }

    if ($lastId > 0) {
        // Sadece last_id'den sonraki yeni mesajları getir
        $messages = $db->query("
            SELECT m.*, u.nickname as sender_nickname, u.type as sender_type
            FROM messages m
            JOIN users u ON u.id = m.sender_id
            WHERE m.conversation_id = ? AND m.id > ?
            ORDER BY m.created_at ASC
        ", [$conversationId, $lastId])->fetchAll();
    } else {
        // İlk yükleme - tüm mesajları getir
        $messages = $db->query("
            SELECT m.*, u.nickname as sender_nickname, u.type as sender_type
            FROM messages m
            JOIN users u ON u.id = m.sender_id
            WHERE m.conversation_id = ?
            ORDER BY m.created_at ASC
        ", [$conversationId])->fetchAll();
    }

    $newMessageCount = count($messages);

    foreach ($messages as $msg) {
        $justify = ($msg['sender_type'] === 'customer') ? 'justify-content-start' : 'justify-content-end';
        $bubbleClass = ($msg['sender_type'] === 'customer') ? 'received' : 'sent';
        $textClass = ($msg['sender_type'] === 'customer') ? 'muted' : 'light';

        $msgType = $msg['message_type'] ?? 'text';
        $content = $msg['content'] ?? '';
        $mediaUrl = "../serve_media.php?file=" . urlencode($content);

        $newMessagesHtml .= '<div class="d-flex ' . $justify . ' mb-2">';
        $newMessagesHtml .= '<div class="message-bubble ' . $bubbleClass . '">';

        if ($msgType === 'photo') {
            $newMessagesHtml .= '<div class="media-message">';
            $newMessagesHtml .= '<img src="' . $mediaUrl . '" class="img-fluid rounded" style="max-width: 200px; cursor: pointer;" onclick="window.open(\'' . $mediaUrl . '\', \'_blank\')" onerror="this.src=\'https://via.placeholder.com/200?text=Resim+Yok\'">';
            $newMessagesHtml .= '<div class="mt-1"><i class="bi bi-image"></i> Fotoğraf</div>';
            $newMessagesHtml .= '</div>';
        } elseif ($msgType === 'video') {
            $newMessagesHtml .= '<div class="media-message">';
            $newMessagesHtml .= '<video controls style="max-width: 250px; border-radius: 8px;"><source src="' . $mediaUrl . '" type="video/mp4">Video yüklenemedi</video>';
            $newMessagesHtml .= '<div class="mt-1"><i class="bi bi-camera-video"></i> Video</div>';
            $newMessagesHtml .= '</div>';
        } elseif ($msgType === 'audio') {
            $newMessagesHtml .= '<div class="media-message">';
            $newMessagesHtml .= '<audio controls style="max-width: 250px;"><source src="' . $mediaUrl . '" type="audio/mpeg">Ses yüklenemedi</audio>';
            $newMessagesHtml .= '<div class="mt-1"><i class="bi bi-mic"></i> Ses</div>';
            $newMessagesHtml .= '</div>';
        } elseif ($msgType === 'gift') {
            $giftData = json_decode($content, true);
            $giftName = htmlspecialchars($giftData['gift_name'] ?? 'Hediye');
            $newMessagesHtml .= '<div class="text-center">';
            $newMessagesHtml .= '<i class="bi bi-gift display-6 text-danger"></i>';
            $newMessagesHtml .= '<div class="mt-1">🎁 ' . $giftName . '</div>';
            $newMessagesHtml .= '</div>';
        } else {
            $newMessagesHtml .= nl2br(htmlspecialchars($content));

            // Müşteri mesajı ve Türkçe değilse çeviri göster
            if ($msg['sender_type'] === 'customer' && !empty($content)) {
                $detectedLang = TranslationHelper::detectLanguage($content);
                if ($detectedLang !== 'tr') {
                    $translated = $msg['translated_content'] ?? null;
                    if (empty($translated)) {
                        $translated = TranslationHelper::translate($content, 'tr', (int) $msg['id']);
                    }
                    if ($translated && $translated !== $content) {
                        $newMessagesHtml .= '<div class="mt-1 pt-1" style="border-top: 1px dashed rgba(0,0,0,0.15); font-size: 13px; color: #555;">';
                        $newMessagesHtml .= '<i class="bi bi-translate" style="color: #0d6efd;"></i> ';
                        $newMessagesHtml .= nl2br(htmlspecialchars($translated));
                        $newMessagesHtml .= '</div>';
                    }
                }
            }
        }

        $newMessagesHtml .= '<div class="text-' . $textClass . ' small mt-1">';
        $newMessagesHtml .= date('H:i', strtotime($msg['created_at']));
        if ($justify === 'justify-content-end') {
            $icon = ($msg['is_read']) ? '<i class="bi bi-check2-all text-info"></i>' : '<i class="bi bi-check2"></i>';
            $newMessagesHtml .= ' ' . $icon;
        }
        $newMessagesHtml .= '</div>';
        $newMessagesHtml .= '</div>';
        $newMessagesHtml .= '</div>';
    }

    if (!empty($messages)) {
        $lastMsg = end($messages);
        $chatLastId = (int) ($lastMsg['id'] ?? 0);
    } else {
        $chatLastId = $lastId; // Değişiklik yoksa aynı ID'yi geri gönder
    }
}

// JSON Response
header('Content-Type: application/json');
echo json_encode([
    'lists' => [
        'pending' => renderChatList($pendingChats, $conversationId, 'pending'),
        'mine' => renderChatList($myChats, $conversationId, 'normal'),
        'all' => renderChatList($allChats, $conversationId, 'all')
    ],
    'counts' => [
        'pending' => count($pendingChats),
        'mine' => count($myChats),
        'all' => count($allChats)
    ],
    'new_messages' => $newMessagesHtml,
    'new_count' => $newMessageCount,
    'last_id' => $chatLastId
]);
exit;
