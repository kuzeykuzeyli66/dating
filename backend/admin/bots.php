<?php
/**
 * DatingTP - Bot Yönetimi (Tam Kapsamlı)
 * Lokasyon, İlginç Hikaye, Tüm Medya Türleri, Story Desteği
 */
require_once 'auth_check.php';

// bot_media_folders tablosunu kontrol et / oluştur
try {
    $db->query("SELECT 1 FROM bot_media_folders LIMIT 1");
} catch (Exception $e) {
    $db->query("
        CREATE TABLE IF NOT EXISTS bot_media_folders (
            id INT AUTO_INCREMENT PRIMARY KEY,
            bot_id INT NOT NULL,
            media_type ENUM('photo_message', 'video_message', 'audio_message') NOT NULL,
            folder_name VARCHAR(255) NOT NULL,
            sort_order INT DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            INDEX idx_bot_media_type (bot_id, media_type)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ");
}

// bot_media tablosuna folder_id ekle (yoksa)
try {
    $db->query("SELECT folder_id FROM bot_media LIMIT 1");
} catch (Exception $e) {
    $db->query("ALTER TABLE bot_media ADD COLUMN folder_id INT NULL DEFAULT NULL AFTER media_type");
}

$action = $_GET['action'] ?? 'list';
// Bot ID hem GET hem POST'tan alınabilir (form submit için)
$botId = $_GET['id'] ?? $_POST['bot_id'] ?? null;
if ($botId) {
    $botId = (int) $botId;
    // Eğer POST'tan bot_id geldiyse ve action edit değilse, edit olarak ayarla
    if (isset($_POST['bot_id']) && $action !== 'edit') {
        $action = 'edit';
    }
}
$message = '';
$error = '';

// Şehirleri ve ülkeleri getir
$countries = $db->query("SELECT * FROM countries WHERE is_active = 1 ORDER BY sort_order, name")->fetchAll();
$cities = $db->query("SELECT * FROM cities ORDER BY name")->fetchAll(); // Tüm şehirler (JS ile filtrelenir)

// Bot oluşturma
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['create_bot'])) {
    $nickname = trim($_POST['nickname']);
    $gender = $_POST['gender'];
    $age = (int) $_POST['age'];
    $countryId = (int) ($_POST['country_id'] ?? 1);
    $cityId = (int) ($_POST['city_id'] ?? 0);
    $district = trim($_POST['district'] ?? '');
    $biography = trim($_POST['biography'] ?? '');
    $interestingStory = trim($_POST['interesting_story'] ?? '');
    $storyPreviewLength = (int) ($_POST['story_preview_length'] ?? 350);

    if (empty($nickname) || empty($gender) || $age < 18) {
        $error = 'Tüm alanları doldurun (yaş min 18)';
    } else {
        $botEmail = 'bot_' . time() . '_' . rand(1000, 9999) . '@datingtp.bot';

        $db->query("
            INSERT INTO users (email, nickname, gender, age, country_id, city_id, district, type, is_online, created_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, 'bot', 1, NOW())
        ", [$botEmail, $nickname, $gender, $age, $countryId ?: 1, $cityId ?: null, $district ?: null]);

        $newBotId = $db->lastInsertId();

        $db->query("
            INSERT INTO user_profiles (user_id, biography, interesting_story, story_preview_limit, created_at)
            VALUES (?, ?, ?, ?, NOW())
        ", [$newBotId, $biography, $interestingStory, $storyPreviewLength]);

        header("Location: bots.php?action=edit&id=$newBotId&created=1");
        exit;
    }
}

// Bot güncelleme
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_bot'])) {
    $botId = (int) $_POST['bot_id'];
    $nickname = trim($_POST['nickname']);
    $gender = $_POST['gender'];
    $age = (int) $_POST['age'];
    $countryId = (int) ($_POST['country_id'] ?? 1);
    $cityId = (int) ($_POST['city_id'] ?? 0);
    $district = trim($_POST['district'] ?? '');
    $biography = trim($_POST['biography'] ?? '');
    $interestingStory = trim($_POST['interesting_story'] ?? '');
    $storyPreviewLength = (int) ($_POST['story_preview_length'] ?? 350);
    $isOnline = isset($_POST['is_online']) ? 1 : 0;

    $db->query("
        UPDATE users SET 
            nickname = ?, gender = ?, age = ?,
            country_id = ?, city_id = ?, district = ?, is_online = ? 
        WHERE id = ?
    ", [$nickname, $gender, $age, $countryId ?: 1, $cityId ?: null, $district ?: null, $isOnline, $botId]);

    // user_profiles - INSERT eğer yoksa, UPDATE eğer varsa
    $db->query("
        INSERT INTO user_profiles (user_id, biography, interesting_story, story_preview_limit, created_at)
        VALUES (?, ?, ?, ?, NOW())
        ON DUPLICATE KEY UPDATE 
            biography = VALUES(biography),
            interesting_story = VALUES(interesting_story),
            story_preview_limit = VALUES(story_preview_limit),
            updated_at = NOW()
    ", [$botId, $biography, $interestingStory, $storyPreviewLength]);

    $message = 'Bot güncellendi';
}

// Klasör oluşturma
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['create_folder'])) {
    $botId = (int) $_POST['bot_id'];
    $mediaType = $_POST['media_type'] ?? '';
    $folderName = trim($_POST['folder_name'] ?? '');

    if ($botId > 0 && in_array($mediaType, ['photo_message', 'video_message', 'audio_message']) && !empty($folderName)) {
        $db->query(
            "INSERT INTO bot_media_folders (bot_id, media_type, folder_name) VALUES (?, ?, ?)",
            [$botId, $mediaType, $folderName]
        );
        $message = 'Klasör oluşturuldu: ' . $folderName;
    } else {
        $error = 'Geçersiz klasör bilgileri';
    }
    header("Location: bots.php?action=edit&id=$botId");
    exit;
}

// Klasör silme
if (isset($_GET['delete_folder'])) {
    $folderId = (int) $_GET['delete_folder'];
    $folder = $db->query("SELECT * FROM bot_media_folders WHERE id = ?", [$folderId])->fetch();
    if ($folder) {
        // Klasördeki medyaları klasörsüz yap
        $db->query("UPDATE bot_media SET folder_id = NULL WHERE folder_id = ?", [$folderId]);
        $db->query("DELETE FROM bot_media_folders WHERE id = ?", [$folderId]);
        $message = 'Klasör silindi (medyalar korundu)';
        header("Location: bots.php?action=edit&id=" . $folder['bot_id']);
        exit;
    }
}

// Medya yükleme (tüm tipler)
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['upload_media'])) {
    // DEBUG: Log POST values
    error_log("DEBUG bots.php upload_media - POST bot_id: " . ($_POST['bot_id'] ?? 'NULL') . ", media_type: " . ($_POST['media_type'] ?? 'NULL'));

    $botId = (int) ($_POST['bot_id'] ?? 0);
    $mediaType = $_POST['media_type'] ?? ''; // video, audio, video_message, audio_message, photo_message, story

    // Validate bot exists
    if ($botId <= 0) {
        $error = 'Geçersiz bot ID (Alınan değer: ' . ($_POST['bot_id'] ?? 'boş') . ')';
    } else {
        $botExists = $db->query("SELECT id FROM users WHERE id = ? AND type = 'bot'", [$botId])->fetch();
        if (!$botExists) {
            $error = 'Bot bulunamadı';
        } elseif (isset($_FILES['media']) && $_FILES['media']['error'] === UPLOAD_ERR_OK) {
            $file = $_FILES['media'];
            $extension = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));

            $allowedVideo = ['mp4', 'webm', 'mov'];
            $allowedAudio = ['mp3', 'wav', 'ogg', 'm4a'];
            $allowedPhoto = ['jpg', 'jpeg', 'png', 'webp'];

            $valid = false;
            if (in_array($mediaType, ['video', 'video_message', 'story']) && in_array($extension, $allowedVideo)) {
                $valid = true;
            } elseif (in_array($mediaType, ['audio', 'audio_message']) && in_array($extension, $allowedAudio)) {
                $valid = true;
            } elseif ($mediaType === 'photo_message' && in_array($extension, $allowedPhoto)) {
                $valid = true;
            } elseif ($mediaType === 'story' && in_array($extension, array_merge($allowedVideo, $allowedPhoto))) {
                $valid = true;
            }

            if (!$valid) {
                $error = 'Geçersiz dosya formatı';
            } elseif ($file['size'] > 50 * 1024 * 1024) {
                $error = 'Dosya çok büyük (max 50MB)';
            } else {
                $uploadDir = __DIR__ . '/../uploads/bots/' . $botId . '/' . $mediaType;
                if (!is_dir($uploadDir))
                    mkdir($uploadDir, 0755, true);

                $filename = $mediaType . '_' . time() . '_' . rand(100, 999) . '.' . $extension;
                $filePath = $uploadDir . '/' . $filename;

                if (move_uploaded_file($file['tmp_name'], $filePath)) {
                    $relativePath = 'bots/' . $botId . '/' . $mediaType . '/' . $filename;

                    // Video için thumbnail oluştur (FFmpeg ile)
                    if (in_array($extension, ['mp4', 'webm', 'mov'])) {
                        $thumbFilename = pathinfo($filename, PATHINFO_FILENAME) . '.thumb.jpg';
                        $thumbPath = $uploadDir . '/' . $thumbFilename;

                        // FFmpeg komutu - ilk saniyeden kare al
                        $ffmpegCmd = "ffmpeg -i " . escapeshellarg($filePath) . " -ss 00:00:00.500 -vframes 1 -q:v 2 " . escapeshellarg($thumbPath) . " 2>&1";
                        exec($ffmpegCmd, $output, $returnCode);

                        // FFmpeg yoksa veya hata olduysa, GD ile placeholder oluştur
                        if ($returnCode !== 0 || !file_exists($thumbPath)) {
                            $img = imagecreatetruecolor(200, 200);
                            $bgColor = imagecolorallocate($img, 30, 30, 30);
                            $iconColor = imagecolorallocate($img, 150, 150, 150);
                            imagefill($img, 0, 0, $bgColor);
                            $points = [80, 60, 80, 140, 140, 100];
                            imagefilledpolygon($img, $points, 3, $iconColor);
                            imagejpeg($img, $thumbPath, 80);
                            imagedestroy($img);
                        }
                    }

                    $folderId = !empty($_POST['folder_id']) ? (int) $_POST['folder_id'] : null;
                    $db->query("
                        INSERT INTO bot_media (bot_id, media_type, folder_id, file_path, created_at)
                        VALUES (?, ?, ?, ?, NOW())
                    ", [$botId, $mediaType, $folderId, $relativePath]);

                    // has_video_call / has_audio_call güncelle
                    if ($mediaType === 'video') {
                        $db->query("UPDATE user_profiles SET has_video_call = 1 WHERE user_id = ?", [$botId]);
                    } elseif ($mediaType === 'audio') {
                        $db->query("UPDATE user_profiles SET has_audio_call = 1 WHERE user_id = ?", [$botId]);
                    }

                    header("Location: bots.php?action=edit&id=$botId&uploaded=1");
                    exit;
                } else {
                    $error = 'Dosya yüklenemedi';
                }
            }
        } else {
            $error = 'Dosya seçilmedi veya hata oluştu';
        }
    }
}

// Medya silme
if (isset($_GET['delete_media'])) {
    $mediaId = (int) $_GET['delete_media'];
    $media = $db->query("SELECT * FROM bot_media WHERE id = ?", [$mediaId])->fetch();

    if ($media) {
        $filePath = __DIR__ . '/../uploads/' . $media['file_path'];
        if (file_exists($filePath))
            unlink($filePath);

        $db->query("DELETE FROM bot_media WHERE id = ?", [$mediaId]);

        // has_video_call / has_audio_call güncelle
        $botId = $media['bot_id'];
        $videoCount = $db->query("SELECT COUNT(*) as c FROM bot_media WHERE bot_id = ? AND media_type = 'video'", [$botId])->fetch()['c'];
        $audioCount = $db->query("SELECT COUNT(*) as c FROM bot_media WHERE bot_id = ? AND media_type = 'audio'", [$botId])->fetch()['c'];
        $db->query(
            "UPDATE user_profiles SET has_video_call = ?, has_audio_call = ? WHERE user_id = ?",
            [$videoCount > 0 ? 1 : 0, $audioCount > 0 ? 1 : 0, $botId]
        );

        $message = 'Medya silindi';
        header("Location: bots.php?action=edit&id=" . $media['bot_id'] . "&msg=deleted");
        exit;
    }
}

// Fotoğraf silme
if (isset($_GET['delete_photo'])) {
    $photoId = (int) $_GET['delete_photo'];
    $photo = $db->query("SELECT * FROM user_media WHERE id = ?", [$photoId])->fetch();

    if ($photo) {
        $filePath = __DIR__ . '/../uploads/' . $photo['file_path'];
        if (file_exists($filePath))
            unlink($filePath);

        $db->query("DELETE FROM user_media WHERE id = ?", [$photoId]);

        $message = 'Fotoğraf silindi';
        header("Location: bots.php?action=edit&id=" . $photo['user_id']);
        exit;
    }
}

// Fotoğraf yükleme (eski uyumluluk)
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['upload_photo'])) {
    $botId = (int) $_POST['bot_id'];
    $isProfile = isset($_POST['is_profile']) ? 1 : 0;

    if (isset($_FILES['photo']) && $_FILES['photo']['error'] === UPLOAD_ERR_OK) {
        $file = $_FILES['photo'];
        $extension = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));

        if (!in_array($extension, ['jpg', 'jpeg', 'png', 'webp'])) {
            $error = 'Geçersiz fotoğraf formatı';
        } elseif ($file['size'] > 8 * 1024 * 1024) {
            $error = 'Fotoğraf çok büyük (max 8MB)';
        } else {
            $uploadDir = __DIR__ . '/../uploads/bots/' . $botId;
            if (!is_dir($uploadDir))
                mkdir($uploadDir, 0755, true);

            $filename = 'photo_' . time() . '.' . $extension;
            $filePath = $uploadDir . '/' . $filename;

            if (move_uploaded_file($file['tmp_name'], $filePath)) {
                $relativePath = 'bots/' . $botId . '/' . $filename;

                if ($isProfile) {
                    $db->query("UPDATE user_profiles SET profile_photo = ? WHERE user_id = ?", [$relativePath, $botId]);
                }

                $db->query("
                    INSERT INTO user_media (user_id, type, file_path, file_name, file_size, mime_type, is_profile_photo, is_active, is_approved, approved_by, approved_at, created_at)
                    VALUES (?, 'photo', ?, ?, ?, ?, ?, 1, 1, ?, NOW(), NOW())
                ", [$botId, $relativePath, $filename, $file['size'], $file['type'], $isProfile, $adminId]);

                $message = 'Fotoğraf yüklendi';
            }
        }
    }
}

// Bot listesi
$bots = $db->query("
    SELECT u.*, 
           COALESCE(up.profile_photo, (SELECT file_path FROM user_media WHERE user_id = u.id AND is_profile_photo = 1 LIMIT 1)) as profile_photo, 
           up.biography, up.has_video_call, up.has_audio_call, c.name as city_name,
           (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'video') as video_count,
           (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'audio') as audio_count,
           (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'video_message') as video_msg_count,
           (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'audio_message') as audio_msg_count,
           (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'photo_message') as photo_msg_count,
           (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'story') as story_count,
           (SELECT COUNT(*) FROM user_media WHERE user_id = u.id AND type = 'photo') as photo_count
    FROM users u
    LEFT JOIN user_profiles up ON up.user_id = u.id
    LEFT JOIN cities c ON c.id = u.city_id
    WHERE u.type = 'bot' AND u.deleted_at IS NULL
    ORDER BY u.created_at DESC
")->fetchAll();

// Düzenleme için bot bilgisi
$editBot = null;
$botMedia = [];
$botPhotos = [];

if ($action === 'edit' && $botId) {
    $editBot = $db->query("
        SELECT u.*, up.*, c.name as city_name FROM users u
        LEFT JOIN user_profiles up ON up.user_id = u.id
        LEFT JOIN cities c ON c.id = u.city_id
        WHERE u.id = ? AND u.type = 'bot'
    ", [$botId])->fetch();

    $botMedia = $db->query("
        SELECT bm.*, bmf.folder_name
        FROM bot_media bm
        LEFT JOIN bot_media_folders bmf ON bmf.id = bm.folder_id
        WHERE bm.bot_id = ?
        ORDER BY bm.media_type, bm.folder_id, bm.created_at DESC
    ", [$botId])->fetchAll();

    $botFolders = $db->query("
        SELECT * FROM bot_media_folders WHERE bot_id = ? ORDER BY media_type, sort_order, folder_name
    ", [$botId])->fetchAll();

    // Bot fotoğraflarını otomatik onayla (admin yüklediği için onay gerektirmez)
    $db->query("
        UPDATE user_media SET is_approved = 1, is_active = 1, approved_at = COALESCE(approved_at, NOW())
        WHERE user_id = ? AND type = 'photo' AND is_approved = 0
    ", [$botId]);

    $botPhotos = $db->query("
        SELECT * FROM user_media WHERE user_id = ? AND type = 'photo' ORDER BY is_profile_photo DESC, created_at DESC
    ", [$botId])->fetchAll();

    if (isset($_GET['created'])) {
        $message = 'Bot oluşturuldu! Şimdi fotoğraf ve medya ekleyebilirsiniz.';
    }
}

// Medya tiplerini grupla
function groupMediaByType($media)
{
    $grouped = [
        'video' => [],
        'audio' => [],
        'video_message' => [],
        'audio_message' => [],
        'photo_message' => [],
        'story' => []
    ];
    foreach ($media as $m) {
        $grouped[$m['media_type']][] = $m;
    }
    return $grouped;
}

// Klasörleri tip bazında grupla
function groupFoldersByType($folders)
{
    $grouped = [
        'photo_message' => [],
        'video_message' => [],
        'audio_message' => []
    ];
    foreach ($folders as $f) {
        $grouped[$f['media_type']][] = $f;
    }
    return $grouped;
}

// Medyayı klasöre göre grupla
function groupMediaByFolder($media, $mediaType)
{
    $grouped = ['_none' => []]; // Klasörsüz medyalar
    foreach ($media as $m) {
        if ($m['media_type'] !== $mediaType) continue;
        $folderId = $m['folder_id'] ?? '_none';
        if (!$folderId) $folderId = '_none';
        if (!isset($grouped[$folderId])) $grouped[$folderId] = [];
        $grouped[$folderId][] = $m;
    }
    return $grouped;
}

$groupedMedia = $botMedia ? groupMediaByType($botMedia) : [];
$groupedFolders = isset($botFolders) ? groupFoldersByType($botFolders) : [];
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bot Yönetimi - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <style>
        .media-section {
            margin-bottom: 1.5rem;
        }

        .media-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
            gap: 10px;
        }

        .media-item {
            position: relative;
            background: #f8f9fa;
            border-radius: 8px;
            overflow: hidden;
        }

        .media-item video,
        .media-item audio,
        .media-item img {
            width: 100%;
        }

        .media-item .delete-btn {
            position: absolute;
            top: 5px;
            right: 5px;
        }

        .call-icons {
            font-size: 1.2rem;
        }

        .call-icons .has {
            color: #28a745;
        }

        .call-icons .no {
            color: #ccc;
        }
    </style>
</head>

<body>
    <?php include 'includes/navbar.php'; ?>

    <div class="container-fluid">
        <div class="row">
            <?php include 'includes/sidebar.php'; ?>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 py-4">
                <?php if ($message): ?>
                    <div class="alert alert-success alert-dismissible fade show">
                        <?= htmlspecialchars($message) ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <?php if ($error): ?>
                    <div class="alert alert-danger alert-dismissible fade show">
                        <?= htmlspecialchars($error) ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <?php if ($action === 'edit' && $editBot): ?>
                    <!-- Bot Düzenleme -->
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h1 class="h2">Bot Düzenle: <?= htmlspecialchars($editBot['nickname']) ?></h1>
                        <a href="bots.php" class="btn btn-outline-secondary">← Geri</a>
                    </div>

                    <div class="row">
                        <!-- Sol - Temel Bilgiler -->
                        <div class="col-lg-4">
                            <div class="card mb-4">
                                <div class="card-header">
                                    <i class="bi bi-person me-2"></i>Temel Bilgiler
                                </div>
                                <div class="card-body">
                                    <form method="POST">
                                        <input type="hidden" name="bot_id" value="<?= $botId ?>">

                                        <div class="mb-3">
                                            <label class="form-label">İsim</label>
                                            <input type="text" name="nickname" class="form-control"
                                                value="<?= htmlspecialchars($editBot['nickname']) ?>" required>
                                        </div>

                                        <div class="row mb-3">
                                            <div class="col">
                                                <label class="form-label">Cinsiyet</label>
                                                <select name="gender" class="form-select">
                                                    <option value="female" <?= $editBot['gender'] === 'female' ? 'selected' : '' ?>>Kadın</option>
                                                    <option value="male" <?= $editBot['gender'] === 'male' ? 'selected' : '' ?>>Erkek</option>
                                                </select>
                                            </div>
                                            <div class="col">
                                                <label class="form-label">Yaş</label>
                                                <input type="number" name="age" class="form-control"
                                                    value="<?= $editBot['age'] ?>" min="18" max="99">
                                            </div>
                                        </div>

                                        <div class="mb-3">
                                            <label class="form-label">Ülke</label>
                                            <select name="country_id" id="editCountrySelect" class="form-select"
                                                onchange="filterCitiesByCountry(this.value, 'editCitySelect')">
                                                <option value="">Seçiniz</option>
                                                <?php foreach ($countries as $country): ?>
                                                    <option value="<?= $country['id'] ?>" <?= ($editBot['country_id'] ?? 1) == $country['id'] ? 'selected' : '' ?>>
                                                        <?= htmlspecialchars($country['name_tr'] ?? $country['name']) ?>
                                                    </option>
                                                <?php endforeach; ?>
                                            </select>
                                        </div>

                                        <div class="row mb-3">
                                            <div class="col">
                                                <label class="form-label">Şehir</label>
                                                <select name="city_id" id="editCitySelect" class="form-select">
                                                    <option value="">Seçiniz</option>
                                                    <?php foreach ($cities as $city): ?>
                                                        <option value="<?= $city['id'] ?>"
                                                            data-country-id="<?= $city['country_id'] ?>"
                                                            <?= $editBot['city_id'] == $city['id'] ? 'selected' : '' ?>
                                                            <?= ($editBot['country_id'] ?? 1) != $city['country_id'] ? 'style="display:none"' : '' ?>>
                                                            <?= htmlspecialchars($city['name']) ?>
                                                        </option>
                                                    <?php endforeach; ?>
                                                </select>
                                            </div>
                                            <div class="col">
                                                <label class="form-label">İlçe</label>
                                                <input type="text" name="district" class="form-control"
                                                    value="<?= htmlspecialchars($editBot['district'] ?? '') ?>"
                                                    placeholder="İlçe adı">
                                            </div>
                                        </div>

                                        <div class="mb-3">
                                            <label class="form-label">Biyografi</label>
                                            <textarea name="biography" class="form-control"
                                                rows="2"><?= htmlspecialchars($editBot['biography'] ?? '') ?></textarea>
                                        </div>

                                        <div class="mb-3">
                                            <label class="form-label">İlginç Hikaye</label>
                                            <textarea name="interesting_story" class="form-control" rows="4"
                                                placeholder="Başından geçen ilginç bir olay..."><?= htmlspecialchars($editBot['interesting_story'] ?? '') ?></textarea>
                                        </div>

                                        <div class="mb-3">
                                            <label class="form-label">Hikaye Ücretsiz Karakter Limiti</label>
                                            <input type="number" name="story_preview_length" class="form-control"
                                                value="<?= $editBot['story_preview_limit'] ?? 350 ?>" min="0" max="1000">
                                            <small class="text-muted">İlk X karakter ücretsiz görünür</small>
                                        </div>

                                        <div class="mb-3 form-check">
                                            <input type="checkbox" name="is_online" class="form-check-input" id="isOnline"
                                                <?= $editBot['is_online'] ? 'checked' : '' ?>>
                                            <label class="form-check-label" for="isOnline">Çevrimiçi göster</label>
                                        </div>

                                        <button type="submit" name="update_bot" class="btn btn-primary w-100">
                                            <i class="bi bi-save"></i> Kaydet
                                        </button>
                                    </form>
                                </div>
                            </div>

                            <!-- Profil Fotoğrafları -->
                            <div class="card mb-4">
                                <div class="card-header">
                                    <i class="bi bi-image me-2"></i>Profil Fotoğrafları (<?= count($botPhotos) ?>)
                                </div>
                                <div class="card-body">
                                    <form method="POST" enctype="multipart/form-data" class="mb-3">
                                        <input type="hidden" name="bot_id" value="<?= $botId ?>">
                                        <div class="input-group mb-2">
                                            <input type="file" name="photo" class="form-control" accept="image/*" required>
                                            <button type="submit" name="upload_photo" class="btn btn-success">Yükle</button>
                                        </div>
                                        <div class="form-check">
                                            <input type="checkbox" name="is_profile" class="form-check-input"
                                                id="isProfile">
                                            <label class="form-check-label" for="isProfile">Profil fotoğrafı</label>
                                        </div>
                                    </form>
                                    <div class="media-grid">
                                        <?php foreach ($botPhotos as $photo): ?>
                                            <div class="media-item">
                                                <img src="serve_media.php?path=<?= htmlspecialchars($photo['file_path']) ?>">
                                                <?php if ($photo['is_profile_photo']): ?>
                                                    <span class="badge bg-primary position-absolute top-0 start-0 m-1">Profil</span>
                                                <?php endif; ?>
                                                <a href="?action=edit&id=<?= $botId ?>&delete_photo=<?= $photo['id'] ?>"
                                                    class="delete-btn btn btn-sm btn-danger"
                                                    onclick="return confirm('Fotoğrafı silmek istediğinize emin misiniz?')">
                                                    <i class="bi bi-x"></i>
                                                </a>
                                            </div>
                                        <?php endforeach; ?>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Sağ - Medya Dosyaları -->
                        <div class="col-lg-8">
                            <!-- Arama Dosyaları (Video/Audio) -->
                            <div class="card mb-4">
                                <div class="card-header bg-primary text-white">
                                    <i class="bi bi-telephone me-2"></i>Arama Dosyaları (Görüntülü/Sesli)
                                </div>
                                <div class="card-body">
                                    <div class="row">
                                        <!-- Video Arama -->
                                        <div class="col-md-6 media-section">
                                            <h6><i class="bi bi-camera-video text-danger"></i> Görüntülü Arama
                                                (<?= count($groupedMedia['video'] ?? []) ?>)</h6>
                                            <form method="POST" enctype="multipart/form-data" class="mb-2">
                                                <input type="hidden" name="bot_id" value="<?= $botId ?>">
                                                <input type="hidden" name="media_type" value="video">
                                                <div class="input-group input-group-sm">
                                                    <input type="file" name="media" class="form-control" accept="video/*"
                                                        required>
                                                    <button type="submit" name="upload_media"
                                                        class="btn btn-success">+</button>
                                                </div>
                                            </form>
                                            <?php foreach ($groupedMedia['video'] ?? [] as $m): ?>
                                                <div class="media-item mb-2">
                                                    <video controls>
                                                        <source src="serve_media.php?path=<?= $m['file_path'] ?>">
                                                    </video>
                                                    <a href="?delete_media=<?= $m['id'] ?>"
                                                        class="delete-btn btn btn-sm btn-danger"
                                                        onclick="return confirm('Sil?')"><i class="bi bi-trash"></i></a>
                                                </div>
                                            <?php endforeach; ?>
                                        </div>

                                        <!-- Audio Arama -->
                                        <div class="col-md-6 media-section">
                                            <h6><i class="bi bi-mic text-info"></i> Sesli Arama
                                                (<?= count($groupedMedia['audio'] ?? []) ?>)</h6>
                                            <form method="POST" enctype="multipart/form-data" class="mb-2">
                                                <input type="hidden" name="bot_id" value="<?= $botId ?>">
                                                <input type="hidden" name="media_type" value="audio">
                                                <div class="input-group input-group-sm">
                                                    <input type="file" name="media" class="form-control" accept="audio/*"
                                                        required>
                                                    <button type="submit" name="upload_media"
                                                        class="btn btn-success">+</button>
                                                </div>
                                            </form>
                                            <?php foreach ($groupedMedia['audio'] ?? [] as $m): ?>
                                                <div class="media-item mb-2 p-2">
                                                    <audio controls class="w-100">
                                                        <source src="serve_media.php?path=<?= $m['file_path'] ?>">
                                                    </audio>
                                                    <a href="?delete_media=<?= $m['id'] ?>" class="btn btn-sm btn-danger mt-1"
                                                        onclick="return confirm('Sil?')"><i class="bi bi-trash"></i></a>
                                                </div>
                                            <?php endforeach; ?>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- Mesaj Dosyaları (Klasör Destekli) -->
                            <?php
                            $msgTypes = [
                                'photo_message' => ['icon' => 'bi-image', 'color' => 'primary', 'label' => 'Fotoğraf Mesajları', 'accept' => 'image/*'],
                                'video_message' => ['icon' => 'bi-camera-reels', 'color' => 'danger', 'label' => 'Video Mesajları', 'accept' => 'video/*'],
                                'audio_message' => ['icon' => 'bi-soundwave', 'color' => 'info', 'label' => 'Ses Mesajları', 'accept' => 'audio/*'],
                            ];
                            foreach ($msgTypes as $mType => $mConf):
                                $folders = $groupedFolders[$mType] ?? [];
                                $mediaByFolder = groupMediaByFolder($botMedia, $mType);
                                $totalCount = count($groupedMedia[$mType] ?? []);
                            ?>
                            <div class="card mb-4">
                                <div class="card-header bg-success text-white d-flex justify-content-between align-items-center">
                                    <span><i class="bi <?= $mConf['icon'] ?> me-2"></i><?= $mConf['label'] ?> (<?= $totalCount ?>)</span>
                                    <button type="button" class="btn btn-sm btn-light" data-bs-toggle="modal" data-bs-target="#folderModal_<?= $mType ?>">
                                        <i class="bi bi-folder-plus"></i> Yeni Klasör
                                    </button>
                                </div>
                                <div class="card-body">
                                    <!-- Dosya Yükleme -->
                                    <form method="POST" enctype="multipart/form-data" class="mb-3">
                                        <input type="hidden" name="bot_id" value="<?= $botId ?>">
                                        <input type="hidden" name="media_type" value="<?= $mType ?>">
                                        <div class="input-group input-group-sm">
                                            <select name="folder_id" class="form-select" style="max-width:200px;">
                                                <option value="">Klasörsüz</option>
                                                <?php foreach ($folders as $f): ?>
                                                    <option value="<?= $f['id'] ?>"><?= htmlspecialchars($f['folder_name']) ?></option>
                                                <?php endforeach; ?>
                                            </select>
                                            <input type="file" name="media" class="form-control" accept="<?= $mConf['accept'] ?>" required>
                                            <button type="submit" name="upload_media" class="btn btn-success">
                                                <i class="bi bi-upload"></i> Yükle
                                            </button>
                                        </div>
                                    </form>

                                    <!-- Klasörsüz Dosyalar -->
                                    <?php if (!empty($mediaByFolder['_none'])): ?>
                                    <div class="mb-3">
                                        <h6 class="text-muted"><i class="bi bi-folder2-open"></i> Klasörsüz (<?= count($mediaByFolder['_none']) ?>)</h6>
                                        <div class="media-grid">
                                            <?php foreach ($mediaByFolder['_none'] as $m): ?>
                                                <div class="media-item">
                                                    <?php if ($mType === 'photo_message'): ?>
                                                        <img src="serve_media.php?path=<?= $m['file_path'] ?>">
                                                    <?php elseif ($mType === 'video_message'): ?>
                                                        <video controls style="max-height:80px;width:100%"><source src="serve_media.php?path=<?= $m['file_path'] ?>"></video>
                                                    <?php else: ?>
                                                        <div class="p-2"><audio controls class="w-100"><source src="serve_media.php?path=<?= $m['file_path'] ?>"></audio></div>
                                                    <?php endif; ?>
                                                    <a href="?delete_media=<?= $m['id'] ?>" class="delete-btn btn btn-sm btn-danger" onclick="return confirm('Sil?')"><i class="bi bi-x"></i></a>
                                                </div>
                                            <?php endforeach; ?>
                                        </div>
                                    </div>
                                    <?php endif; ?>

                                    <!-- Klasörlerdeki Dosyalar -->
                                    <?php foreach ($folders as $folder):
                                        $folderMedia = $mediaByFolder[$folder['id']] ?? [];
                                    ?>
                                    <div class="mb-3 border rounded p-2">
                                        <div class="d-flex justify-content-between align-items-center mb-2">
                                            <h6 class="mb-0">
                                                <i class="bi bi-folder-fill text-warning"></i>
                                                <?= htmlspecialchars($folder['folder_name']) ?>
                                                <span class="badge bg-secondary"><?= count($folderMedia) ?></span>
                                            </h6>
                                            <a href="?delete_folder=<?= $folder['id'] ?>" class="btn btn-sm btn-outline-danger"
                                                onclick="return confirm('Klasör silinsin mi? (dosyalar korunur)')">
                                                <i class="bi bi-trash"></i>
                                            </a>
                                        </div>
                                        <?php if (empty($folderMedia)): ?>
                                            <p class="text-muted small mb-0">Boş klasör</p>
                                        <?php else: ?>
                                            <div class="media-grid">
                                                <?php foreach ($folderMedia as $m): ?>
                                                    <div class="media-item">
                                                        <?php if ($mType === 'photo_message'): ?>
                                                            <img src="serve_media.php?path=<?= $m['file_path'] ?>">
                                                        <?php elseif ($mType === 'video_message'): ?>
                                                            <video controls style="max-height:80px;width:100%"><source src="serve_media.php?path=<?= $m['file_path'] ?>"></video>
                                                        <?php else: ?>
                                                            <div class="p-2"><audio controls class="w-100"><source src="serve_media.php?path=<?= $m['file_path'] ?>"></audio></div>
                                                        <?php endif; ?>
                                                        <a href="?delete_media=<?= $m['id'] ?>" class="delete-btn btn btn-sm btn-danger" onclick="return confirm('Sil?')"><i class="bi bi-x"></i></a>
                                                    </div>
                                                <?php endforeach; ?>
                                            </div>
                                        <?php endif; ?>
                                    </div>
                                    <?php endforeach; ?>
                                </div>
                            </div>

                            <!-- Klasör Oluşturma Modal -->
                            <div class="modal fade" id="folderModal_<?= $mType ?>" tabindex="-1">
                                <div class="modal-dialog modal-sm">
                                    <div class="modal-content">
                                        <form method="POST">
                                            <input type="hidden" name="bot_id" value="<?= $botId ?>">
                                            <input type="hidden" name="media_type" value="<?= $mType ?>">
                                            <div class="modal-header">
                                                <h6 class="modal-title"><i class="bi bi-folder-plus"></i> Yeni Klasör</h6>
                                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                            </div>
                                            <div class="modal-body">
                                                <input type="text" name="folder_name" class="form-control" placeholder="Klasör adı" required>
                                            </div>
                                            <div class="modal-footer">
                                                <button type="submit" name="create_folder" class="btn btn-success">Oluştur</button>
                                            </div>
                                        </form>
                                    </div>
                                </div>
                            </div>
                            <?php endforeach; ?>

                            <!-- Story -->
                            <div class="card mb-4">
                                <div class="card-header bg-warning">
                                    <i class="bi bi-play-circle me-2"></i>Story Dosyaları
                                    (<?= count($groupedMedia['story'] ?? []) ?>)
                                </div>
                                <div class="card-body">
                                    <form method="POST" enctype="multipart/form-data" class="mb-3">
                                        <input type="hidden" name="bot_id" value="<?= $botId ?>">
                                        <input type="hidden" name="media_type" value="story">
                                        <div class="input-group">
                                            <input type="file" name="media" class="form-control" accept="video/*,image/*"
                                                required>
                                            <button type="submit" name="upload_media" class="btn btn-success">Story
                                                Ekle</button>
                                        </div>
                                        <small class="text-muted">Video veya fotoğraf yükleyebilirsiniz</small>
                                    </form>
                                    <div class="media-grid">
                                        <?php foreach ($groupedMedia['story'] ?? [] as $m): ?>
                                            <div class="media-item">
                                                <?php if (in_array(pathinfo($m['file_path'], PATHINFO_EXTENSION), ['mp4', 'webm', 'mov'])): ?>
                                                    <video controls>
                                                        <source src="serve_media.php?path=<?= $m['file_path'] ?>">
                                                    </video>
                                                <?php else: ?>
                                                    <img src="serve_media.php?path=<?= $m['file_path'] ?>">
                                                <?php endif; ?>
                                                <a href="?delete_media=<?= $m['id'] ?>" class="delete-btn btn btn-sm btn-danger"
                                                    onclick="return confirm('Sil?')"><i class="bi bi-x"></i></a>
                                            </div>
                                        <?php endforeach; ?>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                <?php elseif ($action === 'create'): ?>
                    <!-- Bot Oluşturma -->
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h1 class="h2">Yeni Bot Oluştur</h1>
                        <a href="bots.php" class="btn btn-outline-secondary">← Geri</a>
                    </div>

                    <div class="card" style="max-width: 700px;">
                        <div class="card-body">
                            <form method="POST">
                                <div class="row mb-3">
                                    <div class="col-md-6">
                                        <label class="form-label">İsim *</label>
                                        <input type="text" name="nickname" class="form-control" required>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label">Cinsiyet *</label>
                                        <select name="gender" class="form-select" required>
                                            <option value="female">Kadın</option>
                                            <option value="male">Erkek</option>
                                        </select>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label">Yaş *</label>
                                        <input type="number" name="age" class="form-control" value="25" min="18" max="99"
                                            required>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label">Ülke</label>
                                    <select name="country_id" id="createCountrySelect" class="form-select"
                                        onchange="filterCitiesByCountry(this.value, 'createCitySelect')">
                                        <option value="">Seçiniz</option>
                                        <?php foreach ($countries as $country): ?>
                                            <option value="<?= $country['id'] ?>" <?= $country['id'] == 1 ? 'selected' : '' ?>>
                                                <?= htmlspecialchars($country['name_tr'] ?? $country['name']) ?>
                                            </option>
                                        <?php endforeach; ?>
                                    </select>
                                </div>

                                <div class="row mb-3">
                                    <div class="col-md-6">
                                        <label class="form-label">Şehir</label>
                                        <select name="city_id" id="createCitySelect" class="form-select">
                                            <option value="">Seçiniz</option>
                                            <?php foreach ($cities as $city): ?>
                                                <option value="<?= $city['id'] ?>" data-country-id="<?= $city['country_id'] ?>"
                                                    <?= $city['country_id'] != 1 ? 'style="display:none"' : '' ?>>
                                                    <?= htmlspecialchars($city['name']) ?>
                                                </option>
                                            <?php endforeach; ?>
                                        </select>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label">İlçe</label>
                                        <input type="text" name="district" class="form-control" placeholder="İlçe adı">
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label">Biyografi</label>
                                    <textarea name="biography" class="form-control" rows="2"></textarea>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label">İlginç Hikaye</label>
                                    <textarea name="interesting_story" class="form-control" rows="4"
                                        placeholder="Başından geçen ilginç bir olay..."></textarea>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label">Hikaye Ücretsiz Karakter Limiti</label>
                                    <input type="number" name="story_preview_length" class="form-control" value="350"
                                        min="0" max="1000">
                                </div>

                                <button type="submit" name="create_bot" class="btn btn-primary">
                                    <i class="bi bi-plus-circle"></i> Oluştur
                                </button>
                            </form>
                        </div>
                    </div>

                <?php else: ?>
                    <!-- Bot Listesi -->
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h1 class="h2">Bot Yönetimi</h1>
                        <a href="bots.php?action=create" class="btn btn-primary">
                            <i class="bi bi-plus-circle"></i> Yeni Bot
                        </a>
                    </div>

                    <div class="card">
                        <div class="card-body">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th>Fotoğraf</th>
                                        <th>İsim</th>
                                        <th>Cinsiyet/Yaş</th>
                                        <th>Lokasyon</th>
                                        <th>Arama</th>
                                        <th>Mesaj</th>
                                        <th>Story</th>
                                        <th>Durum</th>
                                        <th></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <?php foreach ($bots as $bot): ?>
                                        <tr>
                                            <td>
                                                <img src="<?= $bot['profile_photo'] ? 'serve_media.php?path=' . $bot['profile_photo'] : 'https://via.placeholder.com/40' ?>"
                                                    class="rounded-circle" style="width:40px;height:40px;object-fit:cover;">
                                            </td>
                                            <td><strong><?= htmlspecialchars($bot['nickname']) ?></strong></td>
                                            <td><?= $bot['gender'] === 'female' ? '👩' : '👨' ?>         <?= $bot['age'] ?></td>
                                            <td>
                                                <?php if ($bot['city_name']): ?>
                                                    <?= htmlspecialchars($bot['city_name']) ?>
                                                    <?= $bot['district'] ? ', ' . htmlspecialchars($bot['district']) : '' ?>
                                                <?php else: ?>
                                                    <span class="text-muted">-</span>
                                                <?php endif; ?>
                                            </td>
                                            <td class="call-icons">
                                                <i class="bi bi-camera-video <?= $bot['video_count'] > 0 ? 'has' : 'no' ?>"
                                                    title="Video: <?= $bot['video_count'] ?>"></i>
                                                <i class="bi bi-mic <?= $bot['audio_count'] > 0 ? 'has' : 'no' ?>"
                                                    title="Audio: <?= $bot['audio_count'] ?>"></i>
                                            </td>
                                            <td>
                                                <small>
                                                    📷<?= $bot['photo_msg_count'] ?>
                                                    🎥<?= $bot['video_msg_count'] ?>
                                                    🎙️<?= $bot['audio_msg_count'] ?>
                                                </small>
                                            </td>
                                            <td><?= $bot['story_count'] ?> 📱</td>
                                            <td>
                                                <?php if ($bot['is_online']): ?>
                                                    <span class="badge bg-success">Çevrimiçi</span>
                                                <?php else: ?>
                                                    <span class="badge bg-secondary">Çevrimdışı</span>
                                                <?php endif; ?>
                                            </td>
                                            <td>
                                                <a href="bots.php?action=edit&id=<?= $bot['id'] ?>"
                                                    class="btn btn-sm btn-primary">
                                                    <i class="bi bi-pencil"></i>
                                                </a>
                                            </td>
                                        </tr>
                                    <?php endforeach; ?>
                                </tbody>
                            </table>
                        </div>
                    </div>
                <?php endif; ?>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Ülke değiştiğinde şehirleri filtrele
        function filterCitiesByCountry(countryId, citySelectId) {
            const citySelect = document.getElementById(citySelectId);
            if (!citySelect) return;

            const options = citySelect.querySelectorAll('option[data-country-id]');
            let firstVisible = null;

            options.forEach(option => {
                if (countryId === '' || option.dataset.countryId === countryId) {
                    option.style.display = '';
                    if (!firstVisible) firstVisible = option;
                } else {
                    option.style.display = 'none';
                    if (option.selected) option.selected = false;
                }
            });

            // İlk görünür şehri seç
            if (firstVisible && !citySelect.querySelector('option[data-country-id]:not([style*="display: none"])[selected]')) {
                citySelect.value = '';
            }
        }

        // Sayfa yüklendiğinde mevcut ülkeye göre filtrele
        document.addEventListener('DOMContentLoaded', function () {
            const editCountrySelect = document.getElementById('editCountrySelect');
            if (editCountrySelect && editCountrySelect.value) {
                filterCitiesByCountry(editCountrySelect.value, 'editCitySelect');
            }

            const createCountrySelect = document.getElementById('createCountrySelect');
            if (createCountrySelect && createCountrySelect.value) {
                filterCitiesByCountry(createCountrySelect.value, 'createCitySelect');
            }
        });
    </script>
</body>

</html>