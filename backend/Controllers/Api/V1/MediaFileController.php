<?php
/**
 * Medya Dosyalarını Serve Eden API Endpoint
 * URL: /api/v1/media/file?path=bots/3/photo.png
 * Sunucu 403 hatası verdiğinde bu endpoint üzerinden dosyalar serve edilir
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;

class MediaFileController
{
    /**
     * Medya dosyasını serve et
     * GET /media/file?path=bots/3/story/image.png
     */
    public function serve(Request $request): Response
    {
        // Güvenlik: Sadece izin verilen dizinlere erişim
        $allowedDirs = ['bots', 'users', 'profiles', 'messages', 'gifts'];
        // Path: Controllers/Api/V1/MediaFileController.php -> backend/uploads
        $uploadBase = dirname(__DIR__, 3) . '/uploads/';

        // Path parametresi
        $path = $request->getQuery('path', '');

        if (empty($path)) {
            return Response::error('Path required', 400);
        }

        // Path injection saldırılarını engelle
        $path = str_replace(['..', '//'], '', $path);
        $path = ltrim($path, '/');

        // İzin verilen dizin mi kontrol et
        $firstDir = explode('/', $path)[0] ?? '';
        if (!in_array($firstDir, $allowedDirs)) {
            return Response::error('Access denied', 403);
        }

        // Tam dosya yolu
        $realUploadBase = realpath($uploadBase);
        if (!$realUploadBase) {
            return Response::error('Upload directory not found', 500);
        }

        $fullPath = realpath($uploadBase . $path);

        // Dosya var mı ve uploads içinde mi kontrol et
        if (!$fullPath || strpos($fullPath, $realUploadBase) !== 0) {
            return Response::error('File not found', 404);
        }

        if (!file_exists($fullPath) || !is_file($fullPath)) {
            return Response::error('File not found', 404);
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
        ];

        $mimeType = $mimeTypes[$extension] ?? 'application/octet-stream';

        // Dosya içeriğini oku
        $content = file_get_contents($fullPath);
        $lastModified = filemtime($fullPath);
        $etag = md5($content);

        // Response oluştur ve header ekle
        $response = new Response();
        $response->setHeader('Content-Type', $mimeType);
        $response->setHeader('Content-Length', (string) strlen($content));
        $response->setHeader('Last-Modified', gmdate('D, d M Y H:i:s', $lastModified) . ' GMT');
        $response->setHeader('ETag', '"' . $etag . '"');
        $response->setHeader('Cache-Control', 'public, max-age=86400');
        $response->setHeader('Access-Control-Allow-Origin', '*');

        // Binary content olarak gönder
        $response->setBody($content, true);
        $response->setStatusCode(200);

        return $response;
    }
}
