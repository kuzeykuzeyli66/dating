<?php
/**
 * DatingTP - Notification Controller
 * Kullanıcı bildirimleri yönetimi API
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Core\Validator;

class NotificationController
{
    /**
     * Kullanıcının bildirimlerini listele
     * GET /notifications
     * Query params: page, per_page, type (opsiyonel)
     */
    public function index(Request $request): Response
    {
        $userId = $request->getUserId();
        $page = max(1, (int) ($request->input('page') ?? 1));
        $perPage = min(50, max(1, (int) ($request->input('per_page') ?? 20)));
        $type = $request->input('type'); // Opsiyonel: belirli tür filtrele
        $offset = ($page - 1) * $perPage;

        $db = Database::getInstance();

        // Filtre oluştur
        $whereClause = "WHERE user_id = ?";
        $params = [$userId];

        if ($type) {
            $whereClause .= " AND type = ?";
            $params[] = $type;
        }

        // Toplam sayı
        $totalResult = $db->query(
            "SELECT COUNT(*) as total FROM notifications $whereClause",
            $params
        )->fetch();
        $total = (int) $totalResult['total'];

        // Bildirimler
        $notifications = $db->query(
            "SELECT 
                id, type, title, body, data, priority,
                is_read, read_at, created_at
             FROM notifications 
             $whereClause
             ORDER BY created_at DESC
             LIMIT $perPage OFFSET $offset",
            $params
        )->fetchAll();

        // JSON data'yı decode et
        foreach ($notifications as &$notification) {
            $notification['data'] = $notification['data']
                ? json_decode($notification['data'], true)
                : null;
            $notification['is_read'] = (bool) $notification['is_read'];
        }

        return Response::success([
            'notifications' => $notifications,
            'pagination' => [
                'current_page' => $page,
                'per_page' => $perPage,
                'total' => $total,
                'total_pages' => ceil($total / $perPage),
            ],
        ]);
    }

    /**
     * Okunmamış bildirim sayısı
     * GET /notifications/unread-count
     */
    public function getUnreadCount(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $result = $db->query(
            "SELECT COUNT(*) as count FROM notifications WHERE user_id = ? AND is_read = 0",
            [$userId]
        )->fetch();

        // Tür bazlı sayılar
        $typeCounts = $db->query(
            "SELECT type, COUNT(*) as count 
             FROM notifications 
             WHERE user_id = ? AND is_read = 0 
             GROUP BY type",
            [$userId]
        )->fetchAll();

        $byType = [];
        foreach ($typeCounts as $row) {
            $byType[$row['type']] = (int) $row['count'];
        }

        return Response::success([
            'unread_count' => (int) $result['count'],
            'by_type' => $byType,
        ]);
    }

    /**
     * Tek bildirimi okundu işaretle
     * POST /notifications/{id}/read
     */
    public function markAsRead(Request $request): Response
    {
        $userId = $request->getUserId();
        $notificationId = (int) $request->getParam('id');

        if (!$notificationId) {
            return Response::error('Bildirim ID gerekli');
        }

        $db = Database::getInstance();

        // Bildirim bu kullanıcıya mı ait?
        $notification = $db->query(
            "SELECT id, is_read FROM notifications WHERE id = ? AND user_id = ?",
            [$notificationId, $userId]
        )->fetch();

        if (!$notification) {
            return Response::notFound('Bildirim bulunamadı');
        }

        if ($notification['is_read']) {
            return Response::success(['already_read' => true], 'Bildirim zaten okunmuş');
        }

        $db->query(
            "UPDATE notifications SET is_read = 1, read_at = NOW() WHERE id = ?",
            [$notificationId]
        );

        return Response::success([
            'notification_id' => $notificationId,
            'marked_as_read' => true,
        ], 'Bildirim okundu olarak işaretlendi');
    }

    /**
     * Tüm bildirimleri okundu işaretle
     * POST /notifications/read-all
     */
    public function markAllAsRead(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $stmt = $db->query(
            "UPDATE notifications SET is_read = 1, read_at = NOW() 
             WHERE user_id = ? AND is_read = 0",
            [$userId]
        );

        $updatedCount = $stmt->rowCount();

        return Response::success([
            'marked_count' => $updatedCount,
        ], "$updatedCount bildirim okundu olarak işaretlendi");
    }

    /**
     * Bildirim sil
     * DELETE /notifications/{id}
     */
    public function delete(Request $request): Response
    {
        $userId = $request->getUserId();
        $notificationId = (int) $request->getParam('id');

        if (!$notificationId) {
            return Response::error('Bildirim ID gerekli');
        }

        $db = Database::getInstance();

        // Bildirim bu kullanıcıya mı ait?
        $notification = $db->query(
            "SELECT id FROM notifications WHERE id = ? AND user_id = ?",
            [$notificationId, $userId]
        )->fetch();

        if (!$notification) {
            return Response::notFound('Bildirim bulunamadı');
        }

        $db->query(
            "DELETE FROM notifications WHERE id = ?",
            [$notificationId]
        );

        return Response::success([
            'deleted' => true,
            'notification_id' => $notificationId,
        ], 'Bildirim silindi');
    }

    /**
     * Tüm bildirimleri sil
     * DELETE /notifications
     */
    public function deleteAll(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $stmt = $db->query(
            "DELETE FROM notifications WHERE user_id = ?",
            [$userId]
        );

        $deletedCount = $stmt->rowCount();

        return Response::success([
            'deleted_count' => $deletedCount,
        ], "$deletedCount bildirim silindi");
    }

    /**
     * Bildirim tercihleri getir
     * GET /notifications/settings
     */
    public function getSettings(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $settings = $db->query(
            "SELECT * FROM notification_settings WHERE user_id = ?",
            [$userId]
        )->fetch();

        // Varsayılan ayarlar
        if (!$settings) {
            $settings = [
                'match_enabled' => true,
                'message_enabled' => true,
                'like_enabled' => true,
                'gift_enabled' => true,
                'call_enabled' => true,
                'story_enabled' => true,
                'credit_enabled' => true,
                'marketing_enabled' => false,
                'push_enabled' => true,
                'sound_enabled' => true,
                'vibration_enabled' => true,
                'quiet_hours_enabled' => false,
                'quiet_start_time' => null,
                'quiet_end_time' => null,
            ];
        } else {
            // Boolean'a çevir
            $boolFields = [
                'match_enabled',
                'message_enabled',
                'like_enabled',
                'gift_enabled',
                'call_enabled',
                'story_enabled',
                'credit_enabled',
                'marketing_enabled',
                'push_enabled',
                'sound_enabled',
                'vibration_enabled',
                'quiet_hours_enabled'
            ];
            foreach ($boolFields as $field) {
                if (isset($settings[$field])) {
                    $settings[$field] = (bool) $settings[$field];
                }
            }
            // Gereksiz alanları kaldır
            unset($settings['id'], $settings['user_id'], $settings['created_at'], $settings['updated_at']);
        }

        return Response::success($settings);
    }

    /**
     * Bildirim tercihlerini güncelle
     * PUT /notifications/settings
     */
    public function updateSettings(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $allowedFields = [
            'match_enabled',
            'message_enabled',
            'like_enabled',
            'gift_enabled',
            'call_enabled',
            'story_enabled',
            'credit_enabled',
            'marketing_enabled',
            'push_enabled',
            'sound_enabled',
            'vibration_enabled',
            'quiet_hours_enabled',
            'quiet_start_time',
            'quiet_end_time'
        ];

        $updates = [];
        $values = [];

        foreach ($allowedFields as $field) {
            if ($request->input($field) !== null) {
                $value = $request->input($field);
                // Boolean alanlar
                if (strpos($field, '_enabled') !== false) {
                    $value = $value ? 1 : 0;
                }
                $updates[] = "$field = ?";
                $values[] = $value;
            }
        }

        if (empty($updates)) {
            return Response::error('Güncellenecek alan belirtilmedi');
        }

        // Mevcut kayıt var mı?
        $existing = $db->query(
            "SELECT id FROM notification_settings WHERE user_id = ?",
            [$userId]
        )->fetch();

        if ($existing) {
            // Update
            $values[] = $userId;
            $db->query(
                "UPDATE notification_settings SET " . implode(', ', $updates) . ", updated_at = NOW() WHERE user_id = ?",
                $values
            );
        } else {
            // Insert
            $fieldNames = [];
            $placeholders = [];
            $insertValues = [$userId];

            foreach ($allowedFields as $field) {
                if ($request->input($field) !== null) {
                    $fieldNames[] = $field;
                    $placeholders[] = '?';
                    $value = $request->input($field);
                    if (strpos($field, '_enabled') !== false) {
                        $value = $value ? 1 : 0;
                    }
                    $insertValues[] = $value;
                }
            }

            $db->query(
                "INSERT INTO notification_settings (user_id, " . implode(', ', $fieldNames) . ", created_at) 
                 VALUES (?, " . implode(', ', $placeholders) . ", NOW())",
                $insertValues
            );
        }

        return Response::success(null, 'Bildirim tercihleri güncellendi');
    }
}
