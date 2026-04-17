<?php
// Hataları göster
ini_set('display_errors', 1);
error_reporting(E_ALL);

echo "<h1>SMTP Test Aracı</h1>";
echo "<pre>";

// 1. Config dosyasını oku
$configFile = __DIR__ . '/config/app.php';
if (!file_exists($configFile)) {
    die("HATA: config/app.php bulunamadı!");
}
$config = require $configFile;
$mailConfig = $config['mail'];

echo "Ayarlar Yüklendi:\n";
echo "Host: " . $mailConfig['host'] . "\n";
echo "Port: " . $mailConfig['port'] . "\n";
echo "Username: " . $mailConfig['username'] . "\n";
// Şifreyi güvenlik için yıldızla
echo "Password: " . substr($mailConfig['password'], 0, 3) . "***\n";
echo "Encryption: " . $mailConfig['encryption'] . "\n\n";

// 2. PHPMailer'ı Manuel Yükle (Garanti olsun)
$vendorDir = __DIR__ . '/vendor/phpmailer/phpmailer/src';
$files = [
    $vendorDir . '/Exception.php',
    $vendorDir . '/PHPMailer.php',
    $vendorDir . '/SMTP.php'
];

foreach ($files as $file) {
    if (file_exists($file)) {
        require_once $file;
        echo "OK: Loaded " . basename($file) . "\n";
    } else {
        die("KRİTİK HATA: Dosya bulunamadı: $file");
    }
}

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\SMTP;
use PHPMailer\PHPMailer\Exception;

// 3. Gönderimi Dene
$mail = new PHPMailer(true);

try {
    // Server settings
    $mail->SMTPDebug = SMTP::DEBUG_CONNECTION; // 3 - Full detay
    $mail->Debugoutput = function ($str, $level) {
        echo "DEBUG [$level]: $str\n";
    };

    $mail->isSMTP();
    $mail->Host = $mailConfig['host'];
    $mail->SMTPAuth = true;
    $mail->Username = $mailConfig['username'];
    $mail->Password = $mailConfig['password'];
    $mail->SMTPSecure = $mailConfig['encryption'];
    $mail->Port = $mailConfig['port'];
    $mail->CharSet = 'UTF-8';

    // Recipients
    $mail->setFrom($mailConfig['from_email'], 'SMTP Tester');
    $mail->addAddress($mailConfig['username']); // Kendine gönder

    // Content
    $mail->isHTML(true);
    $mail->Subject = 'SMTP Test Maili - ' . date('Y-m-d H:i:s');
    $mail->Body = 'Bu bir test mailidir. Eğer bunu görüyorsanız SMTP ayarları çalışıyor demektir.';

    echo "\n--- Bağlantı Başlıyor ---\n";
    $mail->send();
    echo "\n--- İşlem Sonu ---\n";
    echo "SONUÇ: BAŞARILI! Mail gönderildi.";

} catch (Exception $e) {
    echo "\n--- İşlem Sonu ---\n";
    echo "SONUÇ: BAŞARISIZ!\n";
    echo "Hata Mesajı: {$mail->ErrorInfo}\n";
}

echo "</pre>";
