<?php
/**
 * DatingTP - Admin Kredi Paketleri Yönetimi
 * Superadmin tarafından market'te satılacak kredi paketlerini yönetme
 */
require_once 'auth_check.php';

// Superadmin kontrolü
if ($_SESSION['admin_type'] !== 'superadmin') {
    header('Location: dashboard.php?error=unauthorized');
    exit;
}

// Paket ekle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_package'])) {
    $name = trim($_POST['name']);
    $nameEn = trim($_POST['name_en']) ?: $name;
    $credits = (int) $_POST['credits'];
    $price = (float) $_POST['price'];
    $currency = $_POST['currency'] ?? 'TRY';
    $isActive = isset($_POST['is_active']) ? 1 : 0;
    $isPopular = isset($_POST['is_popular']) ? 1 : 0;
    $discountPercent = (int) ($_POST['discount_percent'] ?? 0);
    $badgeText = trim($_POST['badge_text']) ?: null;
    $badgeColor = trim($_POST['badge_color']) ?: null;
    $androidSku = trim($_POST['android_sku']) ?: null;
    $iosSku = trim($_POST['ios_sku']) ?: null;

    $maxSort = $db->query("SELECT MAX(sort_order) as max FROM credit_packages")->fetch()['max'] ?? 0;

    $db->query("
        INSERT INTO credit_packages 
        (name, name_en, credits, price, currency, is_active, is_popular, discount_percent, sort_order, badge_text, badge_color, android_sku, ios_sku)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ", [$name, $nameEn, $credits, $price, $currency, $isActive, $isPopular, $discountPercent, $maxSort + 1, $badgeText, $badgeColor, $androidSku, $iosSku]);

    header("Location: credit_packages.php?success=added");
    exit;
}

// Paket güncelle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_package'])) {
    $id = (int) $_POST['id'];
    $name = trim($_POST['name']);
    $nameEn = trim($_POST['name_en']) ?: $name;
    $credits = (int) $_POST['credits'];
    $price = (float) $_POST['price'];
    $currency = $_POST['currency'] ?? 'TRY';
    $isActive = isset($_POST['is_active']) ? 1 : 0;
    $isPopular = isset($_POST['is_popular']) ? 1 : 0;
    $discountPercent = (int) ($_POST['discount_percent'] ?? 0);
    $badgeText = trim($_POST['badge_text']) ?: null;
    $badgeColor = trim($_POST['badge_color']) ?: null;
    $androidSku = trim($_POST['android_sku']) ?: null;
    $iosSku = trim($_POST['ios_sku']) ?: null;

    $db->query("
        UPDATE credit_packages SET 
            name = ?, name_en = ?, credits = ?, price = ?, currency = ?,
            is_active = ?, is_popular = ?, discount_percent = ?,
            badge_text = ?, badge_color = ?, android_sku = ?, ios_sku = ?
        WHERE id = ?
    ", [$name, $nameEn, $credits, $price, $currency, $isActive, $isPopular, $discountPercent, $badgeText, $badgeColor, $androidSku, $iosSku, $id]);

    header("Location: credit_packages.php?success=updated");
    exit;
}

// Paket sil
if (isset($_GET['delete'])) {
    $id = (int) $_GET['delete'];

    // Satın alma var mı?
    $purchaseCount = $db->query("SELECT COUNT(*) as c FROM purchases WHERE package_id = ?", [$id])->fetch()['c'];

    if ($purchaseCount > 0) {
        // Soft delete (pasife al)
        $db->query("UPDATE credit_packages SET is_active = 0 WHERE id = ?", [$id]);
        header("Location: credit_packages.php?success=deactivated");
    } else {
        $db->query("DELETE FROM credit_packages WHERE id = ?", [$id]);
        header("Location: credit_packages.php?success=deleted");
    }
    exit;
}

// Sıralama güncelle (AJAX için)
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['reorder'])) {
    $orders = json_decode($_POST['orders'], true);
    if (is_array($orders)) {
        foreach ($orders as $item) {
            $db->query("UPDATE credit_packages SET sort_order = ? WHERE id = ?", [
                (int) $item['order'],
                (int) $item['id']
            ]);
        }
    }
    echo json_encode(['success' => true]);
    exit;
}

// Paketleri getir
$packages = $db->query("
    SELECT cp.*,
           (SELECT COUNT(*) FROM purchases WHERE package_id = cp.id) as purchase_count,
           (SELECT SUM(credits_purchased) FROM purchases WHERE package_id = cp.id AND status = 'completed') as total_sold
    FROM credit_packages cp
    ORDER BY cp.sort_order ASC
")->fetchAll();

// Toplam satış istatistikleri
$stats = $db->query("
    SELECT 
        COUNT(*) as total_purchases,
        SUM(credits_purchased) as total_credits,
        SUM(amount_paid) as total_revenue
    FROM purchases 
    WHERE status = 'completed'
")->fetch();
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kredi Paketleri - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <style>
        .package-card {
            border: 2px solid #e9ecef;
            border-radius: 12px;
            padding: 20px;
            height: 100%;
            transition: all 0.3s ease;
            position: relative;
        }

        .package-card:hover {
            box-shadow: 0 5px 20px rgba(0, 0, 0, 0.1);
            transform: translateY(-2px);
        }

        .package-card.popular {
            border-color: #667eea;
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.05) 0%, rgba(118, 75, 162, 0.05) 100%);
        }

        .package-badge {
            position: absolute;
            top: -10px;
            right: 15px;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            color: white;
        }

        .credits-display {
            font-size: 2rem;
            font-weight: 700;
            color: #667eea;
        }

        .price-display {
            font-size: 1.25rem;
            font-weight: 600;
        }

        .stat-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 12px;
            padding: 20px;
        }

        .drag-handle {
            cursor: move;
            color: #ccc;
        }

        .drag-handle:hover {
            color: #667eea;
        }
    </style>
</head>

<body>
    <?php include 'includes/navbar.php'; ?>

    <div class="container-fluid">
        <div class="row">
            <?php include 'includes/sidebar.php'; ?>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 py-4">
                <?php if (isset($_GET['success'])): ?>
                    <div class="alert alert-success alert-dismissible fade show">
                        <?php
                        switch ($_GET['success']) {
                            case 'added':
                                echo 'Paket başarıyla eklendi.';
                                break;
                            case 'updated':
                                echo 'Paket başarıyla güncellendi.';
                                break;
                            case 'deleted':
                                echo 'Paket silindi.';
                                break;
                            case 'deactivated':
                                echo 'Paket pasife alındı (satın alma geçmişi mevcut).';
                                break;
                        }
                        ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <!-- İstatistikler -->
                <div class="row mb-4">
                    <div class="col-md-4">
                        <div class="stat-card">
                            <div class="d-flex align-items-center">
                                <i class="bi bi-bag-check fs-2 me-3"></i>
                                <div>
                                    <div class="opacity-75">Toplam Satın Alma</div>
                                    <div class="fs-4 fw-bold"><?= number_format($stats['total_purchases'] ?? 0) ?></div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="stat-card">
                            <div class="d-flex align-items-center">
                                <i class="bi bi-coin fs-2 me-3"></i>
                                <div>
                                    <div class="opacity-75">Satılan Kredi</div>
                                    <div class="fs-4 fw-bold"><?= number_format($stats['total_credits'] ?? 0) ?></div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="stat-card">
                            <div class="d-flex align-items-center">
                                <i class="bi bi-currency-dollar fs-2 me-3"></i>
                                <div>
                                    <div class="opacity-75">Toplam Gelir</div>
                                    <div class="fs-4 fw-bold"><?= number_format($stats['total_revenue'] ?? 0, 2) ?> TRY
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h4><i class="bi bi-credit-card"></i> Kredi Paketleri</h4>
                    <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addPackageModal">
                        <i class="bi bi-plus-lg"></i> Yeni Paket Ekle
                    </button>
                </div>

                <!-- Paket Kartları -->
                <div class="row" id="packagesContainer">
                    <?php foreach ($packages as $pkg): ?>
                        <div class="col-md-4 mb-4" data-id="<?= $pkg['id'] ?>">
                            <div
                                class="package-card <?= $pkg['is_popular'] ? 'popular' : '' ?> <?= !$pkg['is_active'] ? 'opacity-50' : '' ?>">
                                <?php if ($pkg['badge_text']): ?>
                                    <span class="package-badge"
                                        style="background-color: <?= $pkg['badge_color'] ?: '#667eea' ?>">
                                        <?= htmlspecialchars($pkg['badge_text']) ?>
                                    </span>
                                <?php endif; ?>

                                <div class="d-flex justify-content-between align-items-start mb-3">
                                    <div>
                                        <h5 class="mb-1"><?= htmlspecialchars($pkg['name']) ?></h5>
                                        <small class="text-muted"><?= htmlspecialchars($pkg['name_en']) ?></small>
                                    </div>
                                    <i class="bi bi-grip-vertical drag-handle fs-4"></i>
                                </div>

                                <div class="credits-display mb-2">
                                    <i class="bi bi-coin"></i> <?= number_format($pkg['credits']) ?>
                                </div>

                                <div class="price-display mb-3">
                                    <?= number_format($pkg['price'], 2) ?>     <?= $pkg['currency'] ?>
                                    <?php if ($pkg['discount_percent'] > 0): ?>
                                        <span class="badge bg-danger ms-2">-%<?= $pkg['discount_percent'] ?></span>
                                    <?php endif; ?>
                                </div>

                                <div class="d-flex gap-2 mb-3">
                                    <?php if ($pkg['is_active']): ?>
                                        <span class="badge bg-success">Aktif</span>
                                    <?php else: ?>
                                        <span class="badge bg-secondary">Pasif</span>
                                    <?php endif; ?>
                                    <?php if ($pkg['is_popular']): ?>
                                        <span class="badge bg-primary">Popüler</span>
                                    <?php endif; ?>
                                </div>

                                <div class="small text-muted mb-3">
                                    <i class="bi bi-bag"></i> <?= $pkg['purchase_count'] ?? 0 ?> satış
                                    · <i class="bi bi-coin"></i> <?= number_format($pkg['total_sold'] ?? 0) ?> kredi
                                </div>

                                <div class="d-flex gap-2">
                                    <button class="btn btn-sm btn-outline-primary flex-grow-1 edit-package"
                                        data-id="<?= $pkg['id'] ?>" data-name="<?= htmlspecialchars($pkg['name']) ?>"
                                        data-name-en="<?= htmlspecialchars($pkg['name_en'] ?? '') ?>"
                                        data-credits="<?= $pkg['credits'] ?>" data-price="<?= $pkg['price'] ?>"
                                        data-currency="<?= $pkg['currency'] ?>" data-active="<?= $pkg['is_active'] ?>"
                                        data-popular="<?= $pkg['is_popular'] ?>"
                                        data-discount="<?= $pkg['discount_percent'] ?>"
                                        data-badge-text="<?= htmlspecialchars($pkg['badge_text'] ?? '') ?>"
                                        data-badge-color="<?= $pkg['badge_color'] ?? '' ?>"
                                        data-android-sku="<?= htmlspecialchars($pkg['android_sku'] ?? '') ?>"
                                        data-ios-sku="<?= htmlspecialchars($pkg['ios_sku'] ?? '') ?>">
                                        <i class="bi bi-pencil"></i> Düzenle
                                    </button>
                                    <a href="credit_packages.php?delete=<?= $pkg['id'] ?>"
                                        class="btn btn-sm btn-outline-danger"
                                        onclick="return confirm('Bu paketi silmek istediğinize emin misiniz?')">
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

    <!-- Paket Ekle Modal -->
    <div class="modal fade" id="addPackageModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <form method="POST">
                    <div class="modal-header">
                        <h5 class="modal-title">Yeni Kredi Paketi</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Paket Adı (TR) *</label>
                                <input type="text" name="name" class="form-control" placeholder="Ekonomik" required>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Paket Adı (EN)</label>
                                <input type="text" name="name_en" class="form-control" placeholder="Economy">
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Kredi Miktarı *</label>
                                <input type="number" name="credits" class="form-control" placeholder="100" min="1"
                                    required>
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Fiyat *</label>
                                <input type="number" name="price" class="form-control" placeholder="9.99" step="0.01"
                                    min="0" required>
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Para Birimi</label>
                                <select name="currency" class="form-select">
                                    <option value="TRY">TRY</option>
                                    <option value="USD">USD</option>
                                    <option value="EUR">EUR</option>
                                </select>
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label class="form-label">İndirim (%)</label>
                                <input type="number" name="discount_percent" class="form-control" value="0" min="0"
                                    max="100">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Rozet Metni</label>
                                <input type="text" name="badge_text" class="form-control" placeholder="En Popüler">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Rozet Rengi</label>
                                <input type="color" name="badge_color" class="form-control form-control-color"
                                    value="#667eea">
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Android SKU</label>
                                <input type="text" name="android_sku" class="form-control" placeholder="credits_100">
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">iOS SKU</label>
                                <input type="text" name="ios_sku" class="form-control" placeholder="credits_100">
                            </div>
                        </div>
                        <div class="d-flex gap-4">
                            <div class="form-check">
                                <input type="checkbox" name="is_active" class="form-check-input" id="addIsActive"
                                    checked>
                                <label class="form-check-label" for="addIsActive">Aktif</label>
                            </div>
                            <div class="form-check">
                                <input type="checkbox" name="is_popular" class="form-check-input" id="addIsPopular">
                                <label class="form-check-label" for="addIsPopular">Popüler Olarak İşaretle</label>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">İptal</button>
                        <button type="submit" name="add_package" class="btn btn-primary">Ekle</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Paket Düzenle Modal -->
    <div class="modal fade" id="editPackageModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <form method="POST">
                    <input type="hidden" name="id" id="editId">
                    <div class="modal-header">
                        <h5 class="modal-title">Paket Düzenle</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Paket Adı (TR) *</label>
                                <input type="text" name="name" id="editName" class="form-control" required>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Paket Adı (EN)</label>
                                <input type="text" name="name_en" id="editNameEn" class="form-control">
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Kredi Miktarı *</label>
                                <input type="number" name="credits" id="editCredits" class="form-control" min="1"
                                    required>
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Fiyat *</label>
                                <input type="number" name="price" id="editPrice" class="form-control" step="0.01"
                                    min="0" required>
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Para Birimi</label>
                                <select name="currency" id="editCurrency" class="form-select">
                                    <option value="TRY">TRY</option>
                                    <option value="USD">USD</option>
                                    <option value="EUR">EUR</option>
                                </select>
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label class="form-label">İndirim (%)</label>
                                <input type="number" name="discount_percent" id="editDiscount" class="form-control"
                                    min="0" max="100">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Rozet Metni</label>
                                <input type="text" name="badge_text" id="editBadgeText" class="form-control">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Rozet Rengi</label>
                                <input type="color" name="badge_color" id="editBadgeColor"
                                    class="form-control form-control-color">
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Android SKU</label>
                                <input type="text" name="android_sku" id="editAndroidSku" class="form-control">
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">iOS SKU</label>
                                <input type="text" name="ios_sku" id="editIosSku" class="form-control">
                            </div>
                        </div>
                        <div class="d-flex gap-4">
                            <div class="form-check">
                                <input type="checkbox" name="is_active" class="form-check-input" id="editIsActive">
                                <label class="form-check-label" for="editIsActive">Aktif</label>
                            </div>
                            <div class="form-check">
                                <input type="checkbox" name="is_popular" class="form-check-input" id="editIsPopular">
                                <label class="form-check-label" for="editIsPopular">Popüler Olarak İşaretle</label>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">İptal</button>
                        <button type="submit" name="update_package" class="btn btn-primary">Güncelle</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Düzenleme
        document.querySelectorAll('.edit-package').forEach(btn => {
            btn.addEventListener('click', function () {
                document.getElementById('editId').value = this.dataset.id;
                document.getElementById('editName').value = this.dataset.name;
                document.getElementById('editNameEn').value = this.dataset.nameEn;
                document.getElementById('editCredits').value = this.dataset.credits;
                document.getElementById('editPrice').value = this.dataset.price;
                document.getElementById('editCurrency').value = this.dataset.currency;
                document.getElementById('editDiscount').value = this.dataset.discount;
                document.getElementById('editBadgeText').value = this.dataset.badgeText;
                document.getElementById('editBadgeColor').value = this.dataset.badgeColor || '#667eea';
                document.getElementById('editAndroidSku').value = this.dataset.androidSku;
                document.getElementById('editIosSku').value = this.dataset.iosSku;
                document.getElementById('editIsActive').checked = this.dataset.active == '1';
                document.getElementById('editIsPopular').checked = this.dataset.popular == '1';

                new bootstrap.Modal(document.getElementById('editPackageModal')).show();
            });
        });
    </script>
</body>

</html>