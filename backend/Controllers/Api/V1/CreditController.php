<?php
/**
 * DatingTP - Credit Controller
 * Kredi paketleri ve satın alma işlemleri
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Core\Validator;
use App\Models\User;

class CreditController
{
    /**
     * Kredi paketlerini listele
     * GET /credits/packages
     */
    public function getPackages(Request $request): Response
    {
        $db = Database::getInstance();

        $packages = $db->query("
            SELECT * FROM credit_packages 
            WHERE is_active = 1 
            ORDER BY sort_order ASC, credits ASC
        ")->fetchAll();

        // Bonus hesapla
        foreach ($packages as &$package) {
            $package['bonus_credits'] = $this->calculateBonus($package['credits']);
            $package['total_credits'] = $package['credits'] + $package['bonus_credits'];
        }

        return Response::success([
            'packages' => $packages,
        ]);
    }

    /**
     * Kredi satın al (simülasyon - gerçek ödeme yok)
     * POST /credits/purchase
     */
    public function purchase(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);

        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'package_id' => 'required|integer',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $packageId = (int) $request->input('package_id');
        $db = Database::getInstance();

        // Paketi bul
        $package = $db->query(
            "SELECT * FROM credit_packages WHERE id = ? AND is_active = 1",
            [$packageId]
        )->fetch();

        if (!$package) {
            return Response::notFound('Paket bulunamadı');
        }

        try {
            $db->beginTransaction();

            // Bonus hesapla
            $bonusCredits = $this->calculateBonus($package['credits']);
            $totalCredits = $package['credits'] + $bonusCredits;

            // Satın alma kaydı oluştur
            $db->query("
                INSERT INTO purchases 
                (user_id, package_id, credits_purchased, amount_paid, currency, platform, status, created_at, completed_at)
                VALUES (?, ?, ?, ?, ?, 'web', 'completed', NOW(), NOW())
            ", [
                $userId,
                $packageId,
                $totalCredits,
                $package['price'],
                $package['currency'],
            ]);

            $purchaseId = $db->lastInsertId();

            // Kredi ekle
            $user->addCredits($totalCredits, 'purchase_credits', 'purchase', $purchaseId);

            $db->commit();

            // Güncel kullanıcı bilgisi
            $updatedUser = User::find($userId);

            return Response::success([
                'purchase_id' => $purchaseId,
                'credits_added' => $totalCredits,
                'base_credits' => $package['credits'],
                'bonus_credits' => $bonusCredits,
                'new_balance' => $updatedUser->credits,
            ], 'Kredi satın alındı');

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('Satın alma işlemi başarısız: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Kredi geçmişi
     * GET /credits/history
     */
    public function getHistory(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $page = (int) $request->input('page', 1);
        $perPage = (int) $request->input('per_page', 20);
        $offset = ($page - 1) * $perPage;

        // Kredi hareketleri
        $transactions = $db->query("
            SELECT * FROM credit_transactions 
            WHERE user_id = ?
            ORDER BY created_at DESC
            LIMIT ? OFFSET ?
        ", [$userId, $perPage, $offset])->fetchAll();

        $total = $db->query(
            "SELECT COUNT(*) as count FROM credit_transactions WHERE user_id = ?",
            [$userId]
        )->fetch()['count'];

        // Özet istatistikler
        $stats = $db->query("
            SELECT 
                SUM(CASE WHEN amount > 0 THEN amount ELSE 0 END) as total_earned,
                SUM(CASE WHEN amount < 0 THEN ABS(amount) ELSE 0 END) as total_spent
            FROM credit_transactions 
            WHERE user_id = ?
        ", [$userId])->fetch();

        return Response::success([
            'transactions' => $transactions,
            'stats' => [
                'total_earned' => (int) ($stats['total_earned'] ?? 0),
                'total_spent' => (int) ($stats['total_spent'] ?? 0),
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
     * Reklam izleme simülasyonu (AdMob olmadan)
     * POST /credits/watch-ad
     */
    public function watchAd(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);
        $db = Database::getInstance();

        // Günlük limit kontrolü
        $todayCount = $db->query("
            SELECT COUNT(*) as count FROM ad_views 
            WHERE user_id = ? AND DATE(created_at) = CURDATE()
        ", [$userId])->fetch()['count'];

        // Günlük limit kontrolü (dinamik)
        $dailyLimit = \App\Services\SettingsService::getDailyAdLimit();
        if ($todayCount >= $dailyLimit) {
            return Response::error("Günlük reklam izleme limitine ($dailyLimit) ulaştınız", 429);
        }

        // Kazanılacak kredi (dinamik)
        $creditsEarned = \App\Services\SettingsService::getAdReward();

        try {
            $db->beginTransaction();

            // Reklam kaydı oluştur
            $db->query("
                INSERT INTO ad_views 
                (user_id, ad_network, ad_type, credits_earned, created_at)
                VALUES (?, 'admob', 'rewarded', ?, NOW())
            ", [$userId, $creditsEarned]);

            // Kredi ekle
            $user->addCredits($creditsEarned, 'watch_ad', 'earn');

            $db->commit();

            $updatedUser = User::find($userId);

            return Response::success([
                'credits_earned' => $creditsEarned,
                'new_balance' => $updatedUser->credits,
                'remaining_today' => $dailyLimit - $todayCount - 1,
            ], 'Reklam izlendi, kredi kazandınız!');

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('İşlem başarısız', 500);
        }
    }

    /**
     * Bonus hesapla (dinamik yüzdeler)
     */
    private function calculateBonus(int $credits): int
    {
        $bonusPercent = \App\Services\SettingsService::getBonusPercent($credits);
        return (int) ($credits * $bonusPercent / 100);
    }
}
