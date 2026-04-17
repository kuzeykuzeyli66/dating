<?php
/**
 * Debug: Customer Stories Tablosu Durumu
 */

ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once __DIR__ . '/../autoload.php';

use App\Core\Database;

echo "<h1>Customer Stories Debug</h1>";

$db = Database::getInstance();

// 1. Direkt sayım
echo "<h2>1. Tablo Sayımları</h2>";
$counts = $db->query("
    SELECT 
        COUNT(*) as total,
        COUNT(CASE WHEN status = 'pending' THEN 1 END) as pending,
        COUNT(CASE WHEN status = 'approved' THEN 1 END) as approved,
        COUNT(CASE WHEN status = 'rejected' THEN 1 END) as rejected
    FROM customer_stories
")->fetch();
echo "<pre>" . print_r($counts, true) . "</pre>";

// 2. Tüm pending kayıtları göster
echo "<h2>2. Bekleyen Storiler (RAW)</h2>";
$pending = $db->query("SELECT * FROM customer_stories WHERE status = 'pending'")->fetchAll();
echo "<p>Sonuç sayısı: <strong>" . count($pending) . "</strong></p>";
echo "<table border='1' cellpadding='5'>";
echo "<tr><th>ID</th><th>user_id</th><th>status</th><th>media_type</th><th>media_path</th><th>created_at</th></tr>";
foreach ($pending as $s) {
    echo "<tr>";
    echo "<td>{$s['id']}</td>";
    echo "<td>{$s['user_id']}</td>";
    echo "<td>{$s['status']}</td>";
    echo "<td>{$s['media_type']}</td>";
    echo "<td>{$s['media_path']}</td>";
    echo "<td>{$s['created_at']}</td>";
    echo "</tr>";
}
echo "</table>";

// 3. JOIN ile sorgula (stories.php'deki gibi)
echo "<h2>3. JOIN ile Sorgu (stories.php gibi)</h2>";
try {
    $joinResult = $db->query("
        SELECT s.*, u.nickname, u.email, u.gender, up.profile_photo
        FROM customer_stories s
        JOIN users u ON u.id = s.user_id
        LEFT JOIN user_profiles up ON up.user_id = u.id
        WHERE s.status = 'pending'
        ORDER BY s.created_at ASC
    ");
    $joinedPending = $joinResult ? $joinResult->fetchAll() : [];
    echo "<p>JOIN sonuç sayısı: <strong>" . count($joinedPending) . "</strong></p>";

    if (count($pending) > 0 && count($joinedPending) == 0) {
        echo "<p style='color:red; font-weight:bold;'>⚠️ SORUN: Pending storiler var ama JOIN sonucu boş!</p>";
        echo "<p>Bu, user_id değerlerinin users tablosunda olmadığı anlamına geliyor.</p>";

        // Hangi user_id'ler eksik?
        echo "<h3>Eksik User ID'ler:</h3>";
        foreach ($pending as $s) {
            $userExists = $db->query("SELECT id, nickname FROM users WHERE id = ?", [$s['user_id']])->fetch();
            if ($userExists) {
                echo "<p style='color:green;'>✓ User #{$s['user_id']} ({$userExists['nickname']}) mevcut</p>";
            } else {
                echo "<p style='color:red;'>✗ User #{$s['user_id']} BULUNAMADI!</p>";
            }
        }
    }
} catch (Exception $e) {
    echo "<p style='color:red;'>JOIN Hatası: " . $e->getMessage() . "</p>";
}

// 4. Tablo yapısı
echo "<h2>4. customer_stories Tablo Yapısı</h2>";
try {
    $columns = $db->query("DESCRIBE customer_stories")->fetchAll();
    echo "<table border='1' cellpadding='5'>";
    echo "<tr><th>Field</th><th>Type</th><th>Null</th><th>Key</th><th>Default</th></tr>";
    foreach ($columns as $col) {
        echo "<tr>";
        echo "<td>{$col['Field']}</td>";
        echo "<td>{$col['Type']}</td>";
        echo "<td>{$col['Null']}</td>";
        echo "<td>{$col['Key']}</td>";
        echo "<td>{$col['Default']}</td>";
        echo "</tr>";
    }
    echo "</table>";
} catch (Exception $e) {
    echo "<p style='color:red;'>Tablo yapısı hatası: " . $e->getMessage() . "</p>";
}
