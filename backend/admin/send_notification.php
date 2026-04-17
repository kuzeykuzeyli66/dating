<?php
/**
 * DatingTP - Admin Panel: Toplu Bildirim Gönderme
 */

// Hata raporlamayı aç
ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once __DIR__ . '/auth_check.php'; // Session start ve temel auth kontrolü

// Sadece admin ve superadmin
if (!isset($_SESSION['admin_type']) || !in_array($_SESSION['admin_type'], ['admin', 'superadmin'])) {
    header('Location: login.php');
    exit;
}

$pageTitle = 'Toplu Bildirim Gönder';
$successMessage = '';
$errorMessage = '';

// Form gönderildi mi?
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $title = trim($_POST['title'] ?? '');
    $body = trim($_POST['body'] ?? '');
    $target = $_POST['target'] ?? 'all';
    $genderFilter = $_POST['gender'] ?? '';
    $countryFilter = $_POST['country_id'] ?? '';

    if (empty($title) || empty($body)) {
        $errorMessage = 'Lütfen tüm alanları doldurun';
    } else {
        try {
            // Database bağlantısı
            require_once __DIR__ . '/../config/database.php';
            $dbConfig = require __DIR__ . '/../config/database.php';

            $pdo = new PDO(
                "mysql:host={$dbConfig['host']};dbname={$dbConfig['database']};charset=utf8mb4",
                $dbConfig['username'],
                $dbConfig['password'],
                [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
            );

            // Hedef kullanıcıları belirle
            $whereClause = "WHERE type = 'customer' AND deleted_at IS NULL"; // Sadece müşteri kullanıcılar

            switch ($target) {
                case 'active':
                    $whereClause .= " AND last_online_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)";
                    break;
                case 'new':
                    $whereClause .= " AND created_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR)";
                    break;
                // 'all' için ek filtre yok
            }

            // Cinsiyet filtresi
            $queryParams = [];
            if (!empty($genderFilter) && in_array($genderFilter, ['male', 'female'])) {
                $whereClause .= " AND gender = ?";
                $queryParams[] = $genderFilter;
            }

            // Ülke filtresi
            if (!empty($countryFilter) && is_numeric($countryFilter)) {
                $whereClause .= " AND country_id = ?";
                $queryParams[] = (int) $countryFilter;
            }

            // Kullanıcı ID'lerini al
            $stmt = $pdo->prepare("SELECT id FROM users $whereClause");
            $stmt->execute($queryParams);
            $userIds = $stmt->fetchAll(PDO::FETCH_COLUMN);

            $sentCount = 0;

            if (!empty($userIds)) {
                // NotificationService kullan
                require_once __DIR__ . '/../Services/NotificationService.php';

                foreach ($userIds as $userId) {
                    try {
                        \App\Services\NotificationService::sendAdminBroadcast($userId, $title, $body);
                        $sentCount++;
                    } catch (Exception $e) {
                        // Tek kullanıcı hatası devam etsin
                        error_log("Notification send error for user $userId: " . $e->getMessage());
                    }
                }

                $successMessage = "✅ Başarılı! $sentCount kullanıcıya bildirim gönderildi.";
            } else {
                $errorMessage = "Hedef kitlede kullanıcı bulunamadı.";
            }

        } catch (PDOException $e) {
            $errorMessage = "Veritabanı hatası: " . $e->getMessage();
        } catch (Exception $e) {
            $errorMessage = "Hata: " . $e->getMessage();
        }
    }
}

// Ülke listesini çek
$countries = [];
try {
    require_once __DIR__ . '/../config/database.php';
    $dbConfig = require __DIR__ . '/../config/database.php';
    $pdo2 = new PDO(
        "mysql:host={$dbConfig['host']};dbname={$dbConfig['database']};charset=utf8mb4",
        $dbConfig['username'],
        $dbConfig['password'],
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
    );
    $countries = $pdo2->query("SELECT id, name FROM countries ORDER BY name ASC")->fetchAll(PDO::FETCH_ASSOC);
} catch (Exception $e) {
    // Ülke listesi yüklenemezse boş bırak
}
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
            font-family: 'Segoe UI', sans-serif;
            background-color: #f5f5f5;
        }

        .container {
            max-width: 800px;
            margin: 50px auto;
            background: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
        }

        h1 {
            color: #E91E63;
            margin-bottom: 30px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        label {
            display: block;
            font-weight: bold;
            margin-bottom: 8px;
            color: #333;
        }

        input[type="text"],
        textarea,
        select {
            width: 100%;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 6px;
            font-size: 14px;
        }

        textarea {
            resize: vertical;
            min-height: 120px;
        }

        .char-count {
            font-size: 12px;
            color: #666;
            margin-top: 4px;
        }

        .btn {
            background: linear-gradient(135deg, #E91E63, #9C27B0);
            color: white;
            border: none;
            padding: 14px 28px;
            border-radius: 6px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            width: 100%;
        }

        .btn:hover {
            opacity: 0.9;
        }

        .alert {
            padding: 15px;
            border-radius: 6px;
            margin-bottom: 20px;
        }

        .alert-success {
            background-color: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }

        .alert-error {
            background-color: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }

        .info-box {
            background: #f0f7ff;
            padding: 15px;
            border-left: 4px solid #2196F3;
            margin-bottom: 20px;
        }

        .info-box h3 {
            color: #2196F3;
            margin-bottom: 8px;
        }

        .info-box p {
            font-size: 14px;
            color: #666;
        }

        .back-link {
            display: inline-block;
            margin-bottom: 20px;
            color: #666;
            text-decoration: none;
        }

        .back-link:hover {
            color: #E91E63;
        }
    </style>
</head>

<body>
    <div class="container">
        <a href="index.php" class="back-link">← Ana Sayfa</a>

        <h1>📢 <?= $pageTitle ?></h1>

        <div class="info-box">
            <h3>ℹ️ Bilgilendirme</h3>
            <p>Bu panel üzerinden tüm kullanıcılara, aktif kullanıcılara veya yeni kullanıcılara toplu bildirim
                gönderebilirsiniz.</p>
            <p><strong>Not:</strong> Bildirimler push notification (mobil bildiri) olarak kullanıcıların telefonlarına
                iletilecektir.</p>
        </div>

        <?php if ($successMessage): ?>
            <div class="alert alert-success"><?= $successMessage ?></div>
        <?php endif; ?>

        <?php if ($errorMessage): ?>
            <div class="alert alert-error">❌ <?= $errorMessage ?></div>
        <?php endif; ?>

        <form method="POST">
            <div class="form-group">
                <label for="title">Bildirim Başlığı *</label>
                <input type="text" id="title" name="title" maxlength="100" required placeholder="Örn: Yeni Özellik!">
                <div class="char-count"><span id="titleCount">0</span>/100</div>
            </div>

            <div class="form-group">
                <label for="body">Bildirim İçeriği *</label>
                <textarea id="body" name="body" maxlength="500" required
                    placeholder="Bildirimin içeriğini buraya yazın..."></textarea>
                <div class="char-count"><span id="bodyCount">0</span>/500</div>
            </div>

            <div class="form-group">
                <label for="target">Hedef Kitle *</label>
                <select id="target" name="target" required>
                    <option value="all">Tüm Kullanıcılar</option>
                    <option value="active">Aktif Kullanıcılar (Son 7 gün)</option>
                    <option value="new">Yeni Kullanıcılar (Son 24 saat)</option>
                </select>
            </div>

            <div style="display: flex; gap: 16px;">
                <div class="form-group" style="flex: 1;">
                    <label for="gender">Cinsiyet Filtresi</label>
                    <select id="gender" name="gender">
                        <option value="">Tümü</option>
                        <option value="male">Erkek</option>
                        <option value="female">Kadın</option>
                    </select>
                </div>

                <div class="form-group" style="flex: 1;">
                    <label for="country_id">Ülke Filtresi</label>
                    <select id="country_id" name="country_id">
                        <option value="">Tümü</option>
                        <?php foreach ($countries as $country): ?>
                            <option value="<?= $country['id'] ?>"><?= htmlspecialchars($country['name']) ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
            </div>

            <button type="submit" class="btn">📤 Gönder</button>
        </form>
    </div>

    <script>
        const titleInput = document.getElementById('title');
        const bodyInput = document.getElementById('body');
        const titleCount = document.getElementById('titleCount');
        const bodyCount = document.getElementById('bodyCount');

        // Character counter
        titleInput.addEventListener('input', () => {
            titleCount.textContent = titleInput.value.length;
        });

        bodyInput.addEventListener('input', () => {
            bodyCount.textContent = bodyInput.value.length;
        });
    </script>
</body>

</html>