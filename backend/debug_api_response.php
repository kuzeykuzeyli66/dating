<?php
/**
 * Debug: Tam API Response Test
 */
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

header('Content-Type: application/json');

$db = Database::getInstance();

// Test için ilk müşteriyi bul
$customer = $db->query("SELECT id, nickname FROM users WHERE type = 'customer' LIMIT 1")->fetch();

$result = [
    'test_customer' => $customer,
    'bot_call_blocks_table' => [],
    'sample_users_api_response' => [],
];

// bot_call_blocks tablosu
$blocks = $db->query("SELECT * FROM bot_call_blocks ORDER BY id DESC LIMIT 10")->fetchAll();
$result['bot_call_blocks_table'] = $blocks;
$result['bot_call_blocks_count'] = count($blocks);

if ($customer) {
    // Müşterinin aradığı botları bul
    $calledBots = $db->query(
        "SELECT bot_id, call_type FROM bot_call_blocks WHERE customer_id = ?",
        [$customer['id']]
    )->fetchAll();
    $result['customer_called_bots'] = $calledBots;

    // Simüle edilmiş API response (UserController index() metodunun yaptığı gibi)
    $users = $db->query("
        SELECT u.*, 
            COALESCE(up.profile_photo, (SELECT file_path FROM user_media WHERE user_id = u.id AND is_profile_photo = 1 LIMIT 1)) as profile_photo, 
            up.biography,
            (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'video') as video_count,
            (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'audio') as audio_count
        FROM users u 
        LEFT JOIN user_profiles up ON u.id = up.user_id 
        WHERE u.type = 'bot' AND u.deleted_at IS NULL
        LIMIT 5
    ")->fetchAll();

    foreach ($users as $row) {
        // Müşteri bu botu daha önce aramış mı?
        $videoBlock = $db->query(
            "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'video'",
            [$row['id'], $customer['id']]
        )->fetch();
        $audioBlock = $db->query(
            "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'audio'",
            [$row['id'], $customer['id']]
        )->fetch();

        $result['sample_users_api_response'][] = [
            'id' => (int) $row['id'],
            'nickname' => $row['nickname'],
            'type' => $row['type'],
            'has_video_call' => ((int) $row['video_count']) > 0,
            'has_audio_call' => ((int) $row['audio_count']) > 0,
            'already_called_video' => $videoBlock !== false,
            'already_called_audio' => $audioBlock !== false,
            '_debug_video_block_raw' => $videoBlock,
            '_debug_audio_block_raw' => $audioBlock,
        ];
    }
}

echo json_encode($result, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
