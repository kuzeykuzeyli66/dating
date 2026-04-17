<?php
/**
 * DatingTP - Conversation Controller
 * Sohbet/konuşma yönetimi
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Models\User;

class ConversationController
{
    /**
     * Kullanıcının tüm sohbetlerini getir
     * GET /conversations
     */
    public function index(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        // Sohbetleri getir (son mesaja göre sıralı)
        $stmt = $db->query("
            SELECT
                c.*,
                CASE
                    WHEN c.user1_id = ? THEN c.user2_id
                    ELSE c.user1_id
                END as other_user_id,
                CASE
                    WHEN c.user1_id = ? THEN c.user1_unread_count
                    ELSE c.user2_unread_count
                END as unread_count,
                u.nickname as other_nickname,
                u.is_online as other_is_online,
                u.gender as other_gender,
                u.type as other_type,
                COALESCE(up.profile_photo, um.file_path) as other_profile_photo
            FROM conversations c
            LEFT JOIN users u ON u.id = CASE
                WHEN c.user1_id = ? THEN c.user2_id
                ELSE c.user1_id
            END
            LEFT JOIN user_profiles up ON up.user_id = u.id
            LEFT JOIN (
                SELECT user_id, file_path FROM user_media
                WHERE is_profile_photo = 1
                GROUP BY user_id
            ) um ON um.user_id = u.id
            WHERE (c.user1_id = ? OR c.user2_id = ?)
                AND u.deleted_at IS NULL
            ORDER BY c.last_message_at DESC
        ", [$userId, $userId, $userId, $userId, $userId]);

        $conversations = $stmt->fetchAll();

        // Toplam okunmamış sayısı
        $totalUnread = array_sum(array_column($conversations, 'unread_count'));

        return Response::success([
            'conversations' => $conversations,
            'total_unread' => $totalUnread,
        ]);
    }

    /**
     * Sohbet detayını getir (mesajlarla)
     * GET /conversations/{id}
     */
    public function show(Request $request, int $conversationId): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        // Sohbeti getir
        $conversation = $db->query("
            SELECT c.*,
                CASE 
                    WHEN c.user1_id = ? THEN c.user2_id 
                    ELSE c.user1_id 
                END as other_user_id
            FROM conversations c
            WHERE c.id = ? AND (c.user1_id = ? OR c.user2_id = ?)
        ", [$userId, $conversationId, $userId, $userId])->fetch();

        if (!$conversation) {
            return Response::notFound('Sohbet bulunamadı');
        }

        // Karşı tarafın bilgilerini getir (profile_photo user_profiles veya user_media'dan)
        $otherUser = $db->query("
            SELECT u.id, u.nickname, u.is_online, u.gender, u.type, u.last_online_at,
                   COALESCE(up.profile_photo, um.file_path) as profile_photo
            FROM users u
            LEFT JOIN user_profiles up ON up.user_id = u.id
            LEFT JOIN (
                SELECT user_id, file_path FROM user_media
                WHERE is_profile_photo = 1
                GROUP BY user_id
            ) um ON um.user_id = u.id
            WHERE u.id = ?
        ", [$conversation['other_user_id']])->fetch();

        // Sayfalama parametreleri
        $page = (int) $request->input('page', 1);
        $perPage = (int) $request->input('per_page', 50);
        $offset = ($page - 1) * $perPage;

        // Mesajları getir (en yeniden eskiye)
        $messages = $db->query("
            SELECT m.*,
                   u.nickname as sender_nickname,
                   up.profile_photo as sender_photo
            FROM messages m
            LEFT JOIN users u ON u.id = m.sender_id
            LEFT JOIN user_profiles up ON up.user_id = m.sender_id
            WHERE m.conversation_id = ?
            ORDER BY m.created_at DESC
            LIMIT ? OFFSET ?
        ", [$conversationId, $perPage, $offset])->fetchAll();

        // Toplam mesaj sayısı
        $totalMessages = $db->query(
            "SELECT COUNT(*) as count FROM messages WHERE conversation_id = ?",
            [$conversationId]
        )->fetch()['count'];

        return Response::success([
            'conversation' => $conversation,
            'other_user' => $otherUser,
            'messages' => array_reverse($messages), // Eski'den yeniye
            'pagination' => [
                'current_page' => $page,
                'per_page' => $perPage,
                'total' => $totalMessages,
                'total_pages' => ceil($totalMessages / $perPage),
            ],
        ]);
    }

    /**
     * Belirli kullanıcıyla sohbet başlat veya getir
     * POST /conversations
     */
    public function create(Request $request): Response
    {
        $userId = $request->getUserId();
        $otherUserId = (int) $request->input('user_id');
        $db = Database::getInstance();

        if ($userId === $otherUserId) {
            return Response::error('Kendinizle sohbet başlatamazsınız', 400);
        }

        // Karşı kullanıcı mevcut mu?
        $otherUser = User::find($otherUserId);
        if (!$otherUser || $otherUser->deleted_at) {
            return Response::notFound('Kullanıcı bulunamadı');
        }

        // Mevcut sohbet var mı kontrol et
        $existingConversation = $this->findConversation($userId, $otherUserId);

        if ($existingConversation) {
            // Other user bilgilerini ekle
            $existingConversation['other_user_id'] = $otherUserId;
            $existingConversation['other_nickname'] = $otherUser->nickname;
            $existingConversation['other_is_online'] = $otherUser->is_online;
            $existingConversation['other_gender'] = $otherUser->gender;
            $existingConversation['other_type'] = $otherUser->type;

            // Profile photo al (user_profiles veya user_media'dan)
            $photoData = $db->query("
                SELECT COALESCE(up.profile_photo, um.file_path) as profile_photo
                FROM users u
                LEFT JOIN user_profiles up ON up.user_id = u.id
                LEFT JOIN (
                    SELECT user_id, file_path FROM user_media
                    WHERE is_profile_photo = 1
                    GROUP BY user_id
                ) um ON um.user_id = u.id
                WHERE u.id = ?
            ", [$otherUserId])->fetch();
            $existingConversation['other_profile_photo'] = $photoData['profile_photo'] ?? null;

            return Response::success([
                'conversation' => $existingConversation,
                'created' => false,
            ], 'Mevcut sohbet bulundu');
        }

        // Yeni sohbet oluştur (küçük ID her zaman user1)
        $user1Id = min($userId, $otherUserId);
        $user2Id = max($userId, $otherUserId);

        $db->query("
            INSERT INTO conversations (user1_id, user2_id, created_at, updated_at)
            VALUES (?, ?, NOW(), NOW())
        ", [$user1Id, $user2Id]);

        $conversationId = $db->lastInsertId();

        $newConversation = $db->query(
            "SELECT * FROM conversations WHERE id = ?",
            [$conversationId]
        )->fetch();

        // Other user bilgilerini ekle
        $newConversation['other_user_id'] = $otherUserId;
        $newConversation['other_nickname'] = $otherUser->nickname;
        $newConversation['other_is_online'] = $otherUser->is_online;
        $newConversation['other_gender'] = $otherUser->gender;
        $newConversation['other_type'] = $otherUser->type;

        // Profile photo al (user_profiles veya user_media'dan)
        $photoData = $db->query("
            SELECT COALESCE(up.profile_photo, um.file_path) as profile_photo
            FROM users u
            LEFT JOIN user_profiles up ON up.user_id = u.id
            LEFT JOIN (
                SELECT user_id, file_path FROM user_media
                WHERE is_profile_photo = 1
                GROUP BY user_id
            ) um ON um.user_id = u.id
            WHERE u.id = ?
        ", [$otherUserId])->fetch();
        $newConversation['other_profile_photo'] = $photoData['profile_photo'] ?? null;

        return Response::success([
            'conversation' => $newConversation,
            'created' => true,
        ], 'Sohbet oluşturuldu', 201);
    }

    /**
     * Mesajları okundu işaretle
     * PUT /conversations/{id}/read
     */
    public function markAsRead(Request $request, int $conversationId): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        // Sohbeti kontrol et
        $conversation = $db->query("
            SELECT * FROM conversations 
            WHERE id = ? AND (user1_id = ? OR user2_id = ?)
        ", [$conversationId, $userId, $userId])->fetch();

        if (!$conversation) {
            return Response::notFound('Sohbet bulunamadı');
        }

        // Okunmamış mesajları okundu yap
        $db->query("
            UPDATE messages 
            SET is_read = 1, read_at = NOW()
            WHERE conversation_id = ? AND receiver_id = ? AND is_read = 0
        ", [$conversationId, $userId]);

        // Okunmamış sayacını sıfırla
        if ($conversation['user1_id'] == $userId) {
            $db->query(
                "UPDATE conversations SET user1_unread_count = 0 WHERE id = ?",
                [$conversationId]
            );
        } else {
            $db->query(
                "UPDATE conversations SET user2_unread_count = 0 WHERE id = ?",
                [$conversationId]
            );
        }

        return Response::success(null, 'Mesajlar okundu işaretlendi');
    }

    /**
     * İki kullanıcı arasındaki sohbeti bul
     */
    private function findConversation(int $userId1, int $userId2): ?array
    {
        $db = Database::getInstance();

        $user1 = min($userId1, $userId2);
        $user2 = max($userId1, $userId2);

        $conversation = $db->query("
            SELECT * FROM conversations 
            WHERE user1_id = ? AND user2_id = ?
        ", [$user1, $user2])->fetch();

        return $conversation ?: null;
    }

    /**
     * Sohbeti sil
     * DELETE /conversations/{id}
     */
    public function delete(Request $request, int $conversationId): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        // Sohbet kontrolü
        $conversation = $db->query("
            SELECT * FROM conversations 
            WHERE id = ? AND (user1_id = ? OR user2_id = ?)
        ", [$conversationId, $userId, $userId])->fetch();

        if (!$conversation) {
            return Response::notFound('Sohbet bulunamadı');
        }

        try {
            $db->beginTransaction();

            // Önce mesajları sil
            $db->query("DELETE FROM messages WHERE conversation_id = ?", [$conversationId]);

            // Sonra sohbeti sil
            $db->query("DELETE FROM conversations WHERE id = ?", [$conversationId]);

            $db->commit();

            return Response::success(null, 'Sohbet silindi');

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('Sohbet silinemedi: ' . $e->getMessage(), 500);
        }
    }
}
