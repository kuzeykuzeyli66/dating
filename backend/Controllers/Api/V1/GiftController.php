<?php
/**
 * DatingTP - Gift Controller (ROBUST / ERROR TOLERANT VERSION)
 * 
 * Bu versiyon, 'sent_gifts' tablosunda oluşabilecek sorunların (sütun eksikliği, vb.)
 * hediye gönderme sürecini engellemesine İZİN VERMEZ.
 * Mesaj iletildiği sürece işlem başarılı sayılır.
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Services\SettingsService;
use App\Services\NotificationService;

class GiftController
{
    /**
     * Hediye kataloğunu listele
     */
    public function catalog(Request $request): Response
    {
        try {
            $db = Database::getInstance();
            // Basit ve güvenli katalog sorgusu
            $gifts = $db->query("SELECT * FROM gifts WHERE is_active = 1 ORDER BY credit_cost ASC")->fetchAll();

            $formattedGifts = [];
            $baseUrl = rtrim($_ENV['APP_URL'] ?? '', '/');

            foreach ($gifts as $gift) {
                // Animasyon URL oluştur
                $animUrl = null;
                if (!empty($gift['icon_path'])) {
                    $animUrl = "{$baseUrl}/admin/serve_media.php?path=gifts/{$gift['icon_path']}";
                }

                $formattedGifts[] = [
                    'id' => $gift['id'],
                    'name' => $gift['name'],
                    'name_en' => $gift['name_en'] ?? $gift['name'],
                    'emoji' => $gift['emoji'] ?? '🎁',
                    'animation_type' => $gift['animation_type'] ?? 'png',
                    'animation_file' => $gift['icon_path'],
                    'animation_url' => $animUrl,
                    'credits_cost' => (int) $gift['credit_cost'],
                    'category' => 'general',
                    'is_animated' => ($gift['animation_type'] ?? 'png') !== 'png' ? 1 : 0
                ];
            }

            return Response::success([
                'categories' => [['category' => 'general', 'category_name' => 'Genel']],
                'gifts' => $formattedGifts,
            ]);
        } catch (\Exception $e) {
            // Katalog hatası kritik değildir, boş liste dön
            return Response::success([
                'categories' => [],
                'gifts' => [],
            ]);
        }
    }

    /**
     * Hediye gönder (Hata Toleranslı)
     */
    public function send(Request $request): Response
    {
        // Global Hata Yakalama
        try {
            $userId = $request->getUserId();
            $db = Database::getInstance();

            $receiverId = (int) $request->input('receiver_id');
            $giftItemId = (int) $request->input('gift_item_id');
            $conversationId = (int) $request->input('conversation_id');

            // --- 1. Validasyon ---
            if (!$receiverId || $receiverId === $userId)
                return Response::error('Geçersiz alıcı', 400);
            if (!$giftItemId)
                return Response::error('Hediye seçilmedi', 400);

            // Engel kontrolü
            $blocked = $db->query(
                "SELECT 1 FROM user_blocks WHERE (blocker_id = ? AND blocked_id = ?) OR (blocker_id = ? AND blocked_id = ?)",
                [$userId, $receiverId, $receiverId, $userId]
            )->fetch();
            if ($blocked) {
                return Response::error('Bu kullanıcıya hediye gönderemezsiniz', 403);
            }

            // --- 2. Veri Hazırlığı ---
            $userRow = $db->query("SELECT credits FROM users WHERE id = ?", [$userId])->fetch();
            if (!$userRow)
                return Response::error('Kullanıcı bulunamadı', 404);
            $userCredits = (int) $userRow['credits'];

            $giftItem = $db->query("SELECT * FROM gifts WHERE id = ?", [$giftItemId])->fetch();
            if (!$giftItem)
                return Response::notFound('Hediye bulunamadı');
            $cost = (int) $giftItem['credit_cost'];

            if ($userCredits < $cost)
                return Response::error("Yetersiz kredi ($cost gerekli)", 402);

            // --- 3. İşlem Başlangıcı ---
            $db->beginTransaction();

            // A. Krediyi Düş
            $db->query("UPDATE users SET credits = credits - ? WHERE id = ?", [$cost, $userId]);

            // B. Alıcıya Kredi Ekle (Bot değilse)
            $commissionPercent = SettingsService::getGiftSetting('commission_percent');
            $commission = (int) floor($cost * $commissionPercent / 100);
            $receiverAmount = $cost - $commission;

            $receiverRow = $db->query("SELECT type FROM users WHERE id = ?", [$receiverId])->fetch();
            if ($receiverRow && $receiverRow['type'] !== 'bot') {
                $db->query("UPDATE users SET credits = credits + ? WHERE id = ?", [$receiverAmount, $receiverId]);
            }

            // C. sent_gifts Tablosuna Yaz (HATA YUTULACAK)
            $sentGiftLastId = 0;
            try {
                $giftName = $giftItem['name'] ?? 'Hediye';
                $giftEmoji = $giftItem['emoji'] ?? '🎁';
                $db->query("
                    INSERT INTO sent_gifts
                    (gift_item_id, gift_id, sender_id, receiver_id, gift_name, gift_emoji, credits_sent, credits_spent, credits_received, commission, created_at)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())
                ", [$giftItemId, $giftItemId, $userId, $receiverId, $giftName, $giftEmoji, $cost, $cost, $receiverAmount, $commission]);
                $sentGiftLastId = $db->lastInsertId();
            } catch (\Exception $e) {
                error_log("SentGifts Error: " . $e->getMessage());
            }

            // D. Conversation bul veya oluştur
            if ($conversationId <= 0) {
                $user1Id = min($userId, $receiverId);
                $user2Id = max($userId, $receiverId);

                $conv = $db->query(
                    "SELECT id FROM conversations WHERE user1_id = ? AND user2_id = ?",
                    [$user1Id, $user2Id]
                )->fetch();

                if ($conv) {
                    $conversationId = (int) $conv['id'];
                } else {
                    $db->query(
                        "INSERT INTO conversations (user1_id, user2_id, created_at) VALUES (?, ?, NOW())",
                        [$user1Id, $user2Id]
                    );
                    $conversationId = (int) $db->lastInsertId();
                }
            }

            // E. Mesaj Oluştur
            $content = $giftItem['name'] ?? 'Hediye';
            $preview = '🎁 ' . $content;

            $db->query("
                INSERT INTO messages
                (conversation_id, sender_id, receiver_id, message_type, content, credits_spent, created_at)
                VALUES (?, ?, ?, 'gift', ?, ?, NOW())
            ", [$conversationId, $userId, $receiverId, $content, $cost]);

            $messageId = (int) $db->lastInsertId();

            // Sohbet güncelle (unread count dahil)
            $user1Id = min($userId, $receiverId);
            $unreadField = ($receiverId === $user1Id)
                ? 'user1_unread_count = user1_unread_count + 1'
                : 'user2_unread_count = user2_unread_count + 1';

            $db->query("
                UPDATE conversations
                SET last_message_id = ?,
                    last_message_at = NOW(),
                    last_message_preview = ?,
                    $unreadField,
                    updated_at = NOW()
                WHERE id = ?
            ", [$messageId, $preview, $conversationId]);

            // --- 4. Başarı ---
            $db->commit();

            // Push notification gönder
            try {
                $senderRow = $db->query("SELECT nickname FROM users WHERE id = ?", [$userId])->fetch();
                $senderNickname = $senderRow['nickname'] ?? 'Birisi';
                NotificationService::sendGiftNotification(
                    $receiverId, $userId, $senderNickname, $giftItem['name'] ?? 'Hediye'
                );
            } catch (\Exception $e) {
                error_log("Gift notification error: " . $e->getMessage());
            }

            return Response::success([
                'status' => 'success',
                'gift_id' => $sentGiftLastId,
                'message_id' => $messageId,
                'remaining_credits' => $userCredits - $cost,
                'message' => 'Hediye başarıyla gönderildi'
            ]);

        } catch (\Exception $e) {
            // Sadece kritik hatalarda rollback yap
            if (isset($db)) {
                try {
                    $db->rollback();
                } catch (\Exception $x) {
                }
            }

            // Gerçek hatayı göster
            return Response::error([
                'message' => 'Kritik hata oluştu',
                'debug' => $e->getMessage(),
                'file' => $e->getFile()
            ], 500);
        }
    }

    // Placeholder metodlar
    public function sent(Request $request): Response
    {
        return Response::success([]);
    }
    public function received(Request $request): Response
    {
        return Response::success([]);
    }
}
