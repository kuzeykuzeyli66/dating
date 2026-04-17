<?php
/**
 * DatingTP - Message Controller
 * Mesaj gönderme ve alma
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Core\Validator;
use App\Models\User;
use App\Services\MediaService;
use App\Services\TranslationHelper;

class MessageController
{
    /** @var MediaService */
    private $mediaService;

    public function __construct()
    {
        $this->mediaService = new MediaService();
    }

    /**
     * Mesaj gönder
     * POST /messages
     */
    public function send(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);
        $db = Database::getInstance();

        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'receiver_id' => 'required|integer',
            'message_type' => 'nullable|in:text,photo,audio,video',
            'content' => 'nullable|string|max:160',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $receiverId = (int) $request->input('receiver_id');
        $messageType = $request->input('message_type', 'text');
        $content = $request->input('content', '');

        // Alıcı kontrolü
        $receiver = User::find($receiverId);
        if (!$receiver || $receiver->deleted_at) {
            return Response::notFound('Alıcı bulunamadı');
        }

        if ($userId === $receiverId) {
            return Response::error('Kendinize mesaj gönderemezsiniz', 400);
        }

        // Engel kontrolü (her iki yön)
        $blocked = $db->query(
            "SELECT 1 FROM user_blocks WHERE (blocker_id = ? AND blocked_id = ?) OR (blocker_id = ? AND blocked_id = ?)",
            [$userId, $receiverId, $receiverId, $userId]
        )->fetch();
        if ($blocked) {
            return Response::error('Bu kullanıcıya mesaj gönderemezsiniz', 403);
        }

        // Kredi maliyeti hesapla
        // Canlı Destek (admin/superadmin) mesajları ücretsiz
        $isSupportMessage = in_array($receiver->type, ['admin', 'superadmin']);
        $creditCost = $isSupportMessage ? 0 : $this->getMessageCost($messageType);

        if ($creditCost > 0 && $user->credits < $creditCost) {
            return Response::error("Yetersiz kredi. Mesaj göndermek için $creditCost kredi gerekli.", 402);
        }

        // Medya yükleme (photo, audio veya video ise)
        $mediaPath = null;
        if ($messageType === 'photo' && isset($_FILES['media'])) {
            $result = $this->mediaService->uploadImage(
                $_FILES['media'],
                'messages/' . $userId,
                $userId
            );
            $mediaPath = $result['file_path'];
        } elseif ($messageType === 'audio' && isset($_FILES['media'])) {
            $result = $this->mediaService->uploadAudio(
                $_FILES['media'],
                'messages/' . $userId,
                $userId
            );
            $mediaPath = $result['file_path'];
        } elseif ($messageType === 'video' && isset($_FILES['media'])) {
            $result = $this->mediaService->uploadVideo(
                $_FILES['media'],
                'messages/' . $userId,
                $userId
            );
            $mediaPath = $result['file_path'];
        }

        // Text mesaj için content zorunlu
        if ($messageType === 'text' && empty(trim($content))) {
            return Response::error('Mesaj içeriği boş olamaz', 400);
        }

        try {
            $db->beginTransaction();

            // Sohbet bul veya oluştur
            $conversationId = $this->getOrCreateConversation($userId, $receiverId);

            // Mesaj oluştur
            $db->query("
                INSERT INTO messages 
                (conversation_id, sender_id, receiver_id, message_type, content, media_path, credits_spent, created_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, NOW())
            ", [
                $conversationId,
                $userId,
                $receiverId,
                $messageType,
                $content,
                $mediaPath,
                $creditCost,
            ]);

            $messageId = $db->lastInsertId();

            // Sohbeti güncelle
            $preview = $messageType === 'text'
                ? mb_substr($content, 0, 100)
                : ($messageType === 'photo' ? '📷 Fotoğraf' : '🎤 Sesli mesaj');

            // Hangi kullanıcının unread count'u artacak?
            $user1Id = min($userId, $receiverId);
            $user2Id = max($userId, $receiverId);

            if ($receiverId === $user1Id) {
                $unreadField = 'user1_unread_count = user1_unread_count + 1';
            } else {
                $unreadField = 'user2_unread_count = user2_unread_count + 1';
            }

            $db->query("
                UPDATE conversations 
                SET last_message_id = ?, 
                    last_message_at = NOW(), 
                    last_message_preview = ?,
                    $unreadField,
                    updated_at = NOW()
                WHERE id = ?
            ", [$messageId, $preview, $conversationId]);

            // Kredi düş
            $user->spendCredits($creditCost, 'send_message', $messageId);

            // Push notification gönder
            \App\Services\NotificationService::sendMessageNotification(
                $receiverId,
                $userId,
                $user->nickname,
                $preview,
                $conversationId
            );

            $db->commit();

            // Çeviri: Text mesajlarda Türkçe çeviri kaydet (admin panel için)
            if ($messageType === 'text' && $messageId > 0) {
                try {
                    $detectedLang = TranslationHelper::detectLanguage($content);
                    if ($detectedLang !== 'tr') {
                        TranslationHelper::translate($content, 'tr', (int) $messageId);
                    }
                } catch (\Exception $e) {
                    // Çeviri hatası kritik değil
                }
            }

            // Gönderilen mesajı getir
            $message = $db->query("
                SELECT m.*, u.nickname as sender_nickname, up.profile_photo as sender_photo
                FROM messages m
                LEFT JOIN users u ON u.id = m.sender_id
                LEFT JOIN user_profiles up ON up.user_id = m.sender_id
                WHERE m.id = ?
            ", [$messageId])->fetch();

            return Response::success([
                'message' => $message,
                'conversation_id' => $conversationId,
                'credits_spent' => $creditCost,
                'remaining_credits' => $user->credits,
            ], 'Mesaj gönderildi', 201);

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('Mesaj gönderilemedi: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Sohbetin mesajlarını getir
     * GET /messages/{conversationId}
     */
    public function index(Request $request, int $conversationId): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        // Sohbet yetkisi kontrol
        $conversation = $db->query("
            SELECT * FROM conversations 
            WHERE id = ? AND (user1_id = ? OR user2_id = ?)
        ", [$conversationId, $userId, $userId])->fetch();

        if (!$conversation) {
            return Response::notFound('Sohbet bulunamadı');
        }

        // Sayfalama
        $page = (int) $request->input('page', 1);
        $perPage = (int) $request->input('per_page', 50);
        $offset = ($page - 1) * $perPage;

        // Mesajları getir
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

        $total = $db->query(
            "SELECT COUNT(*) as count FROM messages WHERE conversation_id = ?",
            [$conversationId]
        )->fetch()['count'];

        return Response::success([
            'messages' => array_reverse($messages),
            'pagination' => [
                'current_page' => $page,
                'per_page' => $perPage,
                'total' => $total,
                'total_pages' => ceil($total / $perPage),
            ],
        ]);
    }

    /**
     * Tek mesaj detayı
     * GET /messages/detail/{id}
     */
    public function show(Request $request, int $messageId): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $message = $db->query("
            SELECT m.*, 
                   u.nickname as sender_nickname,
                   up.profile_photo as sender_photo
            FROM messages m
            LEFT JOIN users u ON u.id = m.sender_id
            LEFT JOIN user_profiles up ON up.user_id = m.sender_id
            WHERE m.id = ? AND (m.sender_id = ? OR m.receiver_id = ?)
        ", [$messageId, $userId, $userId])->fetch();

        if (!$message) {
            return Response::notFound('Mesaj bulunamadı');
        }

        return Response::success($message);
    }

    /**
     * Sohbet bul veya oluştur
     */
    private function getOrCreateConversation(int $userId, int $otherUserId): int
    {
        $db = Database::getInstance();

        $user1Id = min($userId, $otherUserId);
        $user2Id = max($userId, $otherUserId);

        $conversation = $db->query("
            SELECT id FROM conversations 
            WHERE user1_id = ? AND user2_id = ?
        ", [$user1Id, $user2Id])->fetch();

        if ($conversation) {
            return $conversation['id'];
        }

        $db->query("
            INSERT INTO conversations (user1_id, user2_id, created_at)
            VALUES (?, ?, NOW())
        ", [$user1Id, $user2Id]);

        return (int) $db->lastInsertId();
    }

    /**
     * Mesaj maliyeti
     */
    private function getMessageCost(string $type): int
    {
        return \App\Services\SettingsService::getMessageCost($type);
    }

    /**
     * Mesaj kilidini aç
     * POST /messages/{id}/unlock
     */
    public function unlock(Request $request, int $messageId): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);
        $db = Database::getInstance();

        try {
            $db->beginTransaction();

            // Mesajı bul
            $message = $db->query("
                SELECT * FROM messages WHERE id = ?
            ", [$messageId])->fetch();

            if (!$message) {
                return Response::notFound('Mesaj bulunamadı');
            }

            // Zaten açık mı?
            if (!$message['is_locked']) {
                $db->rollback();
                return Response::success(['message' => 'Mesaj zaten açık'], 'Mesaj zaten açık');
            }

            // Daha önce satın alınmış mı?
            $alreadyUnlocked = $db->query("
                SELECT 1 FROM unlocked_messages 
                WHERE user_id = ? AND message_id = ?
            ", [$userId, $messageId])->fetch();

            if ($alreadyUnlocked) {
                $db->rollback();
                return Response::success(['remaining_credits' => $user->credits], 'Bu mesajı zaten açmışsınız');
            }

            $unlockPrice = (int) $message['unlock_price'];

            // Kredi kontrolü
            if ($user->credits < $unlockPrice) {
                $db->rollback();
                return Response::error("Yetersiz kredi. Gerekli: $unlockPrice, Mevcut: {$user->credits}", 402);
            }

            // Kredi düş
            try {
                $user->spendCredits($unlockPrice, 'unlock_message', $messageId);
            } catch (\Exception $e) {
                $db->rollback();
                return Response::error($e->getMessage(), 400);
            }

            // Kayıt ekle
            $db->query("
                INSERT INTO unlocked_messages (user_id, message_id, price_paid, unlocked_at)
                VALUES (?, ?, ?, NOW())
            ", [$userId, $messageId, $unlockPrice]);

            $db->commit();

            return Response::success([
                'remaining_credits' => $user->credits,
                'message_id' => $messageId
            ], 'Mesaj kilidi açıldı');

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('İşlem başarısız: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Bildirim oluştur
     */
    private function createNotification(
        int $userId,
        string $type,
        string $title,
        string $body,
        ?int $referenceId = null
    ): void {
        try {
            Database::getInstance()->query("
                INSERT INTO notifications 
                (user_id, type, title, body, reference_type, reference_id, created_at)
                VALUES (?, ?, ?, ?, 'message', ?, NOW())
            ", [$userId, $type, $title, $body, $referenceId]);
        } catch (\Exception $e) {
            // Bildirim hatası ana işlemi durdurmasın
        }
    }
}
