<?php
/**
 * DatingTP - Settings Service
 * Dinamik ayar yönetimi servisi
 * Superadmin tarafından kontrol edilebilir kredi maliyetleri ve reklam ödülleri
 */

namespace App\Services;

use App\Core\Database;

class SettingsService
{
    private static ?array $cache = null;
    private static int $cacheTime = 0;
    private static int $cacheTTL = 300; // 5 dakika cache

    /**
     * Tek bir ayar değerini getir
     */
    public static function get(string $key, $default = null)
    {
        self::loadCache();

        if (!isset(self::$cache[$key])) {
            return $default;
        }

        $setting = self::$cache[$key];
        return self::castValue($setting['setting_value'], $setting['setting_type']);
    }

    /**
     * Kredi maliyetini getir (kısayol method)
     */
    public static function getCost(string $action): int
    {
        $key = "cost_{$action}";
        return (int) self::get($key, 0);
    }

    /**
     * Mesaj maliyetini getir
     */
    public static function getMessageCost(string $type): int
    {
        $key = "cost_message_{$type}";
        return (int) self::get($key, 1);
    }

    /**
     * Arama maliyetini getir
     */
    public static function getCallCost(string $type): int
    {
        $key = "cost_call_{$type}";
        return (int) self::get($key, $type === 'video' ? 50 : 30);
    }

    /**
     * Reklam ödülünü getir
     */
    public static function getAdReward(): int
    {
        return (int) self::get('reward_watch_ad', 5);
    }

    /**
     * Günlük reklam limitini getir
     */
    public static function getDailyAdLimit(): int
    {
        return (int) self::get('daily_ad_limit', 10);
    }

    /**
     * Bonus yüzdesini getir
     */
    public static function getBonusPercent(int $credits): int
    {
        if ($credits >= 1000) {
            return (int) self::get('bonus_tier_1000', 40);
        } elseif ($credits >= 500) {
            return (int) self::get('bonus_tier_500', 30);
        } elseif ($credits >= 250) {
            return (int) self::get('bonus_tier_250', 20);
        } elseif ($credits >= 100) {
            return (int) self::get('bonus_tier_100', 10);
        }
        return 0;
    }

    /**
     * Mesaj okuma maliyetini getir
     */
    public static function getMessageReadCost(string $type): int
    {
        $key = "cost_read_message_{$type}";
        return (int) self::get($key, 1);
    }

    /**
     * Arama başlatma maliyetini getir
     */
    public static function getCallStartCost(string $type): int
    {
        $key = "cost_call_{$type}_start";
        return (int) self::get($key, $type === 'video' ? 10 : 5);
    }

    /**
     * Arama dakika başı maliyetini getir
     */
    public static function getCallPerMinuteCost(string $type): int
    {
        $key = "cost_call_{$type}_per_minute";
        return (int) self::get($key, $type === 'video' ? 5 : 3);
    }

    /**
     * Sosyal etkileşim maliyetini getir
     */
    public static function getSocialCost(string $action): int
    {
        $key = "cost_{$action}";
        return (int) self::get($key, 1);
    }

    /**
     * Hediye ayarını getir
     */
    public static function getGiftSetting(string $key): int
    {
        return (int) self::get("gift_{$key}", 10);
    }

    /**
     * Profil maliyetini getir
     */
    public static function getProfileCost(string $action): int
    {
        $key = "cost_{$action}";
        return (int) self::get($key, 5);
    }

    /**
     * Hoşgeldin kredisini getir
     */
    public static function getWelcomeCredits(): int
    {
        return (int) self::get('welcome_credits', 50);
    }

    /**
     * Kategoriye göre ayarları getir
     */
    public static function getByCategory(string $category): array
    {
        self::loadCache();

        $result = [];
        foreach (self::$cache as $key => $setting) {
            if ($setting['category'] === $category) {
                $result[$key] = $setting;
            }
        }

        // Sort by sort_order
        uasort($result, fn($a, $b) => $a['sort_order'] <=> $b['sort_order']);

        return $result;
    }

    /**
     * Tüm kategorileri getir
     */
    public static function getAllCategories(): array
    {
        $db = Database::getInstance();
        return $db->query("SELECT * FROM v_settings_categories ORDER BY display_order")->fetchAll();
    }

    /**
     * Tüm ayarları kategorilere göre gruplu getir
     */
    public static function getAllGrouped(): array
    {
        self::loadCache();

        $grouped = [];
        foreach (self::$cache as $key => $setting) {
            $category = $setting['category'];
            if (!isset($grouped[$category])) {
                $grouped[$category] = [
                    'category' => $category,
                    'label' => self::getCategoryLabel($category),
                    'settings' => []
                ];
            }
            $grouped[$category]['settings'][$key] = $setting;
        }

        // Sort each category's settings
        foreach ($grouped as &$group) {
            uasort($group['settings'], fn($a, $b) => $a['sort_order'] <=> $b['sort_order']);
        }

        // Sort categories by predefined order
        $categoryOrder = ['message_costs', 'call_costs', 'profile_costs', 'ad_settings', 'bonus_settings', 'general'];
        uksort($grouped, function ($a, $b) use ($categoryOrder) {
            $posA = array_search($a, $categoryOrder);
            $posB = array_search($b, $categoryOrder);
            if ($posA === false)
                $posA = 999;
            if ($posB === false)
                $posB = 999;
            return $posA <=> $posB;
        });

        return array_values($grouped);
    }

    /**
     * Ayar güncelle
     */
    public static function set(string $key, $value, int $updatedBy): bool
    {
        $db = Database::getInstance();

        // Mevcut değeri al (log için)
        $current = $db->query(
            "SELECT setting_value, setting_type, min_value, max_value, is_editable FROM system_settings WHERE setting_key = ?",
            [$key]
        )->fetch();

        if (!$current) {
            return false;
        }

        if (!$current['is_editable']) {
            return false;
        }

        // Integer değer kontrolü
        if ($current['setting_type'] === 'integer') {
            $value = (int) $value;
            if ($current['min_value'] !== null && $value < $current['min_value']) {
                $value = $current['min_value'];
            }
            if ($current['max_value'] !== null && $value > $current['max_value']) {
                $value = $current['max_value'];
            }
        }

        try {
            // Ayarı güncelle
            $db->query(
                "UPDATE system_settings SET setting_value = ?, updated_by = ?, updated_at = NOW() WHERE setting_key = ?",
                [(string) $value, $updatedBy, $key]
            );

            // Cache'i temizle
            self::clearCache();

            // Değişiklik logu (ayar güncellemesini engellemez)
            try {
                $db->query(
                    "INSERT INTO settings_audit_log (setting_key, old_value, new_value, changed_by, ip_address, user_agent)
                     VALUES (?, ?, ?, ?, ?, ?)",
                    [
                        $key,
                        $current['setting_value'],
                        (string) $value,
                        $updatedBy,
                        $_SERVER['REMOTE_ADDR'] ?? null,
                        $_SERVER['HTTP_USER_AGENT'] ?? null
                    ]
                );
            } catch (\Exception $e) {
                // Audit log hatası ayar güncellemesini engellemez
                error_log("Settings audit log error for key '$key': " . $e->getMessage());
            }

            return true;
        } catch (\Exception $e) {
            return false;
        }
    }

    /**
     * Toplu ayar güncelle
     */
    public static function setMultiple(array $settings, int $updatedBy): array
    {
        $results = ['success' => [], 'failed' => []];

        foreach ($settings as $key => $value) {
            if (self::set($key, $value, $updatedBy)) {
                $results['success'][] = $key;
            } else {
                $results['failed'][] = $key;
            }
        }

        return $results;
    }

    /**
     * Tüm maliyetleri API için getir (Flutter'a gönderilecek)
     */
    public static function getCostsForAPI(): array
    {
        return [
            'message_send' => [
                'text' => self::getMessageCost('text'),
                'photo' => self::getMessageCost('photo'),
                'audio' => self::getMessageCost('audio'),
                'video' => self::getMessageCost('video'),
            ],
            'message_read' => [
                'photo' => self::getMessageReadCost('photo'),
                'audio' => self::getMessageReadCost('audio'),
                'video' => self::getMessageReadCost('video'),
            ],
            'call' => [
                'video_start' => self::getCallStartCost('video'),
                'video_per_minute' => self::getCallPerMinuteCost('video'),
                'audio_start' => self::getCallStartCost('audio'),
                'audio_per_minute' => self::getCallPerMinuteCost('audio'),
            ],
            'profile' => [
                'update_biography' => self::getCost('update_biography'),
                'read_biography' => self::getCost('read_biography'),
                'update_story' => self::getCost('update_story'),
                'read_story' => self::getCost('read_story'),
                'view_story' => (int) self::get('cost_view_story', 3),
                'story_upload' => (int) self::get('cost_story_upload', 20),
                'view_photo' => self::getCost('view_photo'),
                'add_profile_photo' => self::getCost('add_profile_photo'),
            ],
            'social' => [
                'like_profile' => self::getSocialCost('like_profile'),
                'swipe_like' => (int) self::get('cost_swipe_like', 1),
                'match_search' => self::getSocialCost('match_search'),
                'super_like' => self::getSocialCost('super_like'),
                'daily_free_swipes' => (int) self::get('daily_free_swipes', 10),
            ],
            'gift' => [
                'min_credits' => self::getGiftSetting('min_credits'),
                'max_credits' => self::getGiftSetting('max_credits'),
                'commission_percent' => self::getGiftSetting('commission_percent'),
            ],
            'ad' => [
                'reward' => self::getAdReward(),
                'daily_limit' => self::getDailyAdLimit(),
                'cooldown_seconds' => (int) self::get('ad_cooldown_seconds', 60),
            ],
            'bonus' => [
                'tier_100' => (int) self::get('bonus_tier_100', 10),
                'tier_250' => (int) self::get('bonus_tier_250', 20),
                'tier_500' => (int) self::get('bonus_tier_500', 30),
                'tier_1000' => (int) self::get('bonus_tier_1000', 40),
            ],
            'general' => [
                'welcome_credits' => self::getWelcomeCredits(),
                'max_message_length' => (int) self::get('max_message_length', 160),
            ],
        ];
    }

    /**
     * Cache yükle
     */
    private static function loadCache(): void
    {
        // Cache hala geçerli mi?
        if (self::$cache !== null && (time() - self::$cacheTime) < self::$cacheTTL) {
            return;
        }

        $db = Database::getInstance();
        $rows = $db->query("SELECT * FROM system_settings ORDER BY category, sort_order")->fetchAll();

        self::$cache = [];
        foreach ($rows as $row) {
            self::$cache[$row['setting_key']] = $row;
        }
        self::$cacheTime = time();
    }

    /**
     * Cache temizle
     */
    public static function clearCache(): void
    {
        self::$cache = null;
        self::$cacheTime = 0;
    }

    /**
     * Değeri tipine göre dönüştür
     */
    private static function castValue(string $value, string $type)
    {
        return match ($type) {
            'integer' => (int) $value,
            'decimal' => (float) $value,
            'boolean' => filter_var($value, FILTER_VALIDATE_BOOLEAN),
            'json' => json_decode($value, true),
            default => $value,
        };
    }

    /**
     * Kategori etiketini getir
     */
    private static function getCategoryLabel(string $category): string
    {
        $labels = [
            'message_send_costs' => 'Mesaj Gönderim Maliyetleri',
            'message_read_costs' => 'Mesaj Okuma Maliyetleri',
            'call_costs' => 'Arama Maliyetleri',
            'profile_costs' => 'Profil Maliyetleri',
            'social_costs' => 'Sosyal Etkileşim Maliyetleri',
            'gift_costs' => 'Hediye Ayarları',
            'ad_settings' => 'Reklam Ayarları',
            'bonus_settings' => 'Bonus Ayarları',
            'general' => 'Genel Ayarlar',
        ];

        return $labels[$category] ?? ucfirst($category);
    }
}
