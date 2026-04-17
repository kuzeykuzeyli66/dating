<?php
/**
 * Debug: Story View 500 hatası - neden oluşuyor?
 */
header('Content-Type: application/json; charset=utf-8');

error_reporting(E_ALL);
ini_set('display_errors', 1);

require_once __DIR__ . '/bootstrap.php';

use App\Core\Database;
use App\Services\SettingsService;

$db = Database::getInstance();

$result = [
    'checks' => [],
    'errors' => [],
];

// 1. cost_view_story ayarı var mı?
try {
    $setting = $db->query("SELECT * FROM system_settings WHERE setting_key = 'cost_view_story'")->fetch();
    $result['checks']['cost_view_story_setting'] = $setting ? $setting : 'NOT_FOUND';
} catch (Exception $e) {
    $result['errors']['cost_view_story'] = $e->getMessage();
}

// 2. bot_media_views tablosu var mı?
try {
    $tableExists = $db->query("SHOW TABLES LIKE 'bot_media_views'")->fetch();
    $result['checks']['bot_media_views_table'] = $tableExists ? 'EXISTS' : 'NOT_EXISTS';

    if ($tableExists) {
        $columns = $db->query("SHOW COLUMNS FROM bot_media_views")->fetchAll();
        $result['checks']['bot_media_views_columns'] = array_column($columns, 'Field');
    }
} catch (Exception $e) {
    $result['errors']['bot_media_views'] = $e->getMessage();
}

// 3. story_views tablosu credits_spent sütunu var mı?
try {
    $column = $db->query("SHOW COLUMNS FROM story_views LIKE 'credits_spent'")->fetch();
    $result['checks']['story_views_credits_spent'] = $column ? 'EXISTS' : 'NOT_EXISTS';
} catch (Exception $e) {
    $result['errors']['story_views'] = $e->getMessage();
}

// 4. SettingsService çalışıyor mu?
try {
    $cost = SettingsService::get('cost_view_story', 3);
    $result['checks']['settings_service'] = "cost_view_story = $cost";
} catch (Exception $e) {
    $result['errors']['settings_service'] = $e->getMessage();
}

// 5. bot_call_blocks tablosu kontrol
try {
    $blocks = $db->query("SELECT * FROM bot_call_blocks ORDER BY created_at DESC LIMIT 10")->fetchAll();
    $result['checks']['bot_call_blocks'] = $blocks;
} catch (Exception $e) {
    $result['errors']['bot_call_blocks'] = $e->getMessage();
}

echo json_encode($result, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
