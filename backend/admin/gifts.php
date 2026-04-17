<?php
/**
 * DatingTP - Admin Hediye Yönetimi
 * Superadmin tarafından hediye kataloğunu yönetme (Lottie/GIF/PNG)
 */
require_once 'auth_check.php';

// Superadmin kontrolü
if ($_SESSION['admin_type'] !== 'superadmin') {
    header('Location: dashboard.php?error=unauthorized');
    exit;
}

$uploadDir = __DIR__ . '/../uploads/gifts/';
if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0755, true);
}

// Hediye ekle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_gift'])) {
    $name = trim($_POST['name']);
    $nameEn = trim($_POST['name_en']) ?: $name;
    $emoji = $_POST['emoji'] ?: '🎁';
    $creditsCost = (int) $_POST['credits_cost'];
    $category = $_POST['category'] ?? 'general';
    $animationType = $_POST['animation_type'] ?? 'png';
    $isActive = isset($_POST['is_active']) ? 1 : 0;
    $isAnimated = isset($_POST['is_animated']) ? 1 : 0;

    // Dosya yükleme
    $animationFile = null;
    if (isset($_FILES['animation_file']) && $_FILES['animation_file']['error'] === UPLOAD_ERR_OK) {
        $file = $_FILES['animation_file'];
        $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));

        $allowedExt = [
            'lottie' => ['json'],
            'gif' => ['gif'],
            'png' => ['png', 'jpg', 'jpeg', 'webp']
        ];

        $allowed = $allowedExt[$animationType] ?? [];
        if (!in_array($ext, $allowed)) {
            $error = "Geçersiz dosya formatı. {$animationType} için: " . implode(', ', $allowed);
        } else {
            $filename = uniqid('gift_') . '.' . $ext;
            if (move_uploaded_file($file['tmp_name'], $uploadDir . $filename)) {
                $animationFile = $filename;
            }
        }
    }

    if (!isset($error)) {
        $maxSort = $db->query("SELECT MAX(sort_order) as max FROM gifts")->fetch()['max'] ?? 0;

        $db->query("
            INSERT INTO gifts
            (name, name_en, icon_path, credit_cost, is_active, sort_order)
            VALUES (?, ?, ?, ?, ?, ?)
        ", [$name, $nameEn, $animationFile, $creditsCost, $isActive, $maxSort + 1]);

        header("Location: gifts.php?success=added");
        exit;
    }
}

// Hediye güncelle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_gift'])) {
    $id = (int) $_POST['id'];
    $name = trim($_POST['name']);
    $nameEn = trim($_POST['name_en']) ?: $name;
    $emoji = $_POST['emoji'] ?: '🎁';
    $creditsCost = (int) $_POST['credits_cost'];
    $category = $_POST['category'] ?? 'general';
    $animationType = $_POST['animation_type'] ?? 'png';
    $isActive = isset($_POST['is_active']) ? 1 : 0;
    $isAnimated = isset($_POST['is_animated']) ? 1 : 0;

    // Mevcut dosyayı al
    $existing = $db->query("SELECT icon_path FROM gifts WHERE id = ?", [$id])->fetch();
    $animationFile = $existing['icon_path'] ?? null;

    // Yeni dosya yükleme
    if (isset($_FILES['animation_file']) && $_FILES['animation_file']['error'] === UPLOAD_ERR_OK) {
        $file = $_FILES['animation_file'];
        $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));

        $allowedExt = [
            'lottie' => ['json'],
            'gif' => ['gif'],
            'png' => ['png', 'jpg', 'jpeg', 'webp']
        ];

        $allowed = $allowedExt[$animationType] ?? [];
        if (in_array($ext, $allowed)) {
            // Eski dosyayı sil
            if ($animationFile && file_exists($uploadDir . $animationFile)) {
                @unlink($uploadDir . $animationFile);
            }

            $filename = uniqid('gift_') . '.' . $ext;
            if (move_uploaded_file($file['tmp_name'], $uploadDir . $filename)) {
                $animationFile = $filename;
            }
        }
    }

    $db->query("
        UPDATE gifts SET
            name = ?, name_en = ?, icon_path = ?,
            credit_cost = ?, is_active = ?
        WHERE id = ?
    ", [$name, $nameEn, $animationFile, $creditsCost, $isActive, $id]);

    header("Location: gifts.php?success=updated");
    exit;
}

// Hediye sil
if (isset($_GET['delete'])) {
    $id = (int) $_GET['delete'];

    // Kullanılmış mı kontrol et
    $usedCount = $db->query("SELECT COUNT(*) as c FROM sent_gifts WHERE gift_id = ?", [$id])->fetch()['c'];

    if ($usedCount > 0) {
        // Soft delete (pasife al)
        $db->query("UPDATE gifts SET is_active = 0 WHERE id = ?", [$id]);
        header("Location: gifts.php?success=deactivated");
    } else {
        // Dosyayı sil
        $gift = $db->query("SELECT icon_path FROM gifts WHERE id = ?", [$id])->fetch();
        if ($gift['icon_path'] && file_exists($uploadDir . $gift['icon_path'])) {
            @unlink($uploadDir . $gift['icon_path']);
        }
        $db->query("DELETE FROM gifts WHERE id = ?", [$id]);
        header("Location: gifts.php?success=deleted");
    }
    exit;
}

// Hediyeleri getir - gifts tablosu hediye kataloğu, sent_gifts gönderilen hediyeler
$gifts = $db->query("
    SELECT g.*,
           (SELECT COUNT(*) FROM sent_gifts WHERE gift_id = g.id) as sent_count,
           (SELECT COALESCE(SUM(credits_spent), 0) FROM sent_gifts WHERE gift_id = g.id) as total_credits
    FROM gifts g
    WHERE g.is_active = 1
    ORDER BY g.sort_order ASC
")->fetchAll();

// Kategoriler
$categories = [
    'love' => ['name' => 'Aşk', 'icon' => 'heart-fill', 'color' => '#e91e63'],
    'fun' => ['name' => 'Eğlence', 'icon' => 'emoji-laughing', 'color' => '#ff9800'],
    'special' => ['name' => 'Özel', 'icon' => 'star-fill', 'color' => '#9c27b0'],
    'premium' => ['name' => 'Premium', 'icon' => 'gem', 'color' => '#ffc107'],
    'general' => ['name' => 'Genel', 'icon' => 'gift', 'color' => '#667eea'],
];

// İstatistikler
$stats = $db->query("
    SELECT 
        (SELECT COUNT(*) FROM gifts WHERE is_active = 1) as total_gifts,
        (SELECT COUNT(*) FROM sent_gifts) as total_sent,
        (SELECT COALESCE(SUM(credits_spent), 0) FROM sent_gifts) as total_credits
")->fetch();
$stats['total_commission'] = 0; // commission sütunu yok
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hediye Yönetimi - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <style>
        .gift-card {
            border: 2px solid #e9ecef;
            border-radius: 12px;
            padding: 15px;
            height: 100%;
            transition: all 0.3s ease;
            text-align: center;
        }

        .gift-card:hover {
            box-shadow: 0 5px 20px rgba(0, 0, 0, 0.1);
            transform: translateY(-2px);
        }

        .gift-card.inactive {
            opacity: 0.5;
            background: #f8f9fa;
        }

        .gift-emoji {
            font-size: 48px;
            line-height: 1;
            margin-bottom: 10px;
        }

        .gift-animation {
            width: 64px;
            height: 64px;
            object-fit: contain;
            margin-bottom: 10px;
        }

        .gift-cost {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            padding: 4px 12px;
            border-radius: 20px;
            font-weight: 600;
            font-size: 0.9rem;
            display: inline-block;
        }

        .category-badge {
            padding: 3px 10px;
            border-radius: 15px;
            font-size: 0.75rem;
            font-weight: 500;
        }

        .stat-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 12px;
            padding: 20px;
        }

        .animation-type-icon {
            font-size: 0.8rem;
            padding: 2px 6px;
            border-radius: 4px;
            background: #e9ecef;
        }
    </style>
</head>

<body>
    <?php include 'includes/navbar.php'; ?>

    <div class="container-fluid">
        <div class="row">
            <?php include 'includes/sidebar.php'; ?>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 py-4">
                <?php if (isset($error)): ?>
                    <div class="alert alert-danger alert-dismissible fade show">
                        <?= htmlspecialchars($error) ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <?php if (isset($_GET['success'])): ?>
                    <div class="alert alert-success alert-dismissible fade show">
                        <?php
                        switch ($_GET['success']) {
                            case 'added':
                                echo 'Hediye başarıyla eklendi.';
                                break;
                            case 'updated':
                                echo 'Hediye başarıyla güncellendi.';
                                break;
                            case 'deleted':
                                echo 'Hediye silindi.';
                                break;
                            case 'deactivated':
                                echo 'Hediye pasife alındı (gönderim geçmişi mevcut).';
                                break;
                        }
                        ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <!-- İstatistikler -->
                <div class="row mb-4">
                    <div class="col-md-3">
                        <div class="stat-card">
                            <div class="d-flex align-items-center">
                                <i class="bi bi-gift fs-2 me-3"></i>
                                <div>
                                    <div class="opacity-75">Toplam Hediye</div>
                                    <div class="fs-4 fw-bold"><?= number_format($stats['total_gifts'] ?? 0) ?></div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="stat-card">
                            <div class="d-flex align-items-center">
                                <i class="bi bi-send fs-2 me-3"></i>
                                <div>
                                    <div class="opacity-75">Gönderilen</div>
                                    <div class="fs-4 fw-bold"><?= number_format($stats['total_sent'] ?? 0) ?></div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="stat-card">
                            <div class="d-flex align-items-center">
                                <i class="bi bi-coin fs-2 me-3"></i>
                                <div>
                                    <div class="opacity-75">Harcanan Kredi</div>
                                    <div class="fs-4 fw-bold"><?= number_format($stats['total_credits'] ?? 0) ?></div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="stat-card">
                            <div class="d-flex align-items-center">
                                <i class="bi bi-percent fs-2 me-3"></i>
                                <div>
                                    <div class="opacity-75">Platform Komisyon</div>
                                    <div class="fs-4 fw-bold"><?= number_format($stats['total_commission'] ?? 0) ?>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h4><i class="bi bi-gift"></i> Hediye Kataloğu</h4>
                    <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addGiftModal">
                        <i class="bi bi-plus-lg"></i> Yeni Hediye Ekle
                    </button>
                </div>

                <!-- Kategori Filtreleri -->
                <div class="mb-4">
                    <div class="btn-group" role="group">
                        <button type="button" class="btn btn-outline-primary active" data-filter="all">Tümü</button>
                        <?php foreach ($categories as $key => $cat): ?>
                            <button type="button" class="btn btn-outline-primary" data-filter="<?= $key ?>">
                                <i class="bi bi-<?= $cat['icon'] ?>"></i> <?= $cat['name'] ?>
                            </button>
                        <?php endforeach; ?>
                    </div>
                </div>

                <!-- Hediye Kartları -->
                <div class="row" id="giftsContainer">
                    <?php foreach ($gifts as $gift): ?>
                        <div class="col-md-2 col-sm-4 col-6 mb-4">
                            <div class="gift-card <?= !$gift['is_active'] ? 'inactive' : '' ?>">
                                <?php if ($gift['icon_path']): ?>
                                    <?php if (str_ends_with($gift['icon_path'] ?? '', '.json')): ?>
                                        <lottie-player src="serve_media.php?path=gifts/<?= $gift['icon_path'] ?>"
                                            background="transparent" speed="1"
                                            style="width: 64px; height: 64px; margin: 0 auto 10px;" loop autoplay></lottie-player>
                                    <?php else: ?>
                                        <img src="serve_media.php?path=gifts/<?= $gift['icon_path'] ?>" class="gift-animation"
                                            alt="<?= htmlspecialchars($gift['name']) ?>">
                                    <?php endif; ?>
                                <?php else: ?>
                                    <div class="gift-emoji">🎁</div>
                                <?php endif; ?>

                                <h6 class="mb-1"><?= htmlspecialchars($gift['name']) ?></h6>
                                <div class="gift-cost mb-2">
                                    <i class="bi bi-coin"></i> <?= number_format($gift['credit_cost']) ?>
                                </div>

                                <div class="small text-muted mb-2">
                                    <?= $gift['sent_count'] ?? 0 ?> gönderim
                                </div>

                                <div class="btn-group btn-group-sm">
                                    <button class="btn btn-outline-primary edit-gift" data-id="<?= $gift['id'] ?>"
                                        data-name="<?= htmlspecialchars($gift['name']) ?>"
                                        data-name-en="<?= htmlspecialchars($gift['name_en'] ?? '') ?>"
                                        data-cost="<?= $gift['credit_cost'] ?>" data-active="<?= $gift['is_active'] ?>">
                                        <i class="bi bi-pencil"></i>
                                    </button>
                                    <a href="gifts.php?delete=<?= $gift['id'] ?>" class="btn btn-outline-danger"
                                        onclick="return confirm('Bu hediyeyi silmek istediğinize emin misiniz?')">
                                        <i class="bi bi-trash"></i>
                                    </a>
                                </div>
                            </div>
                        </div>
                    <?php endforeach; ?>
                </div>
            </main>
        </div>
    </div>

    <!-- Hediye Ekle Modal -->
    <div class="modal fade" id="addGiftModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <form method="POST" enctype="multipart/form-data">
                    <div class="modal-header">
                        <h5 class="modal-title">Yeni Hediye Ekle</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Hediye Adı (TR) *</label>
                                <input type="text" name="name" class="form-control" placeholder="Kalp" required>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Hediye Adı (EN)</label>
                                <input type="text" name="name_en" class="form-control" placeholder="Heart">
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Emoji</label>
                                <input type="text" name="emoji" class="form-control" value="🎁">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Kredi *</label>
                                <input type="number" name="credits_cost" class="form-control" value="10" min="1"
                                    required>
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Kategori</label>
                                <select name="category" class="form-select">
                                    <?php foreach ($categories as $key => $cat): ?>
                                        <option value="<?= $key ?>"><?= $cat['name'] ?></option>
                                    <?php endforeach; ?>
                                </select>
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Animasyon Tipi</label>
                                <select name="animation_type" class="form-select" id="addAnimationType">
                                    <option value="png">PNG/JPG (Statik)</option>
                                    <option value="gif">GIF (Animasyonlu)</option>
                                    <option value="lottie">Lottie JSON</option>
                                </select>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Animasyon Dosyası</label>
                                <input type="file" name="animation_file" class="form-control" id="addAnimationFile">
                                <small class="text-muted" id="addFileHint">PNG, JPG, WEBP</small>
                            </div>
                        </div>
                        <div class="d-flex gap-4">
                            <div class="form-check">
                                <input type="checkbox" name="is_active" class="form-check-input" id="addIsActive"
                                    checked>
                                <label class="form-check-label" for="addIsActive">Aktif</label>
                            </div>
                            <div class="form-check">
                                <input type="checkbox" name="is_animated" class="form-check-input" id="addIsAnimated">
                                <label class="form-check-label" for="addIsAnimated">Animasyonlu</label>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">İptal</button>
                        <button type="submit" name="add_gift" class="btn btn-primary">Ekle</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Hediye Düzenle Modal -->
    <div class="modal fade" id="editGiftModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <form method="POST" enctype="multipart/form-data">
                    <input type="hidden" name="id" id="editId">
                    <div class="modal-header">
                        <h5 class="modal-title">Hediye Düzenle</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Hediye Adı (TR) *</label>
                                <input type="text" name="name" id="editName" class="form-control" required>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Hediye Adı (EN)</label>
                                <input type="text" name="name_en" id="editNameEn" class="form-control">
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Emoji</label>
                                <input type="text" name="emoji" id="editEmoji" class="form-control">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Kredi *</label>
                                <input type="number" name="credits_cost" id="editCost" class="form-control" min="1"
                                    required>
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Kategori</label>
                                <select name="category" id="editCategory" class="form-select">
                                    <?php foreach ($categories as $key => $cat): ?>
                                        <option value="<?= $key ?>"><?= $cat['name'] ?></option>
                                    <?php endforeach; ?>
                                </select>
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Animasyon Tipi</label>
                                <select name="animation_type" id="editAnimationType" class="form-select">
                                    <option value="png">PNG/JPG (Statik)</option>
                                    <option value="gif">GIF (Animasyonlu)</option>
                                    <option value="lottie">Lottie JSON</option>
                                </select>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Yeni Animasyon Dosyası</label>
                                <input type="file" name="animation_file" class="form-control">
                                <small class="text-muted">Boş bırakırsanız mevcut dosya korunur</small>
                            </div>
                        </div>
                        <div class="d-flex gap-4">
                            <div class="form-check">
                                <input type="checkbox" name="is_active" class="form-check-input" id="editIsActive">
                                <label class="form-check-label" for="editIsActive">Aktif</label>
                            </div>
                            <div class="form-check">
                                <input type="checkbox" name="is_animated" class="form-check-input" id="editIsAnimated">
                                <label class="form-check-label" for="editIsAnimated">Animasyonlu</label>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">İptal</button>
                        <button type="submit" name="update_gift" class="btn btn-primary">Güncelle</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Lottie Player -->
    <script src="https://unpkg.com/@lottiefiles/lottie-player@latest/dist/lottie-player.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Kategori filtreleme
        document.querySelectorAll('[data-filter]').forEach(btn => {
            btn.addEventListener('click', function () {
                document.querySelectorAll('[data-filter]').forEach(b => b.classList.remove('active'));
                this.classList.add('active');

                const filter = this.dataset.filter;
                document.querySelectorAll('#giftsContainer > div').forEach(card => {
                    if (filter === 'all' || card.dataset.category === filter) {
                        card.style.display = '';
                    } else {
                        card.style.display = 'none';
                    }
                });
            });
        });

        // Dosya tipi ipucu
        document.getElementById('addAnimationType').addEventListener('change', function () {
            const hints = {
                'png': 'PNG, JPG, WEBP',
                'gif': 'GIF',
                'lottie': 'JSON (Lottie)'
            };
            document.getElementById('addFileHint').textContent = hints[this.value];
        });

        // Düzenleme
        document.querySelectorAll('.edit-gift').forEach(btn => {
            btn.addEventListener('click', function () {
                document.getElementById('editId').value = this.dataset.id;
                document.getElementById('editName').value = this.dataset.name;
                document.getElementById('editNameEn').value = this.dataset.nameEn;
                document.getElementById('editEmoji').value = this.dataset.emoji;
                document.getElementById('editCost').value = this.dataset.cost;
                document.getElementById('editCategory').value = this.dataset.category;
                document.getElementById('editAnimationType').value = this.dataset.type;
                document.getElementById('editIsActive').checked = this.dataset.active == '1';
                document.getElementById('editIsAnimated').checked = this.dataset.animated == '1';

                new bootstrap.Modal(document.getElementById('editGiftModal')).show();
            });
        });
    </script>
</body>

</html>