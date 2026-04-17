<?php
/**
 * DatingTP - Ad Controller
 * Reklam izleme ve ödül sistemi
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Validator;
use App\Core\Database;
use App\Models\User;
use App\Services\SettingsService;

class AdController
{
    /**
     * Reklam izleme ödülü al
     * POST /ads/reward
     */
    public function reward(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);
        $db = Database::getInstance();

        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'ad_type' => 'nullable|in:rewarded,interstitial',
            'ad_network' => 'nullable|string|max:50',
            'ad_unit_id' => 'nullable|string|max:100',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $adType = $request->input('ad_type', 'rewarded');
        $adNetwork = $request->input('ad_network', 'admob');

        // Ayarları al
        $rewardCredits = (int) SettingsService::get('reward_watch_ad', 5);
        $dailyLimit = (int) SettingsService::get('daily_ad_limit', 10);
        $cooldownSeconds = (int) SettingsService::get('ad_cooldown_seconds', 60);

        // Günlük limit kontrolü
        $todayViews = $db->query(
            "SELECT COUNT(*) as c FROM ad_views WHERE user_id = ? AND view_date = CURDATE()",
            [$userId]
        )->fetch()['c'];

        if ($todayViews >= $dailyLimit) {
            return Response::error("Günlük reklam limitine ulaştınız ($dailyLimit). Yarın tekrar deneyin.", 429);
        }

        // Cooldown kontrolü
        $lastView = $db->query(
            "SELECT created_at FROM ad_views WHERE user_id = ? ORDER BY created_at DESC LIMIT 1",
            [$userId]
        )->fetch();

        if ($lastView) {
            $lastViewTime = strtotime($lastView['created_at']);
            $timeSince = time() - $lastViewTime;

            if ($timeSince < $cooldownSeconds) {
                $waitTime = $cooldownSeconds - $timeSince;
                return Response::error("Lütfen $waitTime saniye bekleyin.", 429, [
                    'wait_seconds' => $waitTime,
                ]);
            }
        }

        try {
            $db->beginTransaction();

            // Reklam izleme kaydı
            $db->query("
                INSERT INTO ad_views (user_id, ad_type, credits_earned, ad_network, view_date, created_at)
                VALUES (?, ?, ?, ?, CURDATE(), NOW())
            ", [$userId, $adType, $rewardCredits, $adNetwork]);

            // Kredi ekle
            $user->addCredits($rewardCredits, 'ad_reward');

            $db->commit();

            $updatedUser = User::find($userId);

            return Response::success([
                'credits_earned' => $rewardCredits,
                'new_balance' => $updatedUser->credits,
                'ads_watched_today' => $todayViews + 1,
                'daily_limit' => $dailyLimit,
                'remaining_today' => $dailyLimit - $todayViews - 1,
                'next_ad_available_in' => $cooldownSeconds,
            ], "Tebrikler! $rewardCredits kredi kazandınız!");

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('Ödül alınamadı: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Reklam durumu (günlük limit, cooldown)
     * GET /ads/status
     */
    public function status(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $rewardCredits = (int) SettingsService::get('reward_watch_ad', 5);
        $dailyLimit = (int) SettingsService::get('daily_ad_limit', 10);
        $cooldownSeconds = (int) SettingsService::get('ad_cooldown_seconds', 60);

        $todayViews = $db->query(
            "SELECT COUNT(*) as c FROM ad_views WHERE user_id = ? AND view_date = CURDATE()",
            [$userId]
        )->fetch()['c'];

        $lastView = $db->query(
            "SELECT created_at FROM ad_views WHERE user_id = ? ORDER BY created_at DESC LIMIT 1",
            [$userId]
        )->fetch();

        $canWatch = true;
        $waitSeconds = 0;

        if ($todayViews >= $dailyLimit) {
            $canWatch = false;
        } elseif ($lastView) {
            $timeSince = time() - strtotime($lastView['created_at']);
            if ($timeSince < $cooldownSeconds) {
                $canWatch = false;
                $waitSeconds = $cooldownSeconds - $timeSince;
            }
        }

        return Response::success([
            'can_watch' => $canWatch,
            'wait_seconds' => $waitSeconds,
            'reward_credits' => $rewardCredits,
            'ads_watched_today' => (int) $todayViews,
            'daily_limit' => $dailyLimit,
            'remaining_today' => max(0, $dailyLimit - $todayViews),
            'cooldown_seconds' => $cooldownSeconds,
        ]);
    }

    /**
     * Toplam kazanılan kredi
     * GET /ads/earnings
     */
    public function earnings(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $stats = $db->query("
            SELECT 
                COUNT(*) as total_views,
                SUM(credits_earned) as total_credits,
                COUNT(CASE WHEN view_date = CURDATE() THEN 1 END) as today_views,
                SUM(CASE WHEN view_date = CURDATE() THEN credits_earned ELSE 0 END) as today_credits
            FROM ad_views
            WHERE user_id = ?
        ", [$userId])->fetch();

        return Response::success([
            'total_views' => (int) ($stats['total_views'] ?? 0),
            'total_credits' => (int) ($stats['total_credits'] ?? 0),
            'today_views' => (int) ($stats['today_views'] ?? 0),
            'today_credits' => (int) ($stats['today_credits'] ?? 0),
        ]);
    }
}
