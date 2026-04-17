<?php
/**
 * DatingTP - Video Thumbnail Generator
 * Video dosyalarından thumbnail oluşturur
 * URL: /api/v1/thumbnail.php?path=bots/1/story/video.mp4
 */

header('Content-Type: image/jpeg');
header('Cache-Control: public, max-age=86400'); // 1 gün cache

$path = $_GET['path'] ?? '';
if (empty($path)) {
    sendPlaceholder();
    exit;
}

// Güvenlik: sadece uploads klasöründeki dosyalara izin ver
$path = str_replace(['..', '\\'], '', $path);
$videoPath = __DIR__ . '/../uploads/' . $path;

// Video dosyası var mı?
if (!file_exists($videoPath)) {
    sendPlaceholder();
    exit;
}

// Thumbnail path (video dosyasının yanına .thumb.jpg ekle)
$thumbPath = preg_replace('/\.(mp4|webm|mov)$/i', '.thumb.jpg', $videoPath);

// Thumbnail zaten var mı?
if (file_exists($thumbPath)) {
    readfile($thumbPath);
    exit;
}

// FFmpeg ile thumbnail oluştur (sunucuda ffmpeg kurulu olmalı)
$ffmpegPath = 'ffmpeg'; // veya '/usr/bin/ffmpeg' gibi tam yol
$command = escapeshellcmd("$ffmpegPath -i " . escapeshellarg($videoPath) . " -ss 00:00:00.500 -vframes 1 -f mjpeg " . escapeshellarg($thumbPath) . " 2>&1");

exec($command, $output, $returnCode);

if ($returnCode === 0 && file_exists($thumbPath)) {
    readfile($thumbPath);
    exit;
}

// FFmpeg yoksa veya hata olduysa placeholder göster
sendPlaceholder();

function sendPlaceholder()
{
    // 200x200 siyah görsel oluştur
    $img = imagecreatetruecolor(200, 200);
    $bgColor = imagecolorallocate($img, 30, 30, 30);
    $iconColor = imagecolorallocate($img, 150, 150, 150);
    imagefill($img, 0, 0, $bgColor);

    // Play ikonu çiz (basit üçgen)
    $points = [80, 60, 80, 140, 140, 100];
    imagefilledpolygon($img, $points, 3, $iconColor);

    imagejpeg($img, null, 80);
    imagedestroy($img);
}
