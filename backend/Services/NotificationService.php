<?php
/**
 * DatingTP - Notification Service
 * In-app notifications ve push notification yönetimi
 */

namespace App\Services;

use App\Core\Database;
use App\Services\TranslationHelper;

class NotificationService
{
    /**
     * Bildirim oluştur, kaydet ve push gönder
     */
    public static function create(
        int $userId,
        string $type,
        string $title,
        string $body,
        array $data = [],
        string $priority = 'normal'
    ): bool {
        $db = Database::getInstance();

        try {
            // 1. In-app notification olarak kaydet
            $db->query("
                INSERT INTO notifications (user_id, type, title, body, data, priority, created_at)
                VALUES (?, ?, ?, ?, ?, ?, NOW())
            ", [$userId, $type, $title, $body, json_encode($data), $priority]);

            $notificationId = $db->lastInsertId();

            // 2. Push notification gönder
            $fcmService = new FCMService();
            $pushSent = $fcmService->sendToUser($userId, $title, $body, array_merge($data, [
                'notification_id' => $notificationId,
                'type' => $type,
            ]), $priority);

            // 3. Push gönderim durumunu güncelle
            if ($pushSent) {
                $db->query("
                    UPDATE notifications 
                    SET push_sent = 1, push_sent_at = NOW() 
                    WHERE id = ?
                ", [$notificationId]);
            }

            return true;

        } catch (\Exception $e) {
            self::logError("Notification create error: " . $e->getMessage());
            return false;
        }
    }

    /**
     * Eşleşme bildirimi gönder
     */
    public static function sendMatchNotification(int $userId, int $matchedUserId, string $matchedUserNickname): void
    {
        self::create(
            $userId,
            'match',
            '🎉 Yeni Eşleşme!',
            "{$matchedUserNickname} ile eşleştin! Hemen sohbete başla.",
            [
                'matched_user_id' => (string) $matchedUserId,
                'screen' => 'match_detail',
            ],
            'high'
        );
    }

    /**
     * Yeni mesaj bildirimi gönder
     * Alıcının diline göre mesaj preview'ını çevirir
     */
    public static function sendMessageNotification(
        int $receiverId,
        int $senderId,
        string $senderNickname,
        string $messagePreview,
        int $conversationId
    ): void {
        // Alıcının dilini kontrol et, mesajı çevir
        $translatedPreview = $messagePreview;
        try {
            $db = Database::getInstance();
            $receiver = $db->query(
                "SELECT language_code FROM users WHERE id = ?",
                [$receiverId]
            )->fetch();
            $receiverLang = $receiver['language_code'] ?? 'tr';

            if ($receiverLang !== 'tr') {
                // Mesaj Türkçe ise alıcının diline çevir
                $detectedLang = TranslationHelper::detectLanguage($messagePreview);
                if ($detectedLang === 'tr') {
                    $translated = TranslationHelper::translate($messagePreview, $receiverLang);
                    if ($translated && $translated !== $messagePreview) {
                        $translatedPreview = $translated;
                    }
                }
            } else {
                // Alıcı Türkçe, mesaj yabancı dildeyse Türkçeye çevir
                $detectedLang = TranslationHelper::detectLanguage($messagePreview);
                if ($detectedLang !== 'tr') {
                    $translated = TranslationHelper::translate($messagePreview, 'tr');
                    if ($translated && $translated !== $messagePreview) {
                        $translatedPreview = $translated;
                    }
                }
            }
        } catch (\Exception $e) {
            // Çeviri hatası kritik değil, orijinal mesajı gönder
        }

        self::create(
            $receiverId,
            'message',
            "💬 {$senderNickname}",
            $translatedPreview,
            [
                'sender_id' => (string) $senderId,
                'conversation_id' => (string) $conversationId,
                'screen' => 'chat',
            ],
            'high'
        );
    }

    /**
     * Beğeni bildirimi gönder
     */
    public static function sendLikeNotification(int $userId, int $likerId, string $likerNickname, string $likeType = 'like'): void
    {
        $title = $likeType === 'super_like' ? '⭐ Süper Beğeni!' : '❤️ Birisi seni beğendi!';
        $body = $likeType === 'super_like'
            ? "{$likerNickname} sana süper beğeni gönderdi!"
            : "{$likerNickname} seni beğendi. Karşılık ver!";

        self::create(
            $userId,
            'like',
            $title,
            $body,
            [
                'liker_id' => (string) $likerId,
                'like_type' => $likeType,
                'screen' => 'likes',
            ],
            'high'
        );
    }

    /**
     * Hediye bildirimi gönder
     */
    public static function sendGiftNotification(int $receiverId, int $senderId, string $senderNickname, string $giftName): void
    {
        self::create(
            $receiverId,
            'gift',
            '🎁 Hediye Aldın!',
            "{$senderNickname} sana {$giftName} gönderdi.",
            [
                'sender_id' => (string) $senderId,
                'gift_name' => $giftName,
                'screen' => 'profile',
            ],
            'normal'
        );
    }

    /**
     * Görüntülü arama bildirimi gönder
     */
    public static function sendVideoCallNotification(int $receiverId, int $callerId, string $callerNickname, int $callId): void
    {
        self::create(
            $receiverId,
            'video_call',
            '📹 Görüntülü Arama',
            "{$callerNickname} seni arıyor...",
            [
                'caller_id' => (string) $callerId,
                'call_id' => (string) $callId,
                'screen' => 'video_call',
            ],
            'high'
        );
    }

    /**
     * Sesli arama bildirimi gönder
     */
    public static function sendAudioCallNotification(int $receiverId, int $callerId, string $callerNickname, int $callId): void
    {
        self::create(
            $receiverId,
            'audio_call',
            '📞 Sesli Arama',
            "{$callerNickname} seni arıyor...",
            [
                'caller_id' => (string) $callerId,
                'call_id' => (string) $callId,
                'screen' => 'audio_call',
            ],
            'high'
        );
    }

    /**
     * Profil görüntüleme bildirimi gönder
     */
    public static function sendProfileViewNotification(int $userId, int $viewerId, string $viewerNickname): void
    {
        self::create(
            $userId,
            'profile_view',
            "👀 {$viewerNickname}",
            "Profilini görüntüledi!",
            [
                'viewer_id' => (string) $viewerId,
                'screen' => 'profile',
            ],
            'normal'
        );
    }

    /**
     * Story paylaşımı bildirimi gönder
     */
    public static function sendStoryNotification(int $userId, int $storyOwnerId, string $ownerNickname): void
    {
        self::create(
            $userId,
            'story',
            '📸 Yeni Hikaye!',
            "{$ownerNickname} yeni bir hikaye paylaştı.",
            [
                'story_owner_id' => (string) $storyOwnerId,
                'screen' => 'stories',
            ],
            'normal'
        );
    }

    /**
     * Kredi kazanma bildirimi gönder
     */
    public static function sendCreditEarnedNotification(int $userId, int $amount, string $reason = 'purchase'): void
    {
        self::create(
            $userId,
            'credit_earned',
            '💎 Kredi Kazandın!',
            "+{$amount} kredi hesabına eklendi.",
            [
                'amount' => (string) $amount,
                'reason' => $reason,
                'screen' => 'credits',
            ],
            'low'
        );
    }

    /**
     * Kredi düşük uyarısı gönder
     */
    public static function sendLowCreditWarning(int $userId, int $currentCredits): void
    {
        self::create(
            $userId,
            'low_credit',
            '⚠️ Kredi Azaldı',
            "Kredi yükle ve sohbete devam et! (Kalan: {$currentCredits})",
            [
                'current_credits' => (string) $currentCredits,
                'screen' => 'credits',
            ],
            'normal'
        );
    }

    /**
     * Admin duyurusu gönder
     */
    public static function sendAdminBroadcast(int $userId, string $title, string $body, array $data = []): void
    {
        self::create(
            $userId,
            'admin_broadcast',
            $title,
            $body,
            array_merge($data, ['screen' => 'home']),
            'normal'
        );
    }

    /**
     * Kullanıcının okunmamış bildirim sayısını al
     */
    public static function getUnreadCount(int $userId): int
    {
        $db = Database::getInstance();
        $result = $db->query(
            "SELECT COUNT(*) as count FROM notifications WHERE user_id = ? AND is_read = 0",
            [$userId]
        )->fetch();

        return (int) $result['count'];
    }

    /**
     * Bildirimi okundu olarak işaretle
     */
    public static function markAsRead(int $notificationId, int $userId): bool
    {
        $db = Database::getInstance();
        $stmt = $db->query(
            "UPDATE notifications SET is_read = 1, read_at = NOW() WHERE id = ? AND user_id = ?",
            [$notificationId, $userId]
        );

        return $stmt->rowCount() > 0;
    }

    /**
     * Tüm bildirimleri okundu işaretle
     */
    public static function markAllAsRead(int $userId): bool
    {
        $db = Database::getInstance();
        $stmt = $db->query(
            "UPDATE notifications SET is_read = 1, read_at = NOW() WHERE user_id = ? AND is_read = 0",
            [$userId]
        );

        return $stmt->rowCount() > 0;
    }

    /**
     * Hata logla
     */
    private static function logError(string $message): void
    {
        $logFile = __DIR__ . '/../logs/notification_errors.log';
        $logDir = dirname($logFile);

        if (!is_dir($logDir)) {
            mkdir($logDir, 0755, true);
        }

        $logMessage = '[' . date('Y-m-d H:i:s') . '] ' . $message . PHP_EOL;
        file_put_contents($logFile, $logMessage, FILE_APPEND);
    }
}
