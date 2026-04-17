<?php
/**
 * DatingTP - Bot Media AJAX Endpoint
 * messages.php'de botun medya dosyalarını göstermek için
 */
require_once 'auth_check.php';

header('Content-Type: application/json');

// bot_media_folders tablosunu kontrol et / oluştur
try {
    $db->query("SELECT 1 FROM bot_media_folders LIMIT 1");
} catch (Exception $e) {
    $db->query("
        CREATE TABLE IF NOT EXISTS bot_media_folders (
            id INT AUTO_INCREMENT PRIMARY KEY,
            bot_id INT NOT NULL,
            media_type ENUM('photo_message', 'video_message', 'audio_message') NOT NULL,
            folder_name VARCHAR(255) NOT NULL,
            sort_order INT DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            INDEX idx_bot_media_type (bot_id, media_type)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ");
}

// bot_media tablosuna folder_id ekle (yoksa)
try {
    $db->query("SELECT folder_id FROM bot_media LIMIT 1");
} catch (Exception $e) {
    $db->query("ALTER TABLE bot_media ADD COLUMN folder_id INT NULL DEFAULT NULL AFTER media_type");
}

$botId = isset($_GET['bot_id']) ? (int) $_GET['bot_id'] : 0;
$mediaType = $_GET['media_type'] ?? 'all'; // photo_message, video_message, audio_message, all

if ($botId <= 0) {
    echo json_encode(['success' => false, 'message' => 'Bot ID gerekli']);
    exit;
}

// Klasörleri getir
$folders = $db->query("
    SELECT * FROM bot_media_folders
    WHERE bot_id = ?
    " . ($mediaType !== 'all' ? "AND media_type = ?" : "") . "
    ORDER BY media_type, sort_order, folder_name
", $mediaType !== 'all' ? [$botId, $mediaType] : [$botId])->fetchAll();

// Medyaları getir
$media = $db->query("
    SELECT bm.*, bmf.folder_name
    FROM bot_media bm
    LEFT JOIN bot_media_folders bmf ON bmf.id = bm.folder_id
    WHERE bm.bot_id = ? AND bm.media_type IN ('photo_message', 'video_message', 'audio_message')
    " . ($mediaType !== 'all' ? "AND bm.media_type = ?" : "") . "
    ORDER BY bm.media_type, bm.folder_id, bm.created_at DESC
", $mediaType !== 'all' ? [$botId, $mediaType] : [$botId])->fetchAll();

// Medyayı tip ve klasöre göre organize et
$organized = [
    'photo_message' => ['_none' => []],
    'video_message' => ['_none' => []],
    'audio_message' => ['_none' => []],
];

// Klasörleri ekle
foreach ($folders as $f) {
    $organized[$f['media_type']][$f['id']] = [
        'folder_id' => $f['id'],
        'folder_name' => $f['folder_name'],
        'items' => []
    ];
}

// Medyaları yerleştir
foreach ($media as $m) {
    $folderId = $m['folder_id'] ?: '_none';
    $item = [
        'id' => $m['id'],
        'file_path' => $m['file_path'],
        'media_type' => $m['media_type'],
        'folder_name' => $m['folder_name'],
        'created_at' => $m['created_at'],
    ];

    if ($folderId === '_none') {
        $organized[$m['media_type']]['_none'][] = $item;
    } else {
        if (!isset($organized[$m['media_type']][$folderId])) {
            $organized[$m['media_type']][$folderId] = [
                'folder_id' => $folderId,
                'folder_name' => $m['folder_name'] ?? 'Bilinmeyen',
                'items' => []
            ];
        }
        $organized[$m['media_type']][$folderId]['items'][] = $item;
    }
}

// Sayıları hesapla
$counts = [
    'photo_message' => count(array_filter($media, fn($m) => $m['media_type'] === 'photo_message')),
    'video_message' => count(array_filter($media, fn($m) => $m['media_type'] === 'video_message')),
    'audio_message' => count(array_filter($media, fn($m) => $m['media_type'] === 'audio_message')),
];

echo json_encode([
    'success' => true,
    'bot_id' => $botId,
    'counts' => $counts,
    'organized' => $organized,
]);
