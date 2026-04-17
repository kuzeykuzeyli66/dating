<?php
/**
 * DatingTP - Social Controller
 * Beğeni, eşleşme ve sosyal etkileşimler
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Models\User;
use App\Services\SettingsService;

class SocialController
{
    /**
     * Profil beğen
     * POST /social/like
     */
    public function likeProfile(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);
        $db = Database::getInstance();

        $targetUserId = (int) $request->input('target_user_id');

        if (!$targetUserId || $targetUserId === $userId) {
            return Response::error('Geçersiz kullanıcı', 400);
        }

        // Hedef kullanıcı kontrolü
        $targetUser = User::find($targetUserId);
        if (!$targetUser) {
            return Response::notFound('Kullanıcı bulunamadı');
        }

        // Daha önce beğenilmiş mi?
        $existing = $db->query(
            "SELECT id FROM user_likes WHERE user_id = ? AND liked_user_id = ?",
            [$userId, $targetUserId]
        )->fetch();

        if ($existing) {
            return Response::error('Bu kullanıcıyı zaten beğendiniz', 400);
        }

        // Kredi maliyeti
        $likeCost = SettingsService::getSocialCost('like_profile');

        if ($user->credits < $likeCost) {
            return Response::error("Yetersiz kredi. Beğenmek için $likeCost kredi gerekli.", 402);
        }

        try {
            $db->beginTransaction();

            // Beğeni kaydet
            $db->query(
                "INSERT INTO user_likes (user_id, liked_user_id, created_at) VALUES (?, ?, NOW())",
                [$userId, $targetUserId]
            );

            // Kredi düş
            $user->spendCredits($likeCost, 'like_profile', $targetUserId);

            // Karşılıklı beğeni kontrolü (match)
            $mutualLike = $db->query(
                "SELECT id FROM user_likes WHERE user_id = ? AND liked_user_id = ?",
                [$targetUserId, $userId]
            )->fetch();

            $isMatch = false;
            if ($mutualLike) {
                // Match oluştur
                $user1Id = min($userId, $targetUserId);
                $user2Id = max($userId, $targetUserId);

                $db->query(
                    "INSERT IGNORE INTO matches (user1_id, user2_id, created_at) VALUES (?, ?, NOW())",
                    [$user1Id, $user2Id]
                );
                $isMatch = true;
            }

            // Bildirim oluştur
            $db->query(
                "INSERT INTO notifications (user_id, type, title, body, reference_type, reference_id, created_at) 
                 VALUES (?, 'like', 'Yeni Beğeni', ?, 'user', ?, NOW())",
                [$targetUserId, "{$user->nickname} seni beğendi!", $userId]
            );

            $db->commit();

            return Response::success([
                'is_match' => $isMatch,
                'credits_spent' => $likeCost,
                'remaining_credits' => $user->credits,
            ], $isMatch ? 'Eşleştiniz!' : 'Beğeni gönderildi');

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('İşlem başarısız: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Super Like gönder
     * POST /social/super-like
     */
    public function superLike(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);
        $db = Database::getInstance();

        $targetUserId = (int) $request->input('target_user_id');

        if (!$targetUserId || $targetUserId === $userId) {
            return Response::error('Geçersiz kullanıcı', 400);
        }

        // Kredi maliyeti
        $superLikeCost = SettingsService::getSocialCost('super_like');

        if ($user->credits < $superLikeCost) {
            return Response::error("Yetersiz kredi. Super Like için $superLikeCost kredi gerekli.", 402);
        }

        try {
            $db->beginTransaction();

            // Super like kaydet
            $db->query(
                "INSERT INTO user_likes (user_id, liked_user_id, is_super_like, created_at) 
                 VALUES (?, ?, 1, NOW())
                 ON DUPLICATE KEY UPDATE is_super_like = 1",
                [$userId, $targetUserId]
            );

            // Kredi düş
            $user->spendCredits($superLikeCost, 'super_like', $targetUserId);

            // Özel bildirim
            $db->query(
                "INSERT INTO notifications (user_id, type, title, body, reference_type, reference_id, created_at) 
                 VALUES (?, 'super_like', 'Super Like!', ?, 'user', ?, NOW())",
                [$targetUserId, "{$user->nickname} sana Super Like gönderdi! 💖", $userId]
            );

            $db->commit();

            return Response::success([
                'credits_spent' => $superLikeCost,
                'remaining_credits' => $user->credits,
            ], 'Super Like gönderildi!');

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('İşlem başarısız: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Eşleşme araması yap
     * POST /social/match-search
     */
    public function matchSearch(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);
        $db = Database::getInstance();

        // Kredi maliyeti
        $searchCost = SettingsService::getSocialCost('match_search');

        if ($user->credits < $searchCost) {
            return Response::error("Yetersiz kredi. Eşleşme araması için $searchCost kredi gerekli.", 402);
        }

        // Filtreler
        $gender = $request->input('gender');
        $minAge = (int) $request->input('min_age', 18);
        $maxAge = (int) $request->input('max_age', 99);

        // Eşleşme araması
        $where = "WHERE u.id != ? AND u.type = 'customer' AND u.status = 1 AND u.deleted_at IS NULL";
        $params = [$userId];

        if ($gender && in_array($gender, ['male', 'female'])) {
            $where .= " AND u.gender = ?";
            $params[] = $gender;
        }

        $where .= " AND u.age BETWEEN ? AND ?";
        $params[] = $minAge;
        $params[] = $maxAge;

        // Daha önce beğenmediklerini bul
        $where .= " AND u.id NOT IN (SELECT liked_user_id FROM user_likes WHERE user_id = ?)";
        $params[] = $userId;

        $matches = $db->query("
            SELECT u.id, u.nickname, u.gender, u.age, u.is_online, up.profile_photo
            FROM users u
            LEFT JOIN user_profiles up ON up.user_id = u.id
            {$where}
            ORDER BY RAND()
            LIMIT 10
        ", $params)->fetchAll();

        // Kredi düş
        $user->spendCredits($searchCost, 'match_search');

        return Response::success([
            'matches' => $matches,
            'credits_spent' => $searchCost,
            'remaining_credits' => $user->credits,
        ], count($matches) . ' potansiyel eşleşme bulundu');
    }
}
