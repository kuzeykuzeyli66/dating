<?php
/**
 * Debug: user_media tablosundaki fotoğrafları kontrol et
 */

ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once __DIR__ . '/../autoload.php';

use App\Core\Database;

echo "<h1>user_media Tablosu</h1>";

$db = Database::getInstance();

// Tüm fotoğrafları getir
$photos = $db->query("
    SELECT * FROM user_media 
    ORDER BY created_at DESC 
    LIMIT 10
")->fetchAll();

if (empty($photos)) {
    echo "<p>Hiç fotoğraf yok</p>";
} else {
    echo "<table border='1' cellpadding='10' style='border-collapse: collapse;'>";
    echo "<tr><th>ID</th><th>User ID</th><th>Type</th><th>file_path</th><th>is_approved</th><th>Dosya Var mı?</th><th>Preview</th></tr>";

    foreach ($photos as $photo) {
        $fullPath = __DIR__ . '/../uploads/' . $photo['file_path'];
        $exists = file_exists($fullPath) ? '✅ VAR' : '❌ YOK';

        echo "<tr>";
        echo "<td>{$photo['id']}</td>";
        echo "<td>{$photo['user_id']}</td>";
        echo "<td>{$photo['type']}</td>";
        echo "<td style='font-family:monospace;'>{$photo['file_path']}</td>";
        echo "<td>{$photo['is_approved']}</td>";
        echo "<td>$exists<br><small>$fullPath</small></td>";
        echo "<td><img src='serve_media.php?path=" . urlencode($photo['file_path']) . "' width='100' onerror=\"this.src='https://via.placeholder.com/100?text=ERROR'\"></td>";
        echo "</tr>";
    }
    echo "</table>";
}

echo "<hr><h2>uploads/profiles dizini</h2>";
$profilesDir = __DIR__ . '/../uploads/profiles';
if (is_dir($profilesDir)) {
    echo "<pre>";
    $iterator = new RecursiveIteratorIterator(
        new RecursiveDirectoryIterator($profilesDir, RecursiveDirectoryIterator::SKIP_DOTS),
        RecursiveIteratorIterator::SELF_FIRST
    );
    foreach ($iterator as $file) {
        $relativePath = str_replace($profilesDir, 'profiles', $file->getPathname());
        $relativePath = str_replace('\\', '/', $relativePath);
        echo $relativePath . ($file->isDir() ? '/' : ' (' . $file->getSize() . ' bytes)') . "\n";
    }
    echo "</pre>";
} else {
    echo "<p>❌ profiles dizini yok!</p>";
}
