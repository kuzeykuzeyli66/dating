<?php
/**
 * DatingTP - Debug: FCM Token ve user_devices Kontrolü
 */

ini_set('display_errors', 1);
error_reporting(E_ALL);

$dbConfig = require __DIR__ . '/config/database.php';

echo "<h2>FCM Token Debug</h2>";

try {
    $pdo = new PDO(
        "mysql:host={$dbConfig['host']};dbname={$dbConfig['database']};charset=utf8mb4",
        $dbConfig['username'],
        $dbConfig['password'],
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
    );
    echo "<p style='color:green;'>✓ Veritabanı bağlantısı başarılı</p>";

    // 1. user_devices tablosu var mı?
    echo "<h3>1. user_devices Tablosu Kontrolü</h3>";
    $tables = $pdo->query("SHOW TABLES LIKE 'user_devices'")->fetchAll();
    if (count($tables) > 0) {
        echo "<p style='color:green;'>✓ user_devices tablosu mevcut</p>";

        // Tablo yapısını göster
        echo "<h4>Tablo Yapısı:</h4>";
        $columns = $pdo->query("DESCRIBE user_devices")->fetchAll(PDO::FETCH_ASSOC);
        echo "<table border='1' cellpadding='5'><tr><th>Field</th><th>Type</th><th>Null</th><th>Key</th><th>Default</th></tr>";
        foreach ($columns as $col) {
            echo "<tr><td>{$col['Field']}</td><td>{$col['Type']}</td><td>{$col['Null']}</td><td>{$col['Key']}</td><td>{$col['Default']}</td></tr>";
        }
        echo "</table>";
    } else {
        echo "<p style='color:red;'>❌ user_devices tablosu YOK!</p>";
        echo "<p>Şu scripti çalıştırın: <a href='create_notification_tables.php'>create_notification_tables.php</a></p>";
    }

    // 2. user_devices kayıtları
    echo "<h3>2. Kayıtlı Cihazlar</h3>";
    $devices = $pdo->query("SELECT ud.*, u.nickname, u.email 
                            FROM user_devices ud 
                            LEFT JOIN users u ON u.id = ud.user_id 
                            ORDER BY ud.created_at DESC 
                            LIMIT 20")->fetchAll(PDO::FETCH_ASSOC);

    if (count($devices) > 0) {
        echo "<p>Toplam: " . count($devices) . " kayıt</p>";
        echo "<table border='1' cellpadding='5'>";
        echo "<tr><th>ID</th><th>User ID</th><th>Nickname</th><th>Device Type</th><th>FCM Token (ilk 50)</th><th>Active</th><th>Created</th></tr>";
        foreach ($devices as $d) {
            $active = $d['is_active'] ? '✓' : '✗';
            $token = substr($d['fcm_token'], 0, 50) . '...';
            echo "<tr><td>{$d['id']}</td><td>{$d['user_id']}</td><td>{$d['nickname']}</td><td>{$d['device_type']}</td><td>{$token}</td><td>{$active}</td><td>{$d['created_at']}</td></tr>";
        }
        echo "</table>";
    } else {
        echo "<p style='color:orange;'>⚠️ Hiç cihaz kaydı yok!</p>";
    }

    // 3. notifications tablosu
    echo "<h3>3. notifications Tablosu Kontrolü</h3>";
    $tables = $pdo->query("SHOW TABLES LIKE 'notifications'")->fetchAll();
    if (count($tables) > 0) {
        echo "<p style='color:green;'>✓ notifications tablosu mevcut</p>";

        $count = $pdo->query("SELECT COUNT(*) as c FROM notifications")->fetch()['c'];
        echo "<p>Toplam bildirim: $count</p>";

        // Son 5 bildirim
        $notifications = $pdo->query("SELECT n.*, u.nickname 
                                      FROM notifications n 
                                      LEFT JOIN users u ON u.id = n.user_id 
                                      ORDER BY n.created_at DESC 
                                      LIMIT 5")->fetchAll(PDO::FETCH_ASSOC);
        if (count($notifications) > 0) {
            echo "<h4>Son 5 Bildirim:</h4>";
            echo "<table border='1' cellpadding='5'>";
            echo "<tr><th>ID</th><th>User</th><th>Type</th><th>Title</th><th>Push Sent</th><th>Created</th></tr>";
            foreach ($notifications as $n) {
                $pushSent = $n['push_sent'] ? '✓' : '✗';
                echo "<tr><td>{$n['id']}</td><td>{$n['nickname']} ({$n['user_id']})</td><td>{$n['type']}</td><td>{$n['title']}</td><td>{$pushSent}</td><td>{$n['created_at']}</td></tr>";
            }
            echo "</table>";
        }
    } else {
        echo "<p style='color:red;'>❌ notifications tablosu YOK!</p>";
    }

    // 4. Firebase service account kontrolü
    echo "<h3>4. Firebase Service Account</h3>";
    $saPath = __DIR__ . '/config/firebase-service-account.json';
    if (file_exists($saPath)) {
        echo "<p style='color:green;'>✓ firebase-service-account.json mevcut</p>";
        $content = json_decode(file_get_contents($saPath), true);
        echo "<p>Project ID: " . ($content['project_id'] ?? 'N/A') . "</p>";
        echo "<p>Client Email: " . ($content['client_email'] ?? 'N/A') . "</p>";
    } else {
        echo "<p style='color:red;'>❌ firebase-service-account.json BULUNAMADI!</p>";
        echo "<p>Beklenen konum: $saPath</p>";
    }

    // 5. Google Client kontrolü
    echo "<h3>5. Google API Client</h3>";
    if (class_exists('Google\\Client')) {
        echo "<p style='color:green;'>✓ Google API Client yüklü</p>";
    } else {
        echo "<p style='color:red;'>❌ Google API Client yüklü DEĞİL!</p>";
        echo "<p>Çözüm: <code>composer require google/apiclient</code></p>";
    }

} catch (PDOException $e) {
    echo "<p style='color:red;'>HATA: " . $e->getMessage() . "</p>";
} catch (Exception $e) {
    echo "<p style='color:red;'>HATA: " . $e->getMessage() . "</p>";
}
?>