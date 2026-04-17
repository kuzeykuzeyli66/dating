<?php

namespace App\Services;

use App\Core\Database;

/**
 * AdminCreditService
 * Admin kredi harcatma takibi için servis
 * - Admin müşteriye kredi harcattığında kaydeder
 * - Admin komisyon hesaplaması yapar
 */
class AdminCreditService
{
    private static $db;

    private static function getDb()
    {
        if (!self::$db) {
            self::$db = Database::getInstance();
        }
        return self::$db;
    }

    /**
     * Admin'in müşteriye kredi harcattığını kaydet
     * 
     * @param int $adminId Admin ID
     * @param int $customerId Müşteri ID
     * @param string $actionType İşlem tipi (message_text, call_video, gift, etc.)
     * @param int $creditsSpent Harcanan kredi
     * @param int|null $botId Bot ID (varsa)
     * @param string|null $description Açıklama
     */
    public static function trackCreditSpend(
        int $adminId,
        int $customerId,
        string $actionType,
        int $creditsSpent,
        ?int $botId = null,
        ?string $description = null
    ): void {
        $db = self::getDb();

        // İstatistik kaydı oluştur
        $db->query("
            INSERT INTO admin_credit_stats 
            (admin_id, customer_id, bot_id, action_type, credits_spent, description, created_at)
            VALUES (?, ?, ?, ?, ?, ?, NOW())
        ", [$adminId, $customerId, $botId, $actionType, $creditsSpent, $description]);

        // Admin komisyonunu hesapla ve ekle
        $commissionPercent = $db->query("
            SELECT setting_value FROM system_settings WHERE setting_key = 'admin_commission_percent'
        ")->fetch()['setting_value'] ?? 30;

        $earnedCredits = (int) round($creditsSpent * $commissionPercent / 100);

        if ($earnedCredits > 0) {
            // Admin bakiyesini güncelle
            $db->query("
                UPDATE admin_withdrawal_limits 
                SET current_earned_credits = current_earned_credits + ?
                WHERE admin_id = ?
            ", [$earnedCredits, $adminId]);

            // Eğer kayıt yoksa oluştur
            $exists = $db->query("SELECT id FROM admin_withdrawal_limits WHERE admin_id = ?", [$adminId])->fetch();
            if (!$exists) {
                $defaultLimit = $db->query("
                    SELECT setting_value FROM system_settings WHERE setting_key = 'default_withdrawal_limit'
                ")->fetch()['setting_value'] ?? 1000;

                $db->query("
                    INSERT INTO admin_withdrawal_limits (admin_id, min_credits_to_withdraw, current_earned_credits)
                    VALUES (?, ?, ?)
                ", [$adminId, $defaultLimit, $earnedCredits]);
            }
        }
    }

    /**
     * Admin'in belirli dönemde harcattığı krediyi getir
     */
    public static function getAdminStats(int $adminId, string $period = 'month'): array
    {
        $db = self::getDb();

        switch ($period) {
            case 'today':
                $dateCondition = "DATE(created_at) = CURDATE()";
                break;
            case 'week':
                $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)";
                break;
            case 'month':
                $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)";
                break;
            case 'year':
                $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)";
                break;
            default:
                $dateCondition = "1=1";
        }

        return $db->query("
            SELECT 
                COUNT(DISTINCT customer_id) as unique_customers,
                COUNT(*) as total_actions,
                COALESCE(SUM(credits_spent), 0) as total_credits_spent
            FROM admin_credit_stats
            WHERE admin_id = ? AND $dateCondition
        ", [$adminId])->fetch();
    }

    /**
     * İşlem tipine göre istatistikleri getir
     */
    public static function getStatsByActionType(int $adminId, string $period = 'month'): array
    {
        $db = self::getDb();

        switch ($period) {
            case 'today':
                $dateCondition = "DATE(created_at) = CURDATE()";
                break;
            case 'week':
                $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)";
                break;
            case 'month':
                $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)";
                break;
            default:
                $dateCondition = "1=1";
        }

        return $db->query("
            SELECT 
                action_type,
                COUNT(*) as count,
                SUM(credits_spent) as total_credits
            FROM admin_credit_stats
            WHERE admin_id = ? AND $dateCondition
            GROUP BY action_type
            ORDER BY total_credits DESC
        ", [$adminId])->fetchAll();
    }
}
