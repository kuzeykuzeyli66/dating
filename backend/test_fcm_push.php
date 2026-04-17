<?php
/**
 * DatingTP - Test FCM Push Notification
 * Tek bir kullanıcıya test push gönderir
 */

ini_set('display_errors', 1);
error_reporting(E_ALL);

echo "<h2>FCM Push Test</h2>";

// Composer autoload
$autoloadPath = __DIR__ . '/vendor/autoload.php';
if (file_exists($autoloadPath)) {
    require_once $autoloadPath;
    echo "<p style='color:green;'>✓ Composer autoload yüklendi: $autoloadPath</p>";
} else {
    echo "<p style='color:red;'>❌ Autoload bulunamadı: $autoloadPath</p>";
    exit;
}

// Google\Client kontrolü
echo "<h3>1. Google API Client Kontrolü</h3>";
if (class_exists('Google\Client')) {
    echo "<p style='color:green;'>✓ Google\Client sınıfı mevcut</p>";
} else {
    echo "<p style='color:red;'>❌ Google\Client sınıfı BULUNAMADI</p>";
    echo "<p>Çözüm: <code>composer require google/apiclient</code></p>";
    exit;
}

// Database bağlantısı
$dbConfig = require __DIR__ . '/config/database.php';
$pdo = new PDO(
    "mysql:host={$dbConfig['host']};dbname={$dbConfig['database']};charset=utf8mb4",
    $dbConfig['username'],
    $dbConfig['password'],
    [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
);
echo "<p style='color:green;'>✓ Veritabanı bağlantısı başarılı</p>";

// Aktif cihazları listele
echo "<h3>2. Aktif Cihazlar</h3>";
$devices = $pdo->query("
    SELECT ud.*, u.nickname 
    FROM user_devices ud 
    JOIN users u ON u.id = ud.user_id 
    WHERE ud.is_active = 1 
    ORDER BY ud.created_at DESC
")->fetchAll(PDO::FETCH_ASSOC);

if (empty($devices)) {
    echo "<p style='color:red;'>❌ Aktif cihaz bulunamadı!</p>";
    exit;
}

echo "<table border='1' cellpadding='5'>";
echo "<tr><th>User ID</th><th>Nickname</th><th>Device</th><th>Token (ilk 30)</th></tr>";
foreach ($devices as $d) {
    $token = substr($d['fcm_token'], 0, 30) . '...';
    echo "<tr><td>{$d['user_id']}</td><td>{$d['nickname']}</td><td>{$d['device_type']}</td><td>{$token}</td></tr>";
}
echo "</table>";

// İlk cihaza test push gönder
echo "<h3>3. Test Push Gönderimi</h3>";

$testDevice = $devices[0];
$fcmToken = $testDevice['fcm_token'];
$userId = $testDevice['user_id'];

echo "<p>Test gönderilecek kullanıcı: <strong>{$testDevice['nickname']}</strong> (ID: $userId)</p>";

// Firebase Service Account
$saPath = __DIR__ . '/config/firebase-service-account.json';
if (!file_exists($saPath)) {
    echo "<p style='color:red;'>❌ Service account dosyası bulunamadı: $saPath</p>";
    exit;
}

$saContent = json_decode(file_get_contents($saPath), true);
$projectId = $saContent['project_id'] ?? null;

if (!$projectId) {
    echo "<p style='color:red;'>❌ Project ID bulunamadı</p>";
    exit;
}

echo "<p>Project ID: <strong>$projectId</strong></p>";

try {
    // Google Client ile access token al
    echo "<h4>Access Token Alınıyor...</h4>";

    $client = new Google\Client();
    $client->setAuthConfig($saPath);
    $client->addScope('https://www.googleapis.com/auth/firebase.messaging');

    $token = $client->fetchAccessTokenWithAssertion();

    if (isset($token['error'])) {
        echo "<p style='color:red;'>❌ Token hatası: " . $token['error_description'] ?? $token['error'] . "</p>";
        exit;
    }

    $accessToken = $token['access_token'];
    echo "<p style='color:green;'>✓ Access token alındı (ilk 50 karakter): " . substr($accessToken, 0, 50) . "...</p>";

    // FCM API'ye mesaj gönder
    echo "<h4>FCM API'ye Mesaj Gönderiliyor...</h4>";

    $url = "https://fcm.googleapis.com/v1/projects/{$projectId}/messages:send";

    $message = [
        'message' => [
            'token' => $fcmToken,
            'notification' => [
                'title' => '🔔 Test Bildirimi',
                'body' => 'Bu bir test bildirimidir - ' . date('H:i:s'),
            ],
            'data' => [
                'type' => 'test',
                'timestamp' => (string) time(),
            ],
            'android' => [
                'priority' => 'high',
                'notification' => [
                    'sound' => 'default',
                    'channel_id' => 'high_importance_channel',
                ],
            ],
        ],
    ];

    echo "<p>URL: $url</p>";
    echo "<pre>" . json_encode($message, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE) . "</pre>";

    $ch = curl_init($url);
    curl_setopt($ch, CURLOPT_HTTPHEADER, [
        'Authorization: Bearer ' . $accessToken,
        'Content-Type: application/json',
    ]);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($message));
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);

    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlError = curl_error($ch);
    curl_close($ch);

    echo "<h4>Sonuç</h4>";
    echo "<p>HTTP Code: <strong>$httpCode</strong></p>";

    if ($curlError) {
        echo "<p style='color:red;'>CURL Hatası: $curlError</p>";
    }

    if ($httpCode === 200) {
        echo "<p style='color:green;'>✅ BAŞARILI! Push notification gönderildi!</p>";
        echo "<pre>$response</pre>";
    } else {
        echo "<p style='color:red;'>❌ HATA!</p>";
        echo "<pre>$response</pre>";

        // Yaygın hataları açıkla
        $responseData = json_decode($response, true);
        if (isset($responseData['error']['message'])) {
            $errorMsg = $responseData['error']['message'];
            echo "<p><strong>Hata Açıklaması:</strong> $errorMsg</p>";

            if (strpos($errorMsg, 'not a valid FCM registration token') !== false) {
                echo "<p>⚠️ FCM token geçersiz - kullanıcının uygulamadan çıkış/giriş yapması gerekiyor</p>";
            }
            if (strpos($errorMsg, 'Requested entity was not found') !== false) {
                echo "<p>⚠️ Token artık geçerli değil - cihaz kaydı silinmeli</p>";
            }
        }
    }

} catch (Exception $e) {
    echo "<p style='color:red;'>❌ Hata: " . $e->getMessage() . "</p>";
    echo "<pre>" . $e->getTraceAsString() . "</pre>";
}
?>