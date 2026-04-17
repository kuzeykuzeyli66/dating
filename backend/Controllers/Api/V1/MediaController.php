<?php
/**
 * DatingTP - Media Controller
 * Fotoğraf, video, ses yükleme ve yönetimi
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Services\MediaService;
use App\Models\User;
use App\Middleware\AuthMiddleware;

class MediaController
{
    /** @var MediaService */
    private $mediaService;

    public function __construct()
    {
        $this->mediaService = new MediaService();
    }

    /**
     * Profil fotoğrafı yükle
     * POST /media/photos
     */
    public function uploadPhoto(Request $request): Response
    {
        try {
            $userId = $request->getUserId();
            $user = User::find($userId);

            if (!$user) {
                return Response::notFound('User not found');
            }

            // Fotoğraf kontrolü
            if (!isset($_FILES['photo']) || $_FILES['photo']['error'] !== UPLOAD_ERR_OK) {
                $errorCode = $_FILES['photo']['error'] ?? 'NO_FILE';
                error_log("MediaController::uploadPhoto - No file or upload error: " . $errorCode);
                return Response::error('Fotoğraf yüklenmedi veya hata oluştu (kod: ' . $errorCode . ')', 400);
            }

            $file = $_FILES['photo'];
            $isPrimary = $request->input('is_primary', false);

            // Dosya yükle - exception handling ile
            $result = $this->mediaService->uploadImage($file, 'profiles/' . $userId, $userId);
        } catch (\Exception $e) {
            error_log("MediaController::uploadPhoto CRITICAL error: " . $e->getMessage() . " | File: " . $e->getFile() . " | Line: " . $e->getLine());
            return Response::error('Fotoğraf yüklenemedi: ' . $e->getMessage(), 500);
        }

        if (!isset($result['success']) || !$result['success']) {
            return Response::error($result['error'] ?? 'Upload failed', 400);
        }

        $db = Database::getInstance();

        // Fotoğraf kredi maliyeti (sistem ayarlarından)
        $photoCreditCost = \App\Services\SettingsService::getCost('add_profile_photo');

        // Kredi kontrolü (ilk fotoğraf ücretsiz)
        $existingPhotos = $db->query(
            "SELECT COUNT(*) as count FROM user_media WHERE user_id = ? AND type = 'photo'",
            [$userId]
        )->fetch()['count'];

        if ($existingPhotos > 0 && $user->credits < $photoCreditCost) {
            // Yüklenen dosyayı sil
            @unlink($result['file_path']);
            return Response::error('Yetersiz kredi. Fotoğraf yüklemek için ' . $photoCreditCost . ' kredi gerekli.', 402);
        }

        try {
            $db->beginTransaction();

            // Eğer primary ise diğerlerini primary olmaktan çıkar
            if ($isPrimary) {
                $db->query(
                    "UPDATE user_media SET is_profile_photo = 0 WHERE user_id = ? AND type = 'photo'",
                    [$userId]
                );
            }

            // Fotoğraf kaydet (ilk fotoğraf otomatik onaylı)
            $isFirstPhoto = $existingPhotos == 0;
            $db->query(
                "INSERT INTO user_media (user_id, type, file_path, file_name, file_size, mime_type, is_profile_photo, sort_order, is_approved) 
                 VALUES (?, 'photo', ?, ?, ?, ?, ?, ?, ?)",
                [
                    $userId,
                    $result['file_path'],
                    $result['file_name'],
                    $result['file_size'],
                    $result['mime_type'],
                    $isPrimary ? 1 : ($isFirstPhoto ? 1 : 0),
                    $existingPhotos + 1,
                    $isFirstPhoto ? 1 : 0  // İlk fotoğraf otomatik onaylı
                ]
            );

            $photoId = $db->lastInsertId();

            // Primary fotoğrafı profildeki profile_photo'ya da ekle
            if ($isPrimary || $existingPhotos == 0) {
                $db->query(
                    "UPDATE user_profiles SET profile_photo = ? WHERE user_id = ?",
                    [$result['file_path'], $userId]
                );
            }

            // Kredi düş (ilk fotoğraf hariç)
            if ($existingPhotos > 0) {
                $user->spendCredits($photoCreditCost, 'photo_upload', $photoId);
            }

            $db->commit();

            $photo = $db->query(
                "SELECT * FROM user_media WHERE id = ?",
                [$photoId]
            )->fetch();

            return Response::success([
                'photo' => $photo,
                'credits_spent' => $existingPhotos > 0 ? $photoCreditCost : 0,
                'remaining_credits' => $user->credits,
            ], 'Fotoğraf başarıyla yüklendi');

        } catch (\Exception $e) {
            $db->rollback();
            @unlink($result['file_path']);
            return Response::error('Fotoğraf kaydedilemedi: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Fotoğraf sil
     * DELETE /media/photos/{id}
     */
    public function deletePhoto(Request $request, int $photoId): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $photo = $db->query(
            "SELECT * FROM user_media WHERE id = ? AND user_id = ? AND type = 'photo'",
            [$photoId, $userId]
        )->fetch();

        if (!$photo) {
            return Response::notFound('Fotoğraf bulunamadı');
        }

        try {
            // Dosyayı sil
            if (file_exists($photo['file_path'])) {
                @unlink($photo['file_path']);
            }
            if (!empty($photo['thumbnail_path']) && file_exists($photo['thumbnail_path'])) {
                @unlink($photo['thumbnail_path']);
            }

            // Veritabanından sil
            $db->query("DELETE FROM user_media WHERE id = ?", [$photoId]);

            // Eğer primary ise başka bir fotoğrafı primary yap
            if ($photo['is_profile_photo']) {
                $db->query(
                    "UPDATE user_media SET is_profile_photo = 1 WHERE user_id = ? AND type = 'photo' AND is_approved = 1 ORDER BY sort_order ASC LIMIT 1",
                    [$userId]
                );

                // Profile photo'yu güncelle
                $newPrimary = $db->query(
                    "SELECT file_path FROM user_media WHERE user_id = ? AND type = 'photo' AND is_profile_photo = 1",
                    [$userId]
                )->fetch();

                $db->query(
                    "UPDATE user_profiles SET profile_photo = ? WHERE user_id = ?",
                    [$newPrimary ? $newPrimary['file_path'] : null, $userId]
                );
            }

            return Response::success(null, 'Fotoğraf silindi');

        } catch (\Exception $e) {
            return Response::error('Fotoğraf silinemedi: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Kullanıcının fotoğraflarını getir
     * GET /media/photos
     */
    public function getPhotos(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        // Kendi fotoğraflarını getir (onaylı + onay bekleyen)
        $photos = $db->query(
            "SELECT *, is_approved FROM user_media 
             WHERE user_id = ? AND type = 'photo' 
             ORDER BY is_profile_photo DESC, sort_order ASC",
            [$userId]
        )->fetchAll();

        return Response::success($photos);
    }

    /**
     * Başka kullanıcının fotoğrafını aç (ücretli)
     * POST /media/photos/{id}/unlock
     */
    public function unlockPhoto(Request $request, int $photoId): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);
        $db = Database::getInstance();

        // unlocked_content tablosu yoksa oluştur
        $db->query("CREATE TABLE IF NOT EXISTS `unlocked_content` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `user_id` int(11) NOT NULL,
            `content_type` enum('photo','video','audio','story') NOT NULL DEFAULT 'photo',
            `content_id` int(11) NOT NULL,
            `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
            PRIMARY KEY (`id`),
            UNIQUE KEY `unique_unlock` (`user_id`, `content_type`, `content_id`),
            KEY `idx_user_content` (`user_id`, `content_type`),
            KEY `idx_content` (`content_type`, `content_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

        // Fotoğrafı bul (sadece onaylanmış fotoğraflar unlock edilebilir)
        $photo = $db->query(
            "SELECT um.*, u.id as owner_id FROM user_media um
             JOIN users u ON um.user_id = u.id
             WHERE um.id = ? AND um.type = 'photo' AND um.is_approved = 1",
            [$photoId]
        )->fetch();

        if (!$photo) {
            return Response::notFound('Fotoğraf bulunamadı');
        }

        // Kendi fotoğrafı mı?
        if ($photo['owner_id'] == $userId) {
            return Response::success(['file_path' => $photo['file_path']], 'Kendi fotoğrafınız');
        }

        // Daha önce açılmış mı?
        $unlocked = $db->query(
            "SELECT 1 FROM unlocked_content WHERE user_id = ? AND content_type = 'photo' AND content_id = ?",
            [$userId, $photoId]
        )->fetch();

        if ($unlocked) {
            return Response::success(['file_path' => $photo['file_path']], 'Fotoğraf zaten açık');
        }

        // Primary (profile) fotoğraf ücretsiz
        if ($photo['is_profile_photo']) {
            return Response::success(['file_path' => $photo['file_path']], 'Primary fotoğraf ücretsiz');
        }

        // Kredi maliyeti (sistem ayarlarından)
        $unlockCost = \App\Services\SettingsService::getCost('view_photo');

        if ($user->credits < $unlockCost) {
            return Response::error('Yetersiz kredi. Fotoğraf görmek için ' . $unlockCost . ' kredi gerekli.', 402);
        }

        try {
            $db->beginTransaction();

            // Unlocked content olarak kaydet
            $db->query(
                "INSERT INTO unlocked_content (user_id, content_type, content_id) VALUES (?, 'photo', ?)",
                [$userId, $photoId]
            );

            // bot_media_views'a da kaydet (UserController uyumluluğu)
            try {
                $db->query(
                    "INSERT IGNORE INTO bot_media_views (customer_id, media_id, viewed_at) VALUES (?, ?, NOW())",
                    [$userId, $photoId]
                );
            } catch (\Exception $e) {
                // Tablo yoksa veya uyumsuzluk varsa sorun değil
            }

            // Kredi düş
            $user->spendCredits($unlockCost, 'photo_view', $photoId);

            $db->commit();

            return Response::success([
                'file_path' => $photo['file_path'],
                'credits_spent' => $unlockCost,
                'remaining_credits' => $user->credits,
            ], 'Fotoğraf açıldı');

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('İşlem başarısız: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Ayar getir
     */
    private function getSetting(string $key, $default = null)
    {
        $stmt = Database::getInstance()->query(
            "SELECT setting_value, setting_type FROM settings WHERE setting_key = ?",
            [$key]
        );

        $row = $stmt->fetch();

        if (!$row) {
            return $default;
        }

        $value = $row['setting_value'];

        switch ($row['setting_type']) {
            case 'integer':
                return (int) $value;
            case 'boolean':
                return $value === 'true' || $value === '1';
            case 'json':
                return json_decode($value, true);
            default:
                return $value;
        }
    }
}
