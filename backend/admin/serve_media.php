<?php
/**
 * Medya Dosyalarını Serve Eden Script
 * Sunucu 403 hatası verdiğinde bu script üzerinden dosyalar serve edilir
 */

// CORS Headers - Web tarayıcılarından erişim için
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

// OPTIONS preflight request için
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Güvenlik: Sadece izin verilen dizinlere erişim
$allowedDirs = ['bots', 'users', 'profiles', 'gifts', 'messages', 'stories'];
$uploadBase = __DIR__ . '/../uploads/';

// Path parametresi
$path = $_GET['path'] ?? '';

if (empty($path)) {
    http_response_code(400);
    die('Path required');
}

// Path injection saldırılarını engelle
$path = str_replace(['..', '//'], '', $path);
$path = ltrim($path, '/');

// İzin verilen dizin mi kontrol et
$firstDir = explode('/', $path)[0] ?? '';
if (!in_array($firstDir, $allowedDirs)) {
    http_response_code(403);
    die('Access denied');
}

// Tam dosya yolu
$fullPath = realpath($uploadBase . $path);

// Dosya var mı ve uploads içinde mi kontrol et
if (!$fullPath || strpos($fullPath, realpath($uploadBase)) !== 0) {
    http_response_code(404);
    die('File not found');
}

if (!file_exists($fullPath) || !is_file($fullPath)) {
    http_response_code(404);
    die('File not found');
}

// MIME type belirle
$extension = strtolower(pathinfo($fullPath, PATHINFO_EXTENSION));
$mimeTypes = [
    'jpg' => 'image/jpeg',
    'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'gif' => 'image/gif',
    'webp' => 'image/webp',
    'mp4' => 'video/mp4',
    'webm' => 'video/webm',
    'mov' => 'video/quicktime',
    'mp3' => 'audio/mpeg',
    'wav' => 'audio/wav',
    'ogg' => 'audio/ogg',
    'm4a' => 'audio/mp4',
    'json' => 'application/json', // Lottie JSON
];

$mimeType = $mimeTypes[$extension] ?? 'application/octet-stream';

// Cache headers
$lastModified = filemtime($fullPath);
$etag = md5_file($fullPath);

header('Content-Type: ' . $mimeType);
header('Content-Length: ' . filesize($fullPath));
header('Last-Modified: ' . gmdate('D, d M Y H:i:s', $lastModified) . ' GMT');
header('ETag: "' . $etag . '"');
header('Cache-Control: public, max-age=86400');

// Dosyayı gönder
readfile($fullPath);
