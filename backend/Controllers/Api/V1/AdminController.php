<?php
/**
 * DatingTP - Admin Controller
 * Kullanıcı ve bot yönetimi, istatistikler
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Core\Validator;
use App\Models\User;

class AdminController
{
    /**
     * Dashboard istatistikleri
     * GET /admin/stats
     */
    public function stats(Request $request): Response
    {
        $db = Database::getInstance();

        // Kullanıcı istatistikleri
        $userStats = $db->query("
            SELECT 
                COUNT(*) as total_users,
                SUM(CASE WHEN type = 'customer' THEN 1 ELSE 0 END) as customers,
                SUM(CASE WHEN type = 'bot' THEN 1 ELSE 0 END) as bots,
                SUM(CASE WHEN type = 'admin' THEN 1 ELSE 0 END) as admins,
                SUM(CASE WHEN is_online = 1 THEN 1 ELSE 0 END) as online_users,
                SUM(CASE WHEN status = 1 THEN 1 ELSE 0 END) as active_users,
                SUM(CASE WHEN DATE(created_at) = CURDATE() THEN 1 ELSE 0 END) as new_today
            FROM users WHERE deleted_at IS NULL
        ")->fetch();

        // Mesaj istatistikleri
        $messageStats = $db->query("
            SELECT 
                COUNT(*) as total_messages,
                SUM(CASE WHEN DATE(created_at) = CURDATE() THEN 1 ELSE 0 END) as today,
                SUM(CASE WHEN DATE(created_at) >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) THEN 1 ELSE 0 END) as last_7_days
            FROM messages
        ")->fetch();

        // Kredi istatistikleri
        $creditStats = $db->query("
            SELECT 
                SUM(CASE WHEN amount > 0 THEN amount ELSE 0 END) as total_earned,
                SUM(CASE WHEN amount < 0 THEN ABS(amount) ELSE 0 END) as total_spent,
                COUNT(DISTINCT user_id) as users_with_transactions
            FROM credit_transactions
        ")->fetch();

        // Arama istatistikleri
        $callStats = $db->query("
            SELECT 
                COUNT(*) as total_calls,
                SUM(CASE WHEN call_type = 'video' THEN 1 ELSE 0 END) as video_calls,
                SUM(CASE WHEN call_type = 'audio' THEN 1 ELSE 0 END) as audio_calls,
                SUM(duration_seconds) as total_duration,
                SUM(credits_spent) as total_credits
            FROM bot_call_history
        ")->fetch();

        // Satın alma istatistikleri
        $purchaseStats = $db->query("
            SELECT 
                COUNT(*) as total_purchases,
                SUM(amount_paid) as total_revenue,
                SUM(credits_purchased) as total_credits_sold
            FROM purchases WHERE status = 'completed'
        ")->fetch();

        return Response::success([
            'users' => [
                'total' => (int) $userStats['total_users'],
                'customers' => (int) $userStats['customers'],
                'bots' => (int) $userStats['bots'],
                'admins' => (int) $userStats['admins'],
                'online' => (int) $userStats['online_users'],
                'active' => (int) $userStats['active_users'],
                'new_today' => (int) $userStats['new_today'],
            ],
            'messages' => [
                'total' => (int) $messageStats['total_messages'],
                'today' => (int) $messageStats['today'],
                'last_7_days' => (int) $messageStats['last_7_days'],
            ],
            'credits' => [
                'total_earned' => (int) $creditStats['total_earned'],
                'total_spent' => (int) $creditStats['total_spent'],
                'active_users' => (int) $creditStats['users_with_transactions'],
            ],
            'calls' => [
                'total' => (int) $callStats['total_calls'],
                'video' => (int) $callStats['video_calls'],
                'audio' => (int) $callStats['audio_calls'],
                'total_duration' => (int) $callStats['total_duration'],
                'total_credits' => (int) $callStats['total_credits'],
            ],
            'purchases' => [
                'total' => (int) $purchaseStats['total_purchases'],
                'revenue' => (float) $purchaseStats['total_revenue'],
                'credits_sold' => (int) $purchaseStats['total_credits_sold'],
            ],
        ]);
    }

    /**
     * Kullanıcı listesi (admin için)
     * GET /admin/users
     */
    public function users(Request $request): Response
    {
        $db = Database::getInstance();

        $page = (int) $request->input('page', 1);
        $perPage = (int) $request->input('per_page', 20);
        $offset = ($page - 1) * $perPage;

        $type = $request->input('type'); // customer, bot, admin
        $status = $request->input('status'); // 0, 1, 2
        $search = $request->input('search');

        $where = "WHERE deleted_at IS NULL";
        $params = [];

        if ($type && in_array($type, ['customer', 'bot', 'admin'])) {
            $where .= " AND type = ?";
            $params[] = $type;
        }

        if ($status !== null && $status !== '') {
            $where .= " AND status = ?";
            $params[] = (int) $status;
        }

        if ($search) {
            $where .= " AND (nickname LIKE ? OR email LIKE ?)";
            $params[] = "%$search%";
            $params[] = "%$search%";
        }

        $users = $db->query("
            SELECT u.*, up.profile_photo, up.biography
            FROM users u
            LEFT JOIN user_profiles up ON up.user_id = u.id
            $where
            ORDER BY u.created_at DESC
            LIMIT ? OFFSET ?
        ", array_merge($params, [$perPage, $offset]))->fetchAll();

        $total = $db->query(
            "SELECT COUNT(*) as count FROM users $where",
            $params
        )->fetch()['count'];

        // Hassas bilgileri kaldır
        foreach ($users as &$user) {
            unset($user['password']);
            unset($user['remember_token']);
        }

        return Response::success([
            'users' => $users,
            'pagination' => [
                'current_page' => $page,
                'per_page' => $perPage,
                'total' => $total,
                'total_pages' => ceil($total / $perPage),
            ],
        ]);
    }

    /**
     * Kullanıcı detayı
     * GET /admin/users/{id}
     */
    public function showUser(Request $request, int $userId): Response
    {
        $db = Database::getInstance();

        $user = $db->query("
            SELECT u.*, up.*
            FROM users u
            LEFT JOIN user_profiles up ON up.user_id = u.id
            WHERE u.id = ?
        ", [$userId])->fetch();

        if (!$user) {
            return Response::notFound('Kullanıcı bulunamadı');
        }

        unset($user['password']);
        unset($user['remember_token']);

        // Kredi geçmişi
        $creditHistory = $db->query("
            SELECT * FROM credit_transactions 
            WHERE user_id = ? 
            ORDER BY created_at DESC 
            LIMIT 10
        ", [$userId])->fetchAll();

        // Mesaj sayısı
        $messageCount = $db->query("
            SELECT COUNT(*) as count FROM messages WHERE sender_id = ?
        ", [$userId])->fetch()['count'];

        return Response::success([
            'user' => $user,
            'credit_history' => $creditHistory,
            'message_count' => (int) $messageCount,
        ]);
    }

    /**
     * Kullanıcı durumunu güncelle
     * PUT /admin/users/{id}/status
     */
    public function updateUserStatus(Request $request, int $userId): Response
    {
        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'status' => 'required|integer|in:0,1,2',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $status = (int) $request->input('status');
        $db = Database::getInstance();

        $user = User::find($userId);
        if (!$user) {
            return Response::notFound('Kullanıcı bulunamadı');
        }

        $db->query("UPDATE users SET status = ? WHERE id = ?", [$status, $userId]);

        $statusTexts = [0 => 'Onaysız', 1 => 'Onaylı', 2 => 'İptal'];

        return Response::success([
            'user_id' => $userId,
            'new_status' => $status,
            'status_text' => $statusTexts[$status],
        ], 'Kullanıcı durumu güncellendi');
    }

    /**
     * Kullanıcıya kredi ekle
     * POST /admin/users/{id}/credits
     */
    public function addCredits(Request $request, int $userId): Response
    {
        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'amount' => 'required|integer|min:1',
            'reason' => 'required|string|max:255',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $amount = (int) $request->input('amount');
        $reason = $request->input('reason');

        $user = User::find($userId);
        if (!$user) {
            return Response::notFound('Kullanıcı bulunamadı');
        }

        $user->addCredits($amount, 'admin_gift', 'gift');

        $updatedUser = User::find($userId);

        return Response::success([
            'user_id' => $userId,
            'credits_added' => $amount,
            'new_balance' => $updatedUser->credits,
            'reason' => $reason,
        ], 'Kredi eklendi');
    }

    /**
     * Kullanıcıyı sil (soft delete)
     * DELETE /admin/users/{id}
     */
    public function deleteUser(Request $request, int $userId): Response
    {
        $user = User::find($userId);
        if (!$user) {
            return Response::notFound('Kullanıcı bulunamadı');
        }

        // Admin kendini silemez
        $adminId = $request->getUserId();
        if ($userId === $adminId) {
            return Response::error('Kendinizi silemezsiniz', 400);
        }

        $db = Database::getInstance();
        $db->query("UPDATE users SET deleted_at = NOW() WHERE id = ?", [$userId]);

        return Response::success(null, 'Kullanıcı silindi');
    }

    /**
     * Toplu push notification gönder
     * POST /admin/notifications/send
     */
    public function sendBroadcastNotification(Request $request): Response
    {
        // Sadece admin ve superadmin
        $currentUser = $request->getUser();
        if (!in_array($currentUser['type'], ['admin', 'superadmin'])) {
            return Response::forbidden('Bu işlem için yetkiniz yok');
        }

        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'title' => 'required|string|max:100',
            'body' => 'required|string|max:500',
            'target' => 'in:all,active,new',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $title = $request->input('title');
        $body = $request->input('body');
        $target = $request->input('target', 'all');

        $db = Database::getInstance();

        // Hedef kullanıcıları belirle
        $where = "WHERE type = 'customer' AND deleted_at IS NULL AND is_banned = 0";
        $params = [];

        if ($target === 'active') {
            // Son 7 günde aktif olanlar
            $where .= " AND last_online_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)";
        } elseif ($target === 'new') {
            // Son 24 saatte kayıt olanlar
            $where .= " AND created_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR)";
        }

        $users = $db->query("SELECT id FROM users $where", $params)->fetchAll();

        if (empty($users)) {
            return Response::error('Hedef kullanıcı bulunamadı', 404);
        }

        $sentCount = 0;
        $failedCount = 0;

        foreach ($users as $user) {
            try {
                \App\Services\NotificationService::sendAdminBroadcast(
                    $user['id'],
                    $title,
                    $body,
                    ['admin_id' => $currentUser['id']]
                );
                $sentCount++;
            } catch (\Exception $e) {
                $failedCount++;
            }
        }

        return Response::success([
            'total_users' => count($users),
            'sent' => $sentCount,
            'failed' => $failedCount,
            'target' => $target,
        ], 'Toplu bildirim gönderildi');
    }

    /**
     * Fotoğraf onaylama/reddetme
     * POST /admin/photos/approve
     */
    public function approvePhoto(Request $request): Response
    {
        $adminId = $request->getUserId();
        $photoId = $request->input('photo_id');
        $action = $request->input('action'); // 'approve' or 'reject'

        if (!$photoId || !in_array($action, ['approve', 'reject'])) {
            return Response::error('Geçersiz parametreler', 400);
        }

        $db = Database::getInstance();

        // Fotoğrafı bul
        $photo = $db->query(
            "SELECT * FROM user_media WHERE id = ? AND type = 'photo' AND is_approved = 0",
            [$photoId]
        )->fetch();

        if (!$photo) {
            return Response::notFound('Fotoğraf bulunamadı veya zaten onaylanmış');
        }

        try {
            if ($action === 'approve') {
                // Onayla
                $db->query(
                    "UPDATE user_media 
                     SET is_approved = 1, approved_by = ?, approved_at = NOW() 
                     WHERE id = ?",
                    [$adminId, $photoId]
                );

                return Response::success([
                    'photo_id' => $photoId,
                    'status' => 'approved',
                ], 'Fotoğraf onaylandı');
            } else {
                // Reddet ve sil
                // Fiziksel dosyayı sil
                $fullPath = __DIR__ . '/../../uploads/' . $photo['file_path'];
                if (file_exists($fullPath)) {
                    @unlink($fullPath);
                }

                // Veritabanından sil
                $db->query("DELETE FROM user_media WHERE id = ?", [$photoId]);

                return Response::success([
                    'photo_id' => $photoId,
                    'status' => 'rejected',
                ], 'Fotoğraf reddedildi ve silindi');
            }
        } catch (\Exception $e) {
            return Response::error('İşlem başarısız: ' . $e->getMessage(), 500);
        }
    }
}
