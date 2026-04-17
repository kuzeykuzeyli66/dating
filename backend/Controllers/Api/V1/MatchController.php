<?php
/**
 * DatingTP - Match Controller
 * Swipe/Like/Match sistemi
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Validator;
use App\Core\Database;
use App\Models\User;
use App\Services\SettingsService;

class MatchController
{
    /**
     * Swipe yap (like/dislike/super_like)
     * POST /matches/swipe
     */
    public function swipe(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);
        $db = Database::getInstance();

        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'target_id' => 'required|integer',
            'swipe_type' => 'required|in:like,dislike,super_like',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $targetId = (int) $request->input('target_id');
        $swipeType = $request->input('swipe_type');

        // Kendine swipe kontrolü
        if ($userId === $targetId) {
            return Response::error('Kendinize swipe yapamazsınız', 400);
        }

        // Hedef kullanıcı kontrolü
        $target = User::find($targetId);
        if (!$target || $target->deleted_at) {
            return Response::notFound('Kullanıcı bulunamadı');
        }

        // Daha önce swipe yapılmış mı
        $existing = $db->query(
            "SELECT id FROM user_swipes WHERE user_id = ? AND target_id = ?",
            [$userId, $targetId]
        )->fetch();

        if ($existing) {
            return Response::error('Bu kullanıcıya zaten swipe yaptınız', 400);
        }

        // Günlük ücretsiz swipe kontrolü
        $dailyFreeSwipes = (int) SettingsService::get('daily_free_swipes', 10);
        $todaySwipes = $db->query(
            "SELECT COUNT(*) as c FROM user_swipes WHERE user_id = ? AND DATE(created_at) = CURDATE()",
            [$userId]
        )->fetch()['c'];

        // Maliyet hesapla
        $creditCost = 0;
        if ($todaySwipes >= $dailyFreeSwipes) {
            // Ücretsiz hak bitti, ücretli
            if ($swipeType === 'super_like') {
                $creditCost = (int) SettingsService::get('cost_super_like', 10);
            } elseif ($swipeType === 'like') {
                $creditCost = (int) SettingsService::get('cost_swipe_like', 1);
            }
            // dislike genellikle ücretsiz
        } elseif ($swipeType === 'super_like') {
            // Super like her zaman ücretli
            $creditCost = (int) SettingsService::get('cost_super_like', 10);
        }

        // Kredi kontrolü
        if ($creditCost > 0 && $user->credits < $creditCost) {
            return Response::error("Yetersiz kredi. Bu işlem için $creditCost kredi gerekli.", 402);
        }

        try {
            $db->beginTransaction();

            // Swipe kaydet
            $db->query("
                INSERT INTO user_swipes (user_id, target_id, swipe_type, credits_spent, created_at)
                VALUES (?, ?, ?, ?, NOW())
            ", [$userId, $targetId, $swipeType, $creditCost]);

            // Kredi düş
            if ($creditCost > 0) {
                $user->spendCredits($creditCost, 'swipe_' . $swipeType, $targetId);
            }

            // Match kontrolü (karşı taraf da beğenmiş mi?)
            $isMatch = false;
            if ($swipeType !== 'dislike') {
                $mutualLike = $db->query(
                    "SELECT id FROM user_swipes WHERE user_id = ? AND target_id = ? AND swipe_type IN ('like', 'super_like')",
                    [$targetId, $userId]
                )->fetch();

                if ($mutualLike) {
                    // MATCH! Eşleşme oluştur
                    $db->query("
                        INSERT INTO matches (user1_id, user2_id, matched_at)
                        VALUES (?, ?, NOW())
                    ", [min($userId, $targetId), max($userId, $targetId)]);

                    $isMatch = true;

                    // Push notification gönder (her iki kullanıcıya)
                    \App\Services\NotificationService::sendMatchNotification(
                        $targetId,
                        $userId,
                        $user->nickname
                    );

                    \App\Services\NotificationService::sendMatchNotification(
                        $userId,
                        $targetId,
                        $target->nickname
                    );
                } else {
                    // Match olmadı ama like gönderildi, hedef kullanıcıya bildir
                    \App\Services\NotificationService::sendLikeNotification(
                        $targetId,
                        $userId,
                        $user->nickname,
                        $swipeType
                    );
                }
            }

            $db->commit();

            $updatedUser = User::find($userId);

            return Response::success([
                'swipe_type' => $swipeType,
                'is_match' => $isMatch,
                'credits_spent' => $creditCost,
                'remaining_credits' => $updatedUser->credits,
                'free_swipes_remaining' => max(0, $dailyFreeSwipes - $todaySwipes - 1),
                'target' => [
                    'id' => $target->id,
                    'nickname' => $target->nickname,
                ],
            ], $isMatch ? 'Eşleşme! 🎉' : 'Swipe kaydedildi');

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('Swipe başarısız: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Eşleşmeleri listele
     * GET /matches
     */
    public function index(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $page = max(1, (int) $request->input('page', 1));
        $perPage = min(50, max(10, (int) $request->input('per_page', 20)));
        $offset = ($page - 1) * $perPage;

        $matches = $db->query("
            SELECT m.*, 
                   CASE WHEN m.user1_id = ? THEN m.user2_id ELSE m.user1_id END as partner_id,
                   u.nickname, u.gender, u.is_online, up.profile_photo
            FROM matches m
            JOIN users u ON u.id = CASE WHEN m.user1_id = ? THEN m.user2_id ELSE m.user1_id END
            LEFT JOIN user_profiles up ON up.user_id = u.id
            WHERE (m.user1_id = ? OR m.user2_id = ?) AND m.is_active = 1
            ORDER BY m.matched_at DESC
            LIMIT ? OFFSET ?
        ", [$userId, $userId, $userId, $userId, $perPage, $offset])->fetchAll();

        $total = $db->query(
            "SELECT COUNT(*) as c FROM matches WHERE (user1_id = ? OR user2_id = ?) AND is_active = 1",
            [$userId, $userId]
        )->fetch()['c'];

        return Response::success([
            'matches' => $matches,
            'pagination' => [
                'current_page' => $page,
                'per_page' => $perPage,
                'total' => (int) $total,
                'total_pages' => ceil($total / $perPage),
            ],
        ]);
    }

    /**
     * Swipe için kullanıcı getir (discover/explore)
     * GET /matches/discover
     */
    public function discover(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);
        $db = Database::getInstance();

        $limit = min(20, max(1, (int) $request->input('limit', 10)));
        $preferredGender = $request->input('gender'); // Tercih edilen cinsiyet

        // Daha önce swipe yapılmamış kullanıcıları getir (customer ve bot)
        $query = "
            SELECT u.id, u.nickname, u.gender, u.age, u.is_online, u.type,
                   up.profile_photo, up.biography,
                   c.name as city_name
            FROM users u
            LEFT JOIN user_profiles up ON up.user_id = u.id
            LEFT JOIN cities c ON c.id = u.city_id
            WHERE u.id != ?
            AND u.type IN ('customer', 'bot')
            AND u.is_banned = 0
            AND u.deleted_at IS NULL
            AND u.id NOT IN (
                SELECT target_id FROM user_swipes WHERE user_id = ?
            )
        ";
        $params = [$userId, $userId];

        if ($preferredGender) {
            $query .= " AND u.gender = ?";
            $params[] = $preferredGender;
        }

        // Karşı cinsiyeti tercih et (default)
        if (!$preferredGender && $user->gender) {
            $oppositeGender = $user->gender === 'male' ? 'female' : 'male';
            $query .= " AND u.gender = ?";
            $params[] = $oppositeGender;
        }

        $query .= " ORDER BY RAND() LIMIT ?";
        $params[] = $limit;

        $users = $db->query($query, $params)->fetchAll();

        // Günlük swipe bilgisi
        $dailyFreeSwipes = (int) SettingsService::get('daily_free_swipes', 10);
        $todaySwipes = $db->query(
            "SELECT COUNT(*) as c FROM user_swipes WHERE user_id = ? AND DATE(created_at) = CURDATE()",
            [$userId]
        )->fetch()['c'];

        return Response::success([
            'users' => $users,
            'swipe_info' => [
                'daily_free' => $dailyFreeSwipes,
                'used_today' => (int) $todaySwipes,
                'remaining_free' => max(0, $dailyFreeSwipes - $todaySwipes),
                'like_cost' => (int) SettingsService::get('cost_swipe_like', 1),
                'super_like_cost' => (int) SettingsService::get('cost_super_like', 10),
            ],
        ]);
    }

    /**
     * Unmatch (eşleşmeyi kaldır)
     * DELETE /matches/{id}
     */
    public function unmatch(Request $request, int $matchId): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $match = $db->query(
            "SELECT * FROM matches WHERE id = ? AND (user1_id = ? OR user2_id = ?)",
            [$matchId, $userId, $userId]
        )->fetch();

        if (!$match) {
            return Response::notFound('Eşleşme bulunamadı');
        }

        $db->query("UPDATE matches SET is_active = 0 WHERE id = ?", [$matchId]);

        return Response::success(null, 'Eşleşme kaldırıldı');
    }

    /**
     * Beni beğenenler (eşleşmemişler)
     * GET /matches/likes
     */
    public function likes(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $likers = $db->query("
            SELECT u.id, u.nickname, u.gender, u.is_online, 
                   up.profile_photo, us.swipe_type, us.created_at
            FROM user_swipes us
            JOIN users u ON u.id = us.user_id
            LEFT JOIN user_profiles up ON up.user_id = u.id
            WHERE us.target_id = ?
            AND us.swipe_type IN ('like', 'super_like')
            AND us.user_id NOT IN (
                SELECT target_id FROM user_swipes WHERE user_id = ?
            )
            ORDER BY us.created_at DESC
            LIMIT 50
        ", [$userId, $userId])->fetchAll();

        return Response::success([
            'likers' => $likers,
            'count' => count($likers),
        ]);
    }
}
