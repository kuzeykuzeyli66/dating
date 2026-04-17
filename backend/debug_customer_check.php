<?php
/**
 * Debug: API'nin tam olarak ne döndürdüğünü test et
 */
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

header('Content-Type: application/json');

$db = Database::getInstance();

// İlk müşteriyi bul (test)
$testCustomerId = 7; // KuzeyTest

$result = [
    'test_customer_id' => $testCustomerId,
    'bots_with_call_check' => [],
];

// Bot listesini çek ve already_called kontrol et
$users = $db->query("
    SELECT u.*, 
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'video') as video_count,
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'audio') as audio_count
    FROM users u 
    WHERE u.type = 'bot' AND u.deleted_at IS NULL
    LIMIT 10
")->fetchAll();

foreach ($users as $row) {
    // AYNI KOD - UserController index() metodundan
    $userData = [
        'id' => (int) $row['id'],
        'nickname' => $row['nickname'],
        'type' => $row['type'],
        'has_video_call' => ((int) $row['video_count']) > 0,
        'has_audio_call' => ((int) $row['audio_count']) > 0,
    ];

    // Müşteri bu botu daha önce aramış mı? (bot_call_blocks tablosundan)
    if ($row['type'] === 'bot') {
        $videoBlock = $db->query(
            "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'video'",
            [$row['id'], $testCustomerId]
        )->fetch();
        $audioBlock = $db->query(
            "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'audio'",
            [$row['id'], $testCustomerId]
        )->fetch();
        $userData['already_called_video'] = $videoBlock !== false;
        $userData['already_called_audio'] = $audioBlock !== false;
        $userData['_debug_sql_video'] = "bot_id={$row['id']}, customer_id={$testCustomerId}";
        $userData['_debug_video_result'] = $videoBlock;
    } else {
        $userData['already_called_video'] = false;
        $userData['already_called_audio'] = false;
    }

    $result['bots_with_call_check'][] = $userData;
}

// Şimdi aynı SQL'i çalıştır ama customer_id=11 ile (ufff kullanıcısı)
$result['check_for_customer_11'] = [];
foreach ($users as $row) {
    if ($row['type'] === 'bot') {
        $videoBlock = $db->query(
            "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'video'",
            [$row['id'], 11]
        )->fetch();
        $result['check_for_customer_11'][] = [
            'bot_id' => $row['id'],
            'bot_nickname' => $row['nickname'],
            'already_called_video_for_customer_11' => $videoBlock !== false,
        ];
    }
}

echo json_encode($result, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
