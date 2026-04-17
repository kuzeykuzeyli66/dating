<?php
/**
 * DatingTP - Admin Panel: Fotoğraf Onaylama
 * Superadmin onay bekleyen fotoğrafları onaylar/reddeder
 */

// Hata raporlamayı aç
ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once __DIR__ . '/auth_check.php'; // Session start ve temel auth kontrolü burada yapılıyor

// Sadece superadmin erişebilir
// NOT: auth_check.php zaten session başlattı ve admin_type değişkenini atadı
// Güvenli kontrol: admin_type session değişkeni ve geçerlilik kontrolü
$allowedTypes = ['superadmin'];
$currentAdminType = $_SESSION['admin_type'] ?? null;

if (!$currentAdminType || !in_array($currentAdminType, $allowedTypes)) {
    // Session değişkeni yoksa veya yetkili değilse dashboard'a yönlendir
    error_log("approve_photos.php: Yetkisiz erişim denemesi. admin_type: " . ($currentAdminType ?? 'NULL'));
    header('Location: dashboard.php?error=unauthorized');
    exit;
}

$pageTitle = 'Fotoğraf Onaylama';

// Veritabanı bağlantısı (auth_check.php içinde db instance alınmış olabilir ama garanti olsun)
if (!isset($db)) {
    $db = \App\Core\Database::getInstance();
}

// Onay bekleyen fotoğrafları getir
$pendingPhotos = $db->query("
    SELECT um.*, u.nickname, u.email, up.profile_photo as current_profile
    FROM user_media um
    JOIN users u ON um.user_id = u.id
    LEFT JOIN user_profiles up ON up.user_id = u.id
    WHERE um.type = 'photo' 
      AND um.is_approved = 0
      AND um.is_active = 1
    ORDER BY um.created_at DESC
")->fetchAll();

$totalPending = count($pendingPhotos);
?>

<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>
        <?= $pageTitle ?> - DatingTP Admin
    </title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
            background: white;
            border-radius: 16px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            overflow: hidden;
        }

        .header {
            background: linear-gradient(135deg, #E91E63, #9C27B0);
            color: white;
            padding: 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .header h1 {
            font-size: 28px;
            font-weight: 600;
        }

        .badge {
            background: rgba(255, 255, 255, 0.2);
            padding: 8px 16px;
            border-radius: 20px;
            font-weight: bold;
        }

        .content {
            padding: 30px;
        }

        .photo-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 24px;
            margin-top: 20px;
        }

        .photo-card {
            background: white;
            border: 2px solid #e0e0e0;
            border-radius: 12px;
            overflow: hidden;
            transition: all 0.3s ease;
        }

        .photo-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.15);
        }

        .photo-image {
            width: 100%;
            height: 300px;
            object-fit: cover;
            background: #f5f5f5;
        }

        .photo-info {
            padding: 16px;
        }

        .user-info {
            display: flex;
            align-items: center;
            margin-bottom: 12px;
        }

        .user-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            margin-right: 12px;
            object-fit: cover;
            background: #E91E63;
        }

        .user-name {
            font-weight: 600;
            font-size: 16px;
            color: #333;
        }

        .user-email {
            font-size: 12px;
            color: #666;
        }

        .photo-meta {
            font-size: 12px;
            color: #999;
            margin-bottom: 12px;
        }

        .actions {
            display: flex;
            gap: 8px;
        }

        .btn {
            flex: 1;
            padding: 10px;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;
            font-size: 14px;
        }

        .btn-approve {
            background: linear-gradient(135deg, #4CAF50, #45a049);
            color: white;
        }

        .btn-approve:hover {
            background: linear-gradient(135deg, #45a049, #3d8b40);
        }

        .btn-reject {
            background: linear-gradient(135deg, #f44336, #d32f2f);
            color: white;
        }

        .btn-reject:hover {
            background: linear-gradient(135deg, #d32f2f, #b71c1c);
        }

        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #999;
        }

        .empty-state svg {
            width: 120px;
            height: 120px;
            margin-bottom: 20px;
            opacity: 0.3;
        }

        .alert {
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: none;
        }

        .alert-success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }

        .alert-error {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
    </style>
</head>

<body>
    <div class="container">
        <div class="header">
            <h1>📸
                <?= $pageTitle ?>
            </h1>
            <div class="badge">
                <?= $totalPending ?> Onay Bekliyor
            </div>
        </div>

        <div class="content">
            <div id="alertBox"></div>

            <?php if ($totalPending === 0): ?>
                <div class="empty-state">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                            d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
                    </svg>
                    <h2>Tüm Fotoğraflar Onaylandı!</h2>
                    <p>Onay bekleyen fotoğraf bulunmuyor.</p>
                </div>
            <?php else: ?>
                <div class="photo-grid">
                    <?php foreach ($pendingPhotos as $photo): ?>
                        <div class="photo-card" id="photo-<?= $photo['id'] ?>">
                            <img src="serve_media.php?path=<?= urlencode($photo['file_path']) ?>" alt="Pending Photo"
                                class="photo-image" onerror="this.src='https://via.placeholder.com/300x300?text=Error+Loading'">

                            <div class="photo-info">
                                <div class="user-info">
                                    <?php if ($photo['current_profile']): ?>
                                        <img src="serve_media.php?path=<?= urlencode($photo['current_profile']) ?>" alt="Avatar"
                                            class="user-avatar" onerror="this.style.display='none'">
                                    <?php endif; ?>
                                    <div>
                                        <div class="user-name">
                                            <?= htmlspecialchars($photo['nickname']) ?>
                                        </div>
                                        <div class="user-email">
                                            <?= htmlspecialchars($photo['email']) ?>
                                        </div>
                                    </div>
                                </div>

                                <div class="photo-meta">
                                    📅 Yüklenme:
                                    <?= date('d/m/Y H:i', strtotime($photo['created_at'])) ?><br>
                                    📏 Boyut:
                                    <?= round($photo['file_size'] / 1024, 2) ?> KB<br>
                                    🔢 ID:
                                    <?= $photo['id'] ?>
                                </div>

                                <div class="actions">
                                    <button class="btn btn-approve" onclick="processPhoto(<?= $photo['id'] ?>, 'approve')">
                                        ✓ Onayla
                                    </button>
                                    <button class="btn btn-reject" onclick="processPhoto(<?= $photo['id'] ?>, 'reject')">
                                        ✗ Reddet
                                    </button>
                                </div>
                            </div>
                        </div>
                    <?php endforeach; ?>
                </div>
            <?php endif; ?>
        </div>
    </div>

    <script>
        async function processPhoto(photoId, action) {
            const card = document.getElementById(`photo-${photoId}`);
            const buttons = card.querySelectorAll('.btn');

            // Disable buttons
            buttons.forEach(btn => btn.disabled = true);

            try {
                const response = await fetch('photo_action.php', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify({
                        photo_id: photoId,
                        action: action
                    })
                });

                const data = await response.json();

                if (data.success) {
                    // Animate card removal
                    card.style.transition = 'all 0.5s ease';
                    card.style.opacity = '0';
                    card.style.transform = 'scale(0.8)';

                    setTimeout(() => {
                        card.remove();

                        // Update badge count
                        const badge = document.querySelector('.badge');
                        const currentCount = parseInt(badge.textContent);
                        badge.textContent = `${currentCount - 1} Onay Bekliyor`;

                        // Show empty state if no more photos
                        const grid = document.querySelector('.photo-grid');
                        if (grid && grid.children.length === 0) {
                            location.reload();
                        }
                    }, 500);

                    showAlert(`Fotoğraf ${action === 'approve' ? 'onaylandı' : 'reddedildi'}!`, 'success');
                } else {
                    showAlert(data.message || 'İşlem başarısız', 'error');
                    buttons.forEach(btn => btn.disabled = false);
                }
            } catch (error) {
                showAlert('Bağlantı hatası: ' + error.message, 'error');
                buttons.forEach(btn => btn.disabled = false);
            }
        }

        function showAlert(message, type) {
            const alertBox = document.getElementById('alertBox');
            alertBox.innerHTML = `<div class="alert alert-${type}">${message}</div>`;
            alertBox.firstChild.style.display = 'block';
            setTimeout(() => {
                alertBox.innerHTML = '';
            }, 3000);
        }
    </script>
</body>

</html>