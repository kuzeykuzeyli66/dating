<?php
/**
 * DatingTP - Kredi İşlemleri Geçmişi
 * Müşteri kredi harcamaları ve satın almaları
 */
require_once 'auth_check.php';

// Filtreler
$filterType = $_GET['type'] ?? '';
$filterUser = $_GET['user_id'] ?? '';
$filterDateFrom = $_GET['date_from'] ?? date('Y-m-d', strtotime('-30 days'));
$filterDateTo = $_GET['date_to'] ?? date('Y-m-d');

// Sorgu oluştur
$where = "WHERE ct.created_at BETWEEN ? AND ?";
$params = [$filterDateFrom . ' 00:00:00', $filterDateTo . ' 23:59:59'];

if ($filterType) {
    $where .= " AND ct.type = ?";
    $params[] = $filterType;
}

if ($filterUser) {
    $where .= " AND ct.user_id = ?";
    $params[] = $filterUser;
}

// Kredi işlemleri
$transactions = $db->query("
    SELECT ct.*, u.nickname, u.email, u.type as user_type
    FROM credit_transactions ct
    JOIN users u ON u.id = ct.user_id
    $where
    ORDER BY ct.created_at DESC
    LIMIT 500
", $params)->fetchAll();

// İstatistikler
$stats = $db->query("
    SELECT 
        SUM(CASE WHEN amount > 0 THEN amount ELSE 0 END) as total_earned,
        SUM(CASE WHEN amount < 0 THEN ABS(amount) ELSE 0 END) as total_spent,
        COUNT(CASE WHEN type = 'purchase' THEN 1 END) as purchase_count,
        COUNT(CASE WHEN type = 'spend' THEN 1 END) as spend_count,
        COUNT(CASE WHEN type = 'bonus' THEN 1 END) as bonus_count
    FROM credit_transactions ct
    $where
", $params)->fetch();

// Günlük kredi hareketi
$dailyStats = $db->query("
    SELECT 
        DATE(ct.created_at) as day,
        SUM(CASE WHEN amount > 0 THEN amount ELSE 0 END) as earned,
        SUM(CASE WHEN amount < 0 THEN ABS(amount) ELSE 0 END) as spent
    FROM credit_transactions ct
    $where
    GROUP BY DATE(ct.created_at)
    ORDER BY day DESC
    LIMIT 30
", $params)->fetchAll();
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Krediler - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
</head>

<body>
    <?php include 'includes/navbar.php'; ?>

    <div class="container-fluid">
        <div class="row">
            <?php include 'includes/sidebar.php'; ?>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 py-4">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h1 class="h2"><i class="bi bi-coin me-2"></i>Kredi İşlemleri</h1>
                </div>

                <!-- İstatistik Kartları -->
                <div class="row g-4 mb-4">
                    <div class="col-md-3">
                        <div class="card bg-success text-white">
                            <div class="card-body">
                                <h6>Toplam Kazanılan</h6>
                                <h3><?= number_format($stats['total_earned'] ?? 0) ?></h3>
                                <small>Kredi</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card bg-danger text-white">
                            <div class="card-body">
                                <h6>Toplam Harcanan</h6>
                                <h3><?= number_format($stats['total_spent'] ?? 0) ?></h3>
                                <small>Kredi</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card bg-primary text-white">
                            <div class="card-body">
                                <h6>Satın Alma</h6>
                                <h3><?= number_format($stats['purchase_count'] ?? 0) ?></h3>
                                <small>İşlem</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card bg-info text-white">
                            <div class="card-body">
                                <h6>Bonus</h6>
                                <h3><?= number_format($stats['bonus_count'] ?? 0) ?></h3>
                                <small>İşlem</small>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Filtreler -->
                <div class="card mb-4">
                    <div class="card-body">
                        <form method="GET" class="row g-3">
                            <div class="col-md-2">
                                <label class="form-label">Tür</label>
                                <select name="type" class="form-select">
                                    <option value="">Tümü</option>
                                    <option value="earn" <?= $filterType === 'earn' ? 'selected' : '' ?>>Kazanç</option>
                                    <option value="spend" <?= $filterType === 'spend' ? 'selected' : '' ?>>Harcama</option>
                                    <option value="purchase" <?= $filterType === 'purchase' ? 'selected' : '' ?>>Satın Alma
                                    </option>
                                    <option value="bonus" <?= $filterType === 'bonus' ? 'selected' : '' ?>>Bonus</option>
                                    <option value="refund" <?= $filterType === 'refund' ? 'selected' : '' ?>>İade</option>
                                    <option value="admin_add" <?= $filterType === 'admin_add' ? 'selected' : '' ?>>Admin
                                        Ekleme</option>
                                </select>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Kullanıcı ID</label>
                                <input type="number" name="user_id" class="form-control" value="<?= $filterUser ?>"
                                    placeholder="User ID">
                            </div>
                            <div class="col-md-2">
                                <label class="form-label">Başlangıç</label>
                                <input type="date" name="date_from" class="form-control" value="<?= $filterDateFrom ?>">
                            </div>
                            <div class="col-md-2">
                                <label class="form-label">Bitiş</label>
                                <input type="date" name="date_to" class="form-control" value="<?= $filterDateTo ?>">
                            </div>
                            <div class="col-md-3 d-flex align-items-end">
                                <button type="submit" class="btn btn-primary me-2">
                                    <i class="bi bi-search"></i> Filtrele
                                </button>
                                <a href="credits.php" class="btn btn-secondary">Temizle</a>
                            </div>
                        </form>
                    </div>
                </div>

                <!-- İşlem Tablosu -->
                <div class="card">
                    <div class="card-header">
                        <i class="bi bi-list me-2"></i>İşlem Geçmişi (Son 500)
                    </div>
                    <div class="card-body">
                        <div class="table-responsive">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th>ID</th>
                                        <th>Kullanıcı</th>
                                        <th>Tür</th>
                                        <th>Tutar</th>
                                        <th>Bakiye</th>
                                        <th>Eylem</th>
                                        <th>Açıklama</th>
                                        <th>Tarih</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <?php foreach ($transactions as $tx): ?>
                                        <tr>
                                            <td><?= $tx['id'] ?></td>
                                            <td>
                                                <small>
                                                    <?= htmlspecialchars($tx['nickname']) ?>
                                                    <span class="badge bg-secondary"><?= $tx['user_type'] ?></span>
                                                </small>
                                            </td>
                                            <td>
                                                <?php
                                                $badge = match ($tx['type']) {
                                                    'earn' => 'success',
                                                    'spend' => 'danger',
                                                    'purchase' => 'primary',
                                                    'bonus' => 'info',
                                                    'refund' => 'warning',
                                                    'admin_add' => 'dark',
                                                    'admin_remove' => 'secondary',
                                                    default => 'light'
                                                };
                                                ?>
                                                <span class="badge bg-<?= $badge ?>"><?= $tx['type'] ?></span>
                                            </td>
                                            <td class="<?= $tx['amount'] >= 0 ? 'text-success' : 'text-danger' ?>">
                                                <?= $tx['amount'] >= 0 ? '+' : '' ?>    <?= $tx['amount'] ?>
                                            </td>
                                            <td><?= number_format($tx['balance_after']) ?></td>
                                            <td><small><?= $tx['action'] ?></small></td>
                                            <td><small><?= htmlspecialchars($tx['action_description'] ?? '-') ?></small>
                                            </td>
                                            <td><small><?= date('d.m.Y H:i', strtotime($tx['created_at'])) ?></small></td>
                                        </tr>
                                    <?php endforeach; ?>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>

</html>