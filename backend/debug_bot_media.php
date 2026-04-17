<?php
/**
 * DEBUG: Bot Media Kontrol
 * Bot ID 3, 5, 6 için bot_media kayıtlarını kontrol et
 */

require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

$db = Database::getInstance();

echo "<h1>Bot Media Debug</h1>";

// Bot ID 3 için API ile aynı SQL'i test et
echo "<h2>API Endpoint SQL Test (Bot ID 3)</h2>";

// UserController index metodu SQL'i - TAM AYNI
$page = 1;
$perPage = 20;
$offset = 0;
$whereClause = "u.type IN ('customer', 'bot') AND u.deleted_at IS NULL AND u.is_banned = 0";

$sql = "SELECT u.*, 
        COALESCE(up.profile_photo, (SELECT file_path FROM user_media WHERE user_id = u.id AND is_profile_photo = 1 LIMIT 1)) as profile_photo, 
        up.biography,
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'video') as video_count,
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'audio') as audio_count
        FROM users u 
        LEFT JOIN user_profiles up ON u.id = up.user_id 
        WHERE {$whereClause} 
        ORDER BY u.created_at DESC
        LIMIT {$perPage} OFFSET {$offset}";

echo "<p>SQL:</p><pre>" . htmlspecialchars($sql) . "</pre>";

$stmt = $db->query($sql, []);
echo "<pre>";
while ($row = $stmt->fetch()) {
    if ($row['type'] == 'bot') {
        echo "Bot ID: " . $row['id'] . " (" . $row['nickname'] . ")\n";
        echo "  video_count: " . $row['video_count'] . "\n";
        echo "  audio_count: " . $row['audio_count'] . "\n";
        echo "  has_video_call: " . ($row['video_count'] > 0 ? 'TRUE' : 'FALSE') . "\n";
        echo "  has_audio_call: " . ($row['audio_count'] > 0 ? 'TRUE' : 'FALSE') . "\n\n";
    }
}
echo "</pre>";

echo "<h2>API Response Format (JSON)</h2>";
// Aynı SQL tekrar
$stmt2 = $db->query($sql, []);
$users = [];
while ($row = $stmt2->fetch()) {
    if ($row['type'] == 'bot') {
        $users[] = [
            'id' => (int) $row['id'],
            'type' => $row['type'],
            'nickname' => $row['nickname'],
            'gender' => $row['gender'],
            'is_online' => (bool) $row['is_online'],
            'profile_photo' => $row['profile_photo'],
            'has_video_call' => $row['video_count'] > 0,
            'has_audio_call' => $row['audio_count'] > 0,
        ];
    }
}
echo "<pre>" . json_encode($users, JSON_PRETTY_PRINT) . "</pre>";

$botIds = [3, 5, 6];

foreach ($botIds as $botId) {
    echo "<h2>Bot ID: $botId</h2>";

    // bot_media tablosundan kayıtları getir
    $media = $db->query("SELECT * FROM bot_media WHERE bot_id = ?", [$botId])->fetchAll();

    echo "<h3>bot_media kayıtları:</h3>";
    if (empty($media)) {
        echo "<p style='color:red;'>KAYIT YOK!</p>";
    } else {
        echo "<pre>";
        print_r($media);
        echo "</pre>";
    }

    // Video count
    $videoCount = $db->query("SELECT COUNT(*) as c FROM bot_media WHERE bot_id = ? AND media_type = 'video'", [$botId])->fetch()['c'];
    echo "<p>Video count (media_type='video'): <strong>$videoCount</strong></p>";

    // Audio count
    $audioCount = $db->query("SELECT COUNT(*) as c FROM bot_media WHERE bot_id = ? AND media_type = 'audio'", [$botId])->fetch()['c'];
    echo "<p>Audio count (media_type='audio'): <strong>$audioCount</strong></p>";

    // user_profiles kontrolü
    $profile = $db->query("SELECT has_video_call, has_audio_call FROM user_profiles WHERE user_id = ?", [$botId])->fetch();
    echo "<h3>user_profiles:</h3>";
    if ($profile) {
        echo "<p>has_video_call: " . ($profile['has_video_call'] ?? 'NULL') . "</p>";
        echo "<p>has_audio_call: " . ($profile['has_audio_call'] ?? 'NULL') . "</p>";
    } else {
        echo "<p style='color:red;'>Profil kaydı yok!</p>";
    }

    echo "<hr>";
}

echo "<h2>UserController SQL Test</h2>";
// UserController'daki SQL'i test et
$sql = "SELECT u.*, 
        COALESCE(up.profile_photo, (SELECT file_path FROM user_media WHERE user_id = u.id AND is_profile_photo = 1 LIMIT 1)) as profile_photo, 
        up.biography,
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'video') as video_count,
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'audio') as audio_count
        FROM users u 
        LEFT JOIN user_profiles up ON u.id = up.user_id 
        WHERE u.id IN (3, 5, 6) AND u.type = 'bot'";

$users = $db->query($sql)->fetchAll();
echo "<pre>";
foreach ($users as $user) {
    echo "ID: " . $user['id'] . "\n";
    echo "  video_count: " . $user['video_count'] . "\n";
    echo "  audio_count: " . $user['audio_count'] . "\n";
    echo "  has_video_call: " . ($user['video_count'] > 0 ? 'TRUE' : 'FALSE') . "\n";
    echo "  has_audio_call: " . ($user['audio_count'] > 0 ? 'TRUE' : 'FALSE') . "\n\n";
}
echo "</pre>";
