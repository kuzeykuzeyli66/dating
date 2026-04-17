<?php
/**
 * DatingTP - Media Upload Service
 */

namespace App\Services;

use App\Core\Database;

class MediaService
{
    /** @var array */
    private $config;

    public function __construct()
    {
        $appConfig = require __DIR__ . '/../config/app.php';
        $this->config = $appConfig['upload'];
    }

    /**
     * Upload image file
     */
    public function uploadImage(array $file, string $directory, int $userId): array
    {
        $this->validateFile($file, $this->config['allowed_image_types']);

        $fileName = $this->generateFileName($file['name']);
        $targetDir = $this->ensureDirectory($directory);
        $targetPath = $targetDir . '/' . $fileName;

        // Move uploaded file
        if (!move_uploaded_file($file['tmp_name'], $targetPath)) {
            throw new \RuntimeException('Failed to move uploaded file');
        }

        // Resize if too large
        $this->resizeImageIfNeeded($targetPath);

        // Generate thumbnail
        $thumbnailPath = $this->generateThumbnail($targetPath, $targetDir);

        // Get relative path (from uploads directory)
        $relativePath = str_replace(
            realpath(__DIR__ . '/../uploads') . DIRECTORY_SEPARATOR,
            '',
            realpath($targetPath)
        );
        $relativePath = str_replace('\\', '/', $relativePath);

        $thumbnailRelative = $thumbnailPath ? str_replace(
            realpath(__DIR__ . '/../uploads') . DIRECTORY_SEPARATOR,
            '',
            realpath($thumbnailPath)
        ) : null;
        if ($thumbnailRelative) {
            $thumbnailRelative = str_replace('\\', '/', $thumbnailRelative);
        }

        return [
            'success' => true,
            'file_path' => $relativePath,
            'file_name' => $fileName,
            'file_size' => \filesize($targetPath),
            'mime_type' => $this->getMimeFromPath($targetPath),
            'thumbnail_path' => $thumbnailRelative,
        ];
    }

    /**
     * Upload video file
     */
    public function uploadVideo(array $file, string $directory, int $userId): array
    {
        $this->validateFile($file, $this->config['allowed_video_types']);

        $fileName = $this->generateFileName($file['name']);
        $targetDir = $this->ensureDirectory($directory);
        $targetPath = $targetDir . '/' . $fileName;

        if (!move_uploaded_file($file['tmp_name'], $targetPath)) {
            throw new \RuntimeException('Failed to move uploaded file');
        }

        $relativePath = str_replace(
            realpath(__DIR__ . '/../uploads') . DIRECTORY_SEPARATOR,
            '',
            realpath($targetPath)
        );
        $relativePath = str_replace('\\', '/', $relativePath);

        return [
            'file_path' => $relativePath,
            'file_name' => $fileName,
            'file_size' => \filesize($targetPath),
            'mime_type' => $this->getMimeFromPath($targetPath),
        ];
    }

    /**
     * Upload audio file
     */
    public function uploadAudio(array $file, string $directory, int $userId): array
    {
        $this->validateFile($file, $this->config['allowed_audio_types']);

        $fileName = $this->generateFileName($file['name']);
        $targetDir = $this->ensureDirectory($directory);
        $targetPath = $targetDir . '/' . $fileName;

        if (!move_uploaded_file($file['tmp_name'], $targetPath)) {
            throw new \RuntimeException('Failed to move uploaded file');
        }

        $relativePath = str_replace(
            realpath(__DIR__ . '/../uploads') . DIRECTORY_SEPARATOR,
            '',
            realpath($targetPath)
        );
        $relativePath = str_replace('\\', '/', $relativePath);

        return [
            'file_path' => $relativePath,
            'file_name' => $fileName,
            'file_size' => \filesize($targetPath),
            'mime_type' => $this->getMimeFromPath($targetPath),
        ];
    }

    /**
     * Get MIME type from file path (extension based - no PHP extension required)
     */
    private function getMimeFromPath(string $path): string
    {
        $extension = \strtolower(\pathinfo($path, PATHINFO_EXTENSION));
        $mimes = [
            'jpg' => 'image/jpeg',
            'jpeg' => 'image/jpeg',
            'png' => 'image/png',
            'gif' => 'image/gif',
            'webp' => 'image/webp',
            'bmp' => 'image/bmp',
            'mp4' => 'video/mp4',
            'mov' => 'video/quicktime',
            'avi' => 'video/x-msvideo',
            'wmv' => 'video/x-ms-wmv',
            'mp3' => 'audio/mpeg',
            'wav' => 'audio/wav',
            'm4a' => 'audio/mp4',
            'ogg' => 'audio/ogg',
        ];
        return $mimes[$extension] ?? 'application/octet-stream';
    }

    /**
     * Save user media to database
     */
    public function saveUserMedia(int $userId, array $fileData, string $type, bool $isProfilePhoto = false): int
    {
        $db = Database::getInstance();

        // If setting as profile photo, unset other profile photos
        if ($isProfilePhoto) {
            $db->query(
                "UPDATE user_media SET is_profile_photo = 0 WHERE user_id = ? AND type = 'photo'",
                [$userId]
            );
        }

        // Get next sort order
        $stmt = $db->query(
            "SELECT COALESCE(MAX(sort_order), 0) + 1 as next_order FROM user_media WHERE user_id = ?",
            [$userId]
        );
        $nextOrder = $stmt->fetch()['next_order'];

        $db->query(
            "INSERT INTO user_media (user_id, type, file_path, file_name, file_size, mime_type, is_profile_photo, sort_order) 
             VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
            [
                $userId,
                $type,
                $fileData['file_path'],
                $fileData['file_name'],
                $fileData['file_size'],
                $fileData['mime_type'],
                $isProfilePhoto ? 1 : 0,
                $isProfilePhoto ? 0 : $nextOrder,
            ]
        );

        $mediaId = (int) $db->lastInsertId();

        // Update profile photo path if needed
        if ($isProfilePhoto && $type === 'photo') {
            $db->query(
                "UPDATE user_profiles SET profile_photo = ? WHERE user_id = ?",
                [$fileData['file_path'], $userId]
            );
        }

        return $mediaId;
    }

    /**
     * Delete user media
     */
    public function deleteUserMedia(int $mediaId, int $userId): bool
    {
        $db = Database::getInstance();

        // Get media info
        $stmt = $db->query(
            "SELECT * FROM user_media WHERE id = ? AND user_id = ?",
            [$mediaId, $userId]
        );

        $media = $stmt->fetch();

        if (!$media) {
            return false;
        }

        // Delete physical file
        $fullPath = __DIR__ . '/../uploads/' . $media['file_path'];
        if (file_exists($fullPath)) {
            unlink($fullPath);
        }

        // Delete from database
        $db->query("DELETE FROM user_media WHERE id = ?", [$mediaId]);

        // If was profile photo, clear profile_photo field
        if ($media['is_profile_photo']) {
            // Set next photo as profile photo
            $nextPhoto = $db->query(
                "SELECT * FROM user_media WHERE user_id = ? AND type = 'photo' AND is_active = 1 ORDER BY sort_order ASC LIMIT 1",
                [$userId]
            )->fetch();

            if ($nextPhoto) {
                $db->query("UPDATE user_media SET is_profile_photo = 1 WHERE id = ?", [$nextPhoto['id']]);
                $db->query("UPDATE user_profiles SET profile_photo = ? WHERE user_id = ?", [$nextPhoto['file_path'], $userId]);
            } else {
                $db->query("UPDATE user_profiles SET profile_photo = NULL WHERE user_id = ?", [$userId]);
            }
        }

        return true;
    }

    /**
     * Validate uploaded file
     */
    private function validateFile(array $file, array $allowedTypes): void
    {
        if ($file['error'] !== UPLOAD_ERR_OK) {
            throw new \RuntimeException('File upload error: ' . $this->getUploadErrorMessage($file['error']));
        }

        if ($file['size'] > $this->config['max_file_size']) {
            throw new \RuntimeException('File size exceeds maximum allowed size');
        }

        // MIME type kontrolü - sadece uzantı bazlı (sunucuda fileinfo extension yok)
        $extension = \strtolower(\pathinfo($file['name'], PATHINFO_EXTENSION));
        $extensionMimes = [
            'jpg' => 'image/jpeg',
            'jpeg' => 'image/jpeg',
            'png' => 'image/png',
            'gif' => 'image/gif',
            'webp' => 'image/webp',
            'mp4' => 'video/mp4',
            'mov' => 'video/quicktime',
            'avi' => 'video/x-msvideo',
            'mp3' => 'audio/mpeg',
            'wav' => 'audio/wav',
            'm4a' => 'audio/mp4',
        ];

        $mimeType = $extensionMimes[$extension] ?? null;

        if (!$mimeType || !\in_array($mimeType, $allowedTypes)) {
            throw new \RuntimeException('File type not allowed: ' . ($mimeType ?? $extension));
        }
    }

    /**
     * Generate unique file name
     */
    private function generateFileName(string $originalName): string
    {
        $extension = strtolower(pathinfo($originalName, PATHINFO_EXTENSION));
        return uniqid('', true) . '_' . time() . '.' . $extension;
    }

    /**
     * Ensure directory exists
     */
    private function ensureDirectory(string $path): string
    {
        $fullPath = __DIR__ . '/../uploads/' . $path;

        if (!is_dir($fullPath)) {
            mkdir($fullPath, 0755, true);
        }

        return $fullPath;
    }

    /**
     * Resize image if too large
     */
    private function resizeImageIfNeeded(string $path): void
    {
        $imageInfo = getimagesize($path);
        if (!$imageInfo) {
            return;
        }

        [$width, $height] = $imageInfo;
        $maxWidth = $this->config['image_max_width'];
        $maxHeight = $this->config['image_max_height'];

        if ($width <= $maxWidth && $height <= $maxHeight) {
            return;
        }

        $ratio = min($maxWidth / $width, $maxHeight / $height);
        $newWidth = (int) ($width * $ratio);
        $newHeight = (int) ($height * $ratio);

        $this->resizeImage($path, $path, $newWidth, $newHeight, $imageInfo[2]);
    }

    /**
     * Generate thumbnail
     */
    private function generateThumbnail(string $sourcePath, string $targetDir): ?string
    {
        $imageInfo = getimagesize($sourcePath);
        if (!$imageInfo) {
            return null;
        }

        $thumbWidth = $this->config['thumbnail_width'];
        $thumbHeight = $this->config['thumbnail_height'];

        $pathInfo = pathinfo($sourcePath);
        $thumbPath = $targetDir . '/' . $pathInfo['filename'] . '_thumb.' . $pathInfo['extension'];

        $this->resizeImage($sourcePath, $thumbPath, $thumbWidth, $thumbHeight, $imageInfo[2]);

        return $thumbPath;
    }

    /**
     * Resize image
     */
    private function resizeImage(string $source, string $destination, int $newWidth, int $newHeight, int $type): void
    {
        switch ($type) {
            case IMAGETYPE_JPEG:
                $sourceImage = imagecreatefromjpeg($source);
                break;
            case IMAGETYPE_PNG:
                $sourceImage = imagecreatefrompng($source);
                break;
            case IMAGETYPE_GIF:
                $sourceImage = imagecreatefromgif($source);
                break;
            case IMAGETYPE_WEBP:
                $sourceImage = imagecreatefromwebp($source);
                break;
            default:
                return;
        }

        $newImage = imagecreatetruecolor($newWidth, $newHeight);

        // Preserve transparency for PNG and GIF
        if ($type === IMAGETYPE_PNG || $type === IMAGETYPE_GIF) {
            imagealphablending($newImage, false);
            imagesavealpha($newImage, true);
        }

        imagecopyresampled(
            $newImage,
            $sourceImage,
            0,
            0,
            0,
            0,
            $newWidth,
            $newHeight,
            imagesx($sourceImage),
            imagesy($sourceImage)
        );

        switch ($type) {
            case IMAGETYPE_JPEG:
                imagejpeg($newImage, $destination, 85);
                break;
            case IMAGETYPE_PNG:
                imagepng($newImage, $destination, 8);
                break;
            case IMAGETYPE_GIF:
                imagegif($newImage, $destination);
                break;
            case IMAGETYPE_WEBP:
                imagewebp($newImage, $destination, 85);
                break;
        }

        imagedestroy($sourceImage);
        imagedestroy($newImage);
    }

    /**
     * Get upload error message
     */
    private function getUploadErrorMessage(int $error): string
    {
        switch ($error) {
            case UPLOAD_ERR_INI_SIZE:
                return 'File exceeds upload_max_filesize';
            case UPLOAD_ERR_FORM_SIZE:
                return 'File exceeds MAX_FILE_SIZE';
            case UPLOAD_ERR_PARTIAL:
                return 'File was only partially uploaded';
            case UPLOAD_ERR_NO_FILE:
                return 'No file was uploaded';
            case UPLOAD_ERR_NO_TMP_DIR:
                return 'Missing temporary folder';
            case UPLOAD_ERR_CANT_WRITE:
                return 'Failed to write file to disk';
            case UPLOAD_ERR_EXTENSION:
                return 'Upload stopped by extension';
            default:
                return 'Unknown upload error';
        }
    }

    /**
     * Get file URL
     */
    public function getFileUrl(string $relativePath): string
    {
        $config = require __DIR__ . '/../config/app.php';
        return rtrim($config['url'], '/') . '/uploads/' . ltrim($relativePath, '/');
    }
}
