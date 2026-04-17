<?php
/**
 * Medya Dosyası Servisi
 * 403 Forbidden hatasını aşmak için PHP ile dosya servisi
 * Kullanım: serve_media.php?file=messages/dosya.mp4
 */

// Dosya parametresi
$file = $_GET['file'] ?? '';

if (empty($file)) {
    http_response_code(400);
    die('Dosya belirtilmedi');
}

// Güvenlik: Path traversal engelle
$file = str_replace(['..', '\\'], '', $file);
$file = ltrim($file, '/');

// Tam dosya yolu
$basePath = __DIR__ . '/uploads/';
$filePath = $basePath . $file;

// Dosya var mı?
if (!file_exists($filePath)) {
    http_response_code(404);
    die('Dosya bulunamadı: ' . htmlspecialchars($file));
}

// Dosya okunabilir mi?
if (!is_readable($filePath)) {
    http_response_code(403);
    die('Dosya okunamıyor');
}

// MIME tipi belirle
$extension = strtolower(pathinfo($filePath, PATHINFO_EXTENSION));
$mimeTypes = [
    'jpg' => 'image/jpeg',
    'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'gif' => 'image/gif',
    'webp' => 'image/webp',
    'mp4' => 'video/mp4',
    'webm' => 'video/webm',
    'mp3' => 'audio/mpeg',
    'wav' => 'audio/wav',
    'ogg' => 'audio/ogg',
    'pdf' => 'application/pdf',
];

$contentType = $mimeTypes[$extension] ?? 'application/octet-stream';

// Headers
header('Content-Type: ' . $contentType);
header('Content-Length: ' . filesize($filePath));
header('Accept-Ranges: bytes');
header('Cache-Control: public, max-age=86400');

// Video için range desteği (video oynatıcı için gerekli)
if (isset($_SERVER['HTTP_RANGE']) && in_array($extension, ['mp4', 'webm', 'mp3', 'wav', 'ogg'])) {
    $size = filesize($filePath);
    $start = 0;
    $end = $size - 1;

    list(, $range) = explode('=', $_SERVER['HTTP_RANGE'], 2);
    if (strpos($range, ',') !== false) {
        http_response_code(416);
        header("Content-Range: bytes 0-$end/$size");
        exit;
    }

    if ($range == '-') {
        $start = $size - substr($range, 1);
    } else {
        $range = explode('-', $range);
        $start = $range[0];
        $end = (isset($range[1]) && is_numeric($range[1])) ? $range[1] : $end;
    }

    if ($start > $end || $start > $size - 1 || $end >= $size) {
        http_response_code(416);
        header("Content-Range: bytes 0-$end/$size");
        exit;
    }

    $length = $end - $start + 1;
    http_response_code(206);
    header("Content-Range: bytes $start-$end/$size");
    header('Content-Length: ' . $length);

    $fp = fopen($filePath, 'rb');
    fseek($fp, $start);
    echo fread($fp, $length);
    fclose($fp);
    exit;
}

// Normal dosya çıktısı
readfile($filePath);
