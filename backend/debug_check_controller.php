<?php
/**
 * Debug: UserController.php dosya içeriği kontrol
 */
header('Content-Type: text/plain');

// UserController.php dosyasını oku ve "already_called" içeren satırları göster
$filePath = __DIR__ . '/Controllers/Api/V1/UserController.php';

if (!file_exists($filePath)) {
    echo "HATA: UserController.php bulunamadı!\n";
    echo "Aranan yol: $filePath\n";
    exit;
}

$content = file_get_contents($filePath);
$lines = explode("\n", $content);

echo "=== UserController.php içinde 'already_called' aranıyor ===\n\n";

$found = false;
foreach ($lines as $lineNum => $line) {
    if (stripos($line, 'already_called') !== false) {
        echo "Satır " . ($lineNum + 1) . ": " . trim($line) . "\n";
        $found = true;
    }
}

if (!$found) {
    echo "SORUN: 'already_called' BULUNAMADI!\n";
    echo "Dosya güncel DEĞİL - yeni UserController.php dosyasını yükle!\n";
} else {
    echo "\n\n=== Dosya güncel görünüyor ===\n";
}

echo "\n\n=== Dosya son değişiklik tarihi ===\n";
echo date("Y-m-d H:i:s", filemtime($filePath));
