<?php
/**
 * Fotoğraf Onay/Red AJAX Handler
 * approve_photos.php'den çağrılır
 */

header('Content-Type: application/json; charset=utf-8');

require_once __DIR__ . '/auth_check.php';

// Sadece superadmin erişebilir
$allowedTypes = ['superadmin'];
$currentAdminType = $_SESSION['admin_type'] ?? null;

if (!$currentAdminType || !in_array($currentAdminType, $allowedTypes)) {
    http_response_code(403);
    echo json_encode(['success' => false, 'message' => 'Yetkisiz erişim']);
    exit;
}

// POST verisi
$input = json_decode(file_get_contents('php://input'), true);
$photoId = (int) ($input['photo_id'] ?? 0);
$action = $input['action'] ?? '';

if (!$photoId || !in_array($action, ['approve', 'reject'])) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Geçersiz parametreler']);
    exit;
}

// Veritabanı
$db = \App\Core\Database::getInstance();

// Fotoğraf var mı kontrol et
$photo = $db->query("SELECT * FROM user_media WHERE id = ?", [$photoId])->fetch();

if (!$photo) {
    http_response_code(404);
    echo json_encode(['success' => false, 'message' => 'Fotoğraf bulunamadı']);
    exit;
}

try {
    if ($action === 'approve') {
        // Onayla
        $db->query("
            UPDATE user_media 
            SET is_approved = 1, 
                approved_by = ?, 
                approved_at = NOW() 
            WHERE id = ?
        ", [$_SESSION['admin_id'], $photoId]);

        // Eğer bu kullanıcının ilk onaylı fotoğrafıysa, profil fotoğrafı olarak ayarla
        $hasProfilePhoto = $db->query("
            SELECT COUNT(*) as cnt FROM user_media 
            WHERE user_id = ? AND type = 'photo' AND is_approved = 1 AND is_profile_photo = 1
        ", [$photo['user_id']])->fetch()['cnt'];

        if ($hasProfilePhoto == 0) {
            // Bu fotoğrafı profil fotoğrafı yap
            $db->query("UPDATE user_media SET is_profile_photo = 1 WHERE id = ?", [$photoId]);
            $db->query("UPDATE user_profiles SET profile_photo = ? WHERE user_id = ?", [$photo['file_path'], $photo['user_id']]);
        }

        $message = 'Fotoğraf onaylandı';
    } else {
        // Reddet - fotoğrafı sil
        $filePath = __DIR__ . '/../uploads/' . $photo['file_path'];
        if (file_exists($filePath)) {
            @unlink($filePath);
        }

        $db->query("DELETE FROM user_media WHERE id = ?", [$photoId]);

        $message = 'Fotoğraf reddedildi ve silindi';
    }

    echo json_encode(['success' => true, 'message' => $message]);

} catch (\Exception $e) {
    error_log("photo_action.php error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'İşlem hatası: ' . $e->getMessage()]);
}
