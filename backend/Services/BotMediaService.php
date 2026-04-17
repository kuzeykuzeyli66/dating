<?php
/**
 * DatingTP - Bot Media Service
 * Bot mesaj medyalarını seçer ve tekrar gönderimini engeller
 */

namespace App\Services;

use App\Core\Database;

class BotMediaService
{
    /**
     * Bot için müşteriye daha önce gönderilmemiş bir medya seç
     * 
     * @param int $botId Bot ID
     * @param int $customerId Müşteri ID
     * @param string $mediaType Medya tipi (photo_message, video_message, audio_message)
     * @return array|null Seçilen medya veya null
     */
    public static function getUnsentMedia(int $botId, int $customerId, string $mediaType): ?array
    {
        $db = Database::getInstance();

        // Bu müşteriye gönderilmemiş bir medya bul
        $media = $db->query("
            SELECT bm.* FROM bot_media bm
            WHERE bm.bot_id = ? 
            AND bm.media_type = ?
            AND bm.id NOT IN (
                SELECT media_id FROM bot_sent_messages 
                WHERE bot_id = ? AND customer_id = ?
            )
            ORDER BY RAND()
            LIMIT 1
        ", [$botId, $mediaType, $botId, $customerId])->fetch();

        // Eğer tüm medyalar gönderildiyse, null dön (bot mesaj gönderemez)
        if (!$media) {
            return null;
        }

        return $media;
    }

    /**
     * Gönderilen medyayı kaydet (bir daha gönderilmesin)
     */
    public static function markMediaAsSent(int $botId, int $customerId, int $mediaId, string $messageType): void
    {
        $db = Database::getInstance();

        $db->query("
            INSERT IGNORE INTO bot_sent_messages (bot_id, customer_id, media_id, message_type, sent_at)
            VALUES (?, ?, ?, ?, NOW())
        ", [$botId, $customerId, $mediaId, $messageType]);
    }

    /**
     * Bot için kalan gönderilmemiş medya sayısını getir
     */
    public static function getRemainingMediaCount(int $botId, int $customerId, string $mediaType): int
    {
        $db = Database::getInstance();

        $count = $db->query("
            SELECT COUNT(*) as remaining FROM bot_media bm
            WHERE bm.bot_id = ? 
            AND bm.media_type = ?
            AND bm.id NOT IN (
                SELECT media_id FROM bot_sent_messages 
                WHERE bot_id = ? AND customer_id = ?
            )
        ", [$botId, $mediaType, $botId, $customerId])->fetch()['remaining'];

        return (int) $count;
    }

    /**
     * Bot profilinde arama ikonu gösterilmeli mi?
     */
    public static function hasCallMedia(int $botId, string $callType): bool
    {
        $db = Database::getInstance();

        $count = $db->query(
            "SELECT COUNT(*) as c FROM bot_media WHERE bot_id = ? AND media_type = ?",
            [$botId, $callType]
        )->fetch()['c'];

        return $count > 0;
    }

    /**
     * Müşteri bu botu daha önce aramış mı?
     */
    public static function hasCalledBefore(int $botId, int $customerId, string $callType): bool
    {
        $db = Database::getInstance();

        $block = $db->query(
            "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = ? AND is_blocked = 1",
            [$botId, $customerId, $callType]
        )->fetch();

        return $block !== false;
    }

    /**
     * Bot'un ilginç hikayesini getir (preview limit ile)
     */
    public static function getInterestingStory(int $botId, bool $fullAccess = false): array
    {
        $db = Database::getInstance();

        $profile = $db->query(
            "SELECT interesting_story, story_preview_length FROM user_profiles WHERE user_id = ?",
            [$botId]
        )->fetch();

        if (!$profile || empty($profile['interesting_story'])) {
            return [
                'story' => null,
                'preview' => null,
                'has_more' => false,
                'total_length' => 0,
            ];
        }

        $story = $profile['interesting_story'];
        $previewLength = (int) ($profile['story_preview_length'] ?? 350);
        $totalLength = mb_strlen($story);
        $hasMore = $totalLength > $previewLength;

        if ($fullAccess) {
            return [
                'story' => $story,
                'preview' => null,
                'has_more' => false,
                'total_length' => $totalLength,
            ];
        }

        return [
            'story' => null,
            'preview' => mb_substr($story, 0, $previewLength),
            'has_more' => $hasMore,
            'total_length' => $totalLength,
            'remaining_chars' => $hasMore ? $totalLength - $previewLength : 0,
        ];
    }
}
