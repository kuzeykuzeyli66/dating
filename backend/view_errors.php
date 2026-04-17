<?php
/**
 * Error Log Viewer - Son hataları göster
 */

ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once __DIR__ . '/autoload.php';

use App\Core\Database;

echo "<h1>Son API Hataları</h1>";

$db = Database::getInstance();

// Son 10 hata
$errors = $db->query("
    SELECT * FROM error_logs 
    ORDER BY created_at DESC 
    LIMIT 10
")->fetchAll();

if (empty($errors)) {
    echo "<p>Hiç hata kaydı yok</p>";
} else {
    echo "<table border='1' cellpadding='10' style='border-collapse: collapse; font-family: monospace;'>";
    echo "<tr><th>ID</th><th>Level</th><th>Message</th><th>File</th><th>Line</th><th>Time</th></tr>";

    foreach ($errors as $err) {
        echo "<tr>";
        echo "<td>{$err['id']}</td>";
        echo "<td>{$err['level']}</td>";
        echo "<td style='max-width:400px; word-wrap:break-word;'>" . htmlspecialchars($err['message']) . "</td>";
        echo "<td style='font-size:11px;'>" . basename($err['file']) . "</td>";
        echo "<td>{$err['line']}</td>";
        echo "<td>{$err['created_at']}</td>";
        echo "</tr>";

        // Stack trace varsa göster
        if (!empty($err['trace'])) {
            echo "<tr><td colspan='6' style='background:#f5f5f5; font-size:11px;'>";
            echo "<details><summary>Stack Trace</summary><pre>" . htmlspecialchars($err['trace']) . "</pre></details>";
            echo "</td></tr>";
        }
    }
    echo "</table>";
}

echo "<hr><p><a href='?clear=1'>Tüm hataları temizle</a></p>";

if (isset($_GET['clear'])) {
    $db->query("DELETE FROM error_logs");
    echo "<p style='color:green;'>Hatalar temizlendi! <a href='view_errors.php'>Yenile</a></p>";
}
