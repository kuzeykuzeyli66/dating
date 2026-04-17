<?php
/**
 * DEBUG: Gerçek API Endpoint Testi
 * /api/v1/users endpoint'ini simüle et
 */

require_once __DIR__ . '/config/autoload.php';

// Session/Auth bypass - test için
$_SERVER['REQUEST_METHOD'] = 'GET';
$_GET['page'] = 1;
$_GET['per_page'] = 20;
$_GET['filter'] = 'all';

// UserController'ı doğrudan çağır
$request = new \App\Core\Request();
$controller = new \App\Controllers\Api\V1\UserController();

// Test kullanıcısı olarak işaretle (auth bypass)
// Bu test için - gerçek API token gerektirir

echo "<h1>Gerçek API Endpoint Testi</h1>";
echo "<p>Endpoint: GET /api/v1/users</p>";

try {
    $response = $controller->index($request);
    $data = $response->getData();

    echo "<h2>Response:</h2>";
    echo "<pre>" . json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE) . "</pre>";

    // has_video_call değerlerini özellikle kontrol et
    echo "<h2>has_video_call / has_audio_call Değerleri:</h2>";
    if (isset($data['data']) && is_array($data['data'])) {
        foreach ($data['data'] as $user) {
            if (isset($user['type']) && $user['type'] === 'bot') {
                echo "Bot ID: " . $user['id'] . " (" . $user['nickname'] . ")<br>";
                echo "  has_video_call: " . ($user['has_video_call'] ? 'TRUE' : 'FALSE') . "<br>";
                echo "  has_audio_call: " . ($user['has_audio_call'] ? 'TRUE' : 'FALSE') . "<br><br>";
            }
        }
    }
} catch (Exception $e) {
    echo "<p style='color:red;'>Error: " . $e->getMessage() . "</p>";
    echo "<pre>" . $e->getTraceAsString() . "</pre>";
}
