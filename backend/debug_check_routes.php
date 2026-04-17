<?php
/**
 * Debug: routes/api.php içeriğini kontrol et
 */
header('Content-Type: text/plain; charset=utf-8');

$routesPath = __DIR__ . '/routes/api.php';

if (!file_exists($routesPath)) {
    echo "HATA: routes/api.php bulunamadı!\n";
    echo "Aranan yol: $routesPath\n";
    exit;
}

$content = file_get_contents($routesPath);

echo "=== routes/api.php - /users endpoint kontrolü ===\n\n";

// /users endpoint satırlarını ara
$lines = explode("\n", $content);
$found = false;

foreach ($lines as $lineNum => $line) {
    // User routes grubunu bul
    if (
        strpos($line, "'/users'") !== false ||
        strpos($line, "->get('')") !== false ||
        strpos($line, "->get('/{id}'") !== false ||
        strpos($line, 'UserController::class') !== false
    ) {
        echo "Satır " . ($lineNum + 1) . ": " . trim($line) . "\n";

        // AuthMiddleware var mı kontrol et
        if (strpos($line, "->get('')") !== false || strpos($line, "->get('/{id}'") !== false) {
            if (strpos($line, 'AuthMiddleware') !== false) {
                echo "   ✅ AuthMiddleware VAR!\n";
            } else {
                echo "   ❌ AuthMiddleware YOK! - BU SORUN!\n";
            }
        }
        $found = true;
    }
}

if (!$found) {
    echo "UYARI: İlgili satırlar bulunamadı!\n";
}

echo "\n\n=== Dosya son değişiklik tarihi ===\n";
echo date("Y-m-d H:i:s", filemtime($routesPath)) . "\n";

echo "\n\n=== Özet ===\n";
if (strpos($content, "->get('', [UserController::class, 'index'], [AuthMiddleware::class])") !== false) {
    echo "✅ /users endpoint'inde AuthMiddleware VAR - routes/api.php GÜNCEL!\n";
} else {
    echo "❌ /users endpoint'inde AuthMiddleware YOK - routes/api.php ESKİ!\n";
    echo "➡️ Lokal routes/api.php dosyasını sunucuya yükle!\n";
}
