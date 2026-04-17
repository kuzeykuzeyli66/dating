<?php
/**
 * Story sistemi tam kontrol
 */

header('Content-Type: application/json');

require_once __DIR__ . '/Core/Database.php';

try {
    $db = \App\Core\Database::getInstance();

    $checks = [];

    // 1. cost_view_story ayarı var mı?
    $costSetting = $db->query("SELECT * FROM system_settings WHERE setting_key = 'cost_view_story'")->fetch();
    $checks['cost_view_story'] = $costSetting ? [
        'exists' => true,
        'value' => $costSetting['setting_value']
    ] : [
        'exists' => false,
        'fix' => "INSERT INTO system_settings (setting_key, setting_value, setting_type, category) VALUES ('cost_view_story', '3', 'integer', 'profile_costs')"
    ];

    // 2. bot_media_views tablosu var mı?
    $botMediaViewsTable = $db->query("SHOW TABLES LIKE 'bot_media_views'")->fetch();
    $checks['bot_media_views_table'] = $botMediaViewsTable ? 'EXISTS ✅' : 'NOT EXISTS ❌';

    // 3. story_views credits_spent kolonu var mı?
    try {
        $storyViewsColumns = $db->query("DESCRIBE story_views")->fetchAll();
        $columnNames = array_column($storyViewsColumns, 'Field');
        $checks['story_views_credits_spent'] = in_array('credits_spent', $columnNames) ? 'EXISTS ✅' : 'NOT EXISTS ❌';
    } catch (Exception $e) {
        $checks['story_views_credits_spent'] = 'TABLE NOT FOUND';
    }

    // 4. StoryController.php var mı ve güncel mi?
    $storyControllerPath = __DIR__ . '/Controllers/Api/V1/StoryController.php';
    $storyControllerContent = file_get_contents($storyControllerPath);
    $checks['story_controller'] = [
        'exists' => file_exists($storyControllerPath),
        'has_spend_credits' => strpos($storyControllerContent, 'spendCredits') !== false,
        'has_cost_view_story' => strpos($storyControllerContent, 'cost_view_story') !== false,
        'last_modified' => date('Y-m-d H:i:s', filemtime($storyControllerPath))
    ];

    // 5. SettingsService var mı?
    $settingsServicePath = __DIR__ . '/Services/SettingsService.php';
    $checks['settings_service'] = file_exists($settingsServicePath) ? 'EXISTS ✅' : 'NOT EXISTS ❌';

    // Yoksa hepsini oluştur
    $fixes = [];

    if (!$costSetting) {
        $db->query("INSERT INTO system_settings (setting_key, setting_value, setting_type, category, label, description) 
                    VALUES ('cost_view_story', '3', 'integer', 'profile_costs', 'Story İzleme', 'Story izleme maliyeti')
                    ON DUPLICATE KEY UPDATE setting_value = '3'");
        $fixes[] = 'cost_view_story ayarı eklendi';
    }

    if (!$botMediaViewsTable) {
        $db->query("CREATE TABLE IF NOT EXISTS bot_media_views (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            media_id INT UNSIGNED NOT NULL,
            viewer_id INT UNSIGNED NOT NULL,
            viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            UNIQUE KEY uk_media_viewer (media_id, viewer_id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
        $fixes[] = 'bot_media_views tablosu oluşturuldu';
    }

    echo json_encode([
        'checks' => $checks,
        'fixes_applied' => $fixes,
        'message' => count($fixes) > 0 ? 'Düzeltmeler uygulandı, tekrar dene!' : 'Tüm kontroller tamam, StoryController güncel mi kontrol et'
    ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);

} catch (Exception $e) {
    echo json_encode([
        'error' => $e->getMessage()
    ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
}
