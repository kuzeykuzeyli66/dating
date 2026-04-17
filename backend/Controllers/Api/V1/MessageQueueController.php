<?php
/**
 * DatingTP - Message Queue Controller
 * Admin tarafından bot mesajları gönderme
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Core\Validator;

class MessageQueueController
{
    /**
     * Kuyrukta bekleyen mesajları listele
     * GET /admin/messages/queue
     */
    public function index(Request $request): Response
    {
        $db = Database::getInstance();

        $page = (int) $request->input('page', 1);
        $perPage = (int) $request->input('per_page', 20);
        $offset = ($page - 1) * $perPage;

        $status = $request->input('status'); // pending, sent, failed

        $where = "WHERE 1=1";
        $params = [];

        if ($status && in_array($status, ['pending', 'sent', 'failed'])) {
            $where .= " AND mq.status = ?";
            $params[] = $status;
        }

        $messages = $db->query("
            SELECT mq.*,
                   bot.nickname as bot_nickname,
                   customer.nickname as customer_nickname
            FROM message_queue mq
            LEFT JOIN users bot ON bot.id = mq.bot_id
            LEFT JOIN users customer ON customer.id = mq.customer_id
            $where
            ORDER BY mq.created_at DESC
            LIMIT ? OFFSET ?
        ", array_merge($params, [$perPage, $offset]))->fetchAll();

        $total = $db->query(
            "SELECT COUNT(*) as count FROM message_queue mq $where",
            $params
        )->fetch()['count'];

        // İstatistikler
        $stats = $db->query("
            SELECT 
                SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) as pending,
                SUM(CASE WHEN status = 'sent' THEN 1 ELSE 0 END) as sent,
                SUM(CASE WHEN status = 'failed' THEN 1 ELSE 0 END) as failed
            FROM message_queue
        ")->fetch();

        return Response::success([
            'messages' => $messages,
            'stats' => [
                'pending' => (int) ($stats['pending'] ?? 0),
                'sent' => (int) ($stats['sent'] ?? 0),
                'failed' => (int) ($stats['failed'] ?? 0),
            ],
            'pagination' => [
                'current_page' => $page,
                'per_page' => $perPage,
                'total' => $total,
                'total_pages' => ceil($total / $perPage),
            ],
        ]);
    }

    /**
     * Bot olarak mesaj gönder
     * POST /admin/messages/send
     */
    public function send(Request $request): Response
    {
        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'bot_id' => 'required|integer',
            'customer_id' => 'required|integer',
            'content' => 'required|string|max:1000',
            'message_type' => 'in:text,photo,audio',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $botId = (int) $request->input('bot_id');
        $customerId = (int) $request->input('customer_id');
        $content = $request->input('content');
        $messageType = $request->input('message_type', 'text');

        $db = Database::getInstance();

        // Bot kontrolü
        $bot = $db->query(
            "SELECT * FROM users WHERE id = ? AND type = 'bot'",
            [$botId]
        )->fetch();

        if (!$bot) {
            return Response::notFound('Bot bulunamadı');
        }

        // Müşteri kontrolü
        $customer = $db->query(
            "SELECT * FROM users WHERE id = ? AND type = 'customer'",
            [$customerId]
        )->fetch();

        if (!$customer) {
            return Response::notFound('Müşteri bulunamadı');
        }

        try {
            $db->beginTransaction();

            // Sohbet var mı kontrol et, yoksa oluştur
            $user1 = min($botId, $customerId);
            $user2 = max($botId, $customerId);

            $conversation = $db->query("
                SELECT * FROM conversations 
                WHERE user1_id = ? AND user2_id = ?
            ", [$user1, $user2])->fetch();

            if (!$conversation) {
                $db->query("
                    INSERT INTO conversations (user1_id, user2_id, created_at)
                    VALUES (?, ?, NOW())
                ", [$user1, $user2]);
                $conversationId = $db->lastInsertId();
            } else {
                $conversationId = $conversation['id'];
            }

            // Mesaj oluştur
            $db->query("
                INSERT INTO messages 
                (conversation_id, sender_id, receiver_id, message_type, content, created_at)
                VALUES (?, ?, ?, ?, ?, NOW())
            ", [$conversationId, $botId, $customerId, $messageType, $content]);

            $messageId = $db->lastInsertId();

            // Sohbet güncelle
            $unreadColumn = $customerId == $user1 ? 'user1_unread_count' : 'user2_unread_count';
            $db->query("
                UPDATE conversations 
                SET last_message_at = NOW(), 
                    last_message_content = ?,
                    $unreadColumn = $unreadColumn + 1
                WHERE id = ?
            ", [substr($content, 0, 100), $conversationId]);

            // Kuyruğa ekle (log için)
            $db->query("
                INSERT INTO message_queue 
                (bot_id, customer_id, message_id, content, status, created_at, sent_at)
                VALUES (?, ?, ?, ?, 'sent', NOW(), NOW())
            ", [$botId, $customerId, $messageId, $content]);

            $db->commit();

            return Response::success([
                'message_id' => $messageId,
                'conversation_id' => $conversationId,
                'bot_id' => $botId,
                'customer_id' => $customerId,
            ], 'Mesaj gönderildi');

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('Mesaj gönderilemedi: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Toplu mesaj gönder (tüm müşterilere)
     * POST /admin/messages/broadcast
     */
    public function broadcast(Request $request): Response
    {
        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'bot_id' => 'required|integer',
            'content' => 'required|string|max:1000',
            'target' => 'in:all,active,new',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $botId = (int) $request->input('bot_id');
        $content = $request->input('content');
        $target = $request->input('target', 'active');

        $db = Database::getInstance();

        // Bot kontrolü
        $bot = $db->query(
            "SELECT * FROM users WHERE id = ? AND type = 'bot'",
            [$botId]
        )->fetch();

        if (!$bot) {
            return Response::notFound('Bot bulunamadı');
        }

        // Hedef müşterileri belirle
        $customerWhere = "WHERE type = 'customer' AND deleted_at IS NULL AND status = 1";

        if ($target === 'active') {
            $customerWhere .= " AND last_online_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)";
        } elseif ($target === 'new') {
            $customerWhere .= " AND created_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR)";
        }

        $customers = $db->query("SELECT id FROM users $customerWhere")->fetchAll();

        $successCount = 0;
        $failCount = 0;

        foreach ($customers as $customer) {
            try {
                // Kuyruğa ekle
                $db->query("
                    INSERT INTO message_queue 
                    (bot_id, customer_id, content, status, created_at)
                    VALUES (?, ?, ?, 'pending', NOW())
                ", [$botId, $customer['id'], $content]);

                $successCount++;
            } catch (\Exception $e) {
                $failCount++;
            }
        }

        return Response::success([
            'total_customers' => count($customers),
            'queued' => $successCount,
            'failed' => $failCount,
        ], "Toplu mesaj kuyruğa eklendi");
    }

    /**
     * Kuyruktan mesaj sil
     * DELETE /admin/messages/queue/{id}
     */
    public function delete(Request $request, int $queueId): Response
    {
        $db = Database::getInstance();

        $message = $db->query(
            "SELECT * FROM message_queue WHERE id = ?",
            [$queueId]
        )->fetch();

        if (!$message) {
            return Response::notFound('Mesaj bulunamadı');
        }

        if ($message['status'] === 'sent') {
            return Response::error('Gönderilmiş mesaj silinemez', 400);
        }

        $db->query("DELETE FROM message_queue WHERE id = ?", [$queueId]);

        return Response::success(null, 'Mesaj kuyruktan silindi');
    }

    /**
     * Bekleyen mesajları işle
     * POST /admin/messages/process
     */
    public function process(Request $request): Response
    {
        $db = Database::getInstance();
        $limit = (int) $request->input('limit', 50);

        $pendingMessages = $db->query("
            SELECT * FROM message_queue 
            WHERE status = 'pending' 
            ORDER BY created_at ASC 
            LIMIT ?
        ", [$limit])->fetchAll();

        $processedCount = 0;
        $failedCount = 0;

        foreach ($pendingMessages as $queueItem) {
            try {
                $db->beginTransaction();

                $botId = $queueItem['bot_id'];
                $customerId = $queueItem['customer_id'];

                // Sohbet bul/oluştur
                $user1 = min($botId, $customerId);
                $user2 = max($botId, $customerId);

                $conversation = $db->query("
                    SELECT * FROM conversations 
                    WHERE user1_id = ? AND user2_id = ?
                ", [$user1, $user2])->fetch();

                if (!$conversation) {
                    $db->query("
                        INSERT INTO conversations (user1_id, user2_id, created_at)
                        VALUES (?, ?, NOW())
                    ", [$user1, $user2]);
                    $conversationId = $db->lastInsertId();
                } else {
                    $conversationId = $conversation['id'];
                }

                // Mesaj oluştur
                $db->query("
                    INSERT INTO messages 
                    (conversation_id, sender_id, receiver_id, message_type, content, created_at)
                    VALUES (?, ?, ?, 'text', ?, NOW())
                ", [$conversationId, $botId, $customerId, $queueItem['content']]);

                $messageId = $db->lastInsertId();

                // Kuyruk güncelle
                $db->query("
                    UPDATE message_queue 
                    SET status = 'sent', message_id = ?, sent_at = NOW() 
                    WHERE id = ?
                ", [$messageId, $queueItem['id']]);

                // Sohbet güncelle
                $unreadColumn = $customerId == $user1 ? 'user1_unread_count' : 'user2_unread_count';
                $db->query("
                    UPDATE conversations 
                    SET last_message_at = NOW(), 
                        last_message_content = ?,
                        $unreadColumn = $unreadColumn + 1
                    WHERE id = ?
                ", [substr($queueItem['content'], 0, 100), $conversationId]);

                $db->commit();
                $processedCount++;

            } catch (\Exception $e) {
                $db->rollback();

                // Hata durumunu kaydet
                $db->query("
                    UPDATE message_queue 
                    SET status = 'failed', error_message = ? 
                    WHERE id = ?
                ", [$e->getMessage(), $queueItem['id']]);

                $failedCount++;
            }
        }

        return Response::success([
            'total_pending' => count($pendingMessages),
            'processed' => $processedCount,
            'failed' => $failedCount,
        ], 'Mesaj kuyruğu işlendi');
    }
}
