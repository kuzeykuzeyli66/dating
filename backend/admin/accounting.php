<?php
/**
 * DatingTP - Muhasebe (Superadmin)
 * Detaylı gelir/gider raporları, paket satışları, kullanıcı harcamaları
 */
require_once 'auth_check.php';

// Sadece superadmin erişebilir
if ($_SESSION['admin_type'] !== 'superadmin') {
    header('Location: dashboard.php');
    exit;
}

// Tarih filtreleri
$period = $_GET['period'] ?? 'month';
$startDate = $_GET['start_date'] ?? null;
$endDate = $_GET['end_date'] ?? null;

// Dönem hesaplama
switch ($period) {
    case 'today':
        $dateCondition = "DATE(created_at) = CURDATE()";
        $periodLabel = "Bugün";
        break;
    case 'week':
        $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)";
        $periodLabel = "Son 7 Gün";
        break;
    case 'month':
        $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)";
        $periodLabel = "Son 30 Gün";
        break;
    case 'year':
        $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)";
        $periodLabel = "Son 1 Yıl";
        break;
    case 'custom':
        if ($startDate && $endDate) {
            $dateCondition = "DATE(created_at) BETWEEN '$startDate' AND '$endDate'";
            $periodLabel = "$startDate - $endDate";
        } else {
            $dateCondition = "1=1";
            $periodLabel = "Tüm Zamanlar";
        }
        break;
    default:
        $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)";
        $periodLabel = "Son 30 Gün";
}

// =============================================
// ÖZET İSTATİSTİKLER
// =============================================

// Toplam gelir (paket satışları) - purchases tablosundan
$totalRevenue = $db->query("
    SELECT COALESCE(SUM(amount_paid), 0) as total
    FROM purchases
    WHERE status = 'completed' AND $dateCondition
")->fetch()['total'];

// Toplam kredi satışı
$totalCreditsSold = $db->query("
    SELECT COALESCE(SUM(amount), 0) as total
    FROM credit_transactions
    WHERE type = 'purchase' AND $dateCondition
")->fetch()['total'];

// Toplam harcanan kredi
$totalCreditsSpent = $db->query("
    SELECT COALESCE(SUM(ABS(amount)), 0) as total
    FROM credit_transactions
    WHERE amount < 0 AND $dateCondition
")->fetch()['total'];

// Toplam kullanıcı sayısı
$totalUsers = $db->query("
    SELECT COUNT(*) as total FROM users WHERE type = 'customer'
")->fetch()['total'];

// Aktif kullanıcılar (bu dönem işlem yapan)
$activeUsers = $db->query("
    SELECT COUNT(DISTINCT user_id) as total
    FROM credit_transactions
    WHERE $dateCondition
")->fetch()['total'];

// =============================================
// PAKET SATIŞ DETAYLARI
// =============================================
$packageSalesCondition = str_replace('created_at', 'p.created_at', $dateCondition);
$packageSales = $db->query("
    SELECT 
        cp.name as package_name,
        cp.credits,
        cp.price,
        COUNT(*) as sale_count,
        SUM(p.amount_paid) as total_revenue,
        SUM(p.credits_purchased) as total_credits
    FROM purchases p
    JOIN credit_packages cp ON cp.id = p.package_id
    WHERE p.status = 'completed' AND $packageSalesCondition
    GROUP BY cp.id
    ORDER BY sale_count DESC
")->fetchAll();

// =============================================
// İŞLEM TİPİ BAZINDA HARCAMALAR
// =============================================
$spendingCondition = str_replace('created_at', 'ct.created_at', $dateCondition);
$spendingByType = $db->query("
    SELECT 
        ct.action as action_type,
        CASE ct.action
            WHEN 'send_message' THEN 'Mesaj'
            WHEN 'view_photo' THEN 'Fotoğraf Görüntüleme'
            WHEN 'view_story' THEN 'Hikaye Görüntüleme'
            WHEN 'video_call' THEN 'Görüntülü Arama'
            WHEN 'audio_call' THEN 'Sesli Arama'
            WHEN 'send_gift' THEN 'Hediye'
            WHEN 'like' THEN 'Beğeni'
            WHEN 'superlike' THEN 'Süper Beğeni'
            ELSE ct.action
        END as type_label,
        COUNT(*) as transaction_count,
        SUM(ABS(ct.amount)) as total_credits
    FROM credit_transactions ct
    WHERE ct.amount < 0 AND $spendingCondition
    GROUP BY ct.action
    ORDER BY total_credits DESC
")->fetchAll();

// =============================================
// ADMİN BAZINDA HARCATMA (Performans)
// =============================================
$adminStats = $db->query("
    SELECT 
        u.id as admin_id,
        u.nickname as admin_name,
        u.email as admin_email,
        (SELECT COUNT(DISTINCT receiver_id) FROM messages WHERE sent_by_admin_id = u.id) as unique_customers,
        (SELECT COUNT(*) FROM messages WHERE sent_by_admin_id = u.id) as total_actions,
        (SELECT COALESCE(SUM(credits_earned), 0) FROM messages WHERE sent_by_admin_id = u.id) as total_credits_spent,
        COALESCE(
            (SELECT SUM(credits_withdrawn) FROM withdrawal_requests 
             WHERE admin_id = u.id AND status = 'completed'), 0
        ) as total_withdrawn
    FROM users u
    WHERE u.type = 'admin'
    ORDER BY total_credits_spent DESC
")->fetchAll();

// =============================================
// EN ÇOK HARCAYAN MÜŞTERİLER
// =============================================
$topSpendersCondition = str_replace('created_at', 'ct.created_at', $dateCondition);
$topSpenders = $db->query("
    SELECT 
        u.id,
        u.nickname,
        u.email,
        u.credits as current_balance,
        COALESCE(SUM(CASE WHEN ct.amount > 0 THEN ct.amount ELSE 0 END), 0) as total_purchased,
        COALESCE(SUM(CASE WHEN ct.amount < 0 THEN ABS(ct.amount) ELSE 0 END), 0) as total_spent,
        COUNT(ct.id) as transaction_count
    FROM users u
    LEFT JOIN credit_transactions ct ON ct.user_id = u.id AND $topSpendersCondition
    WHERE u.type = 'customer'
    GROUP BY u.id
    HAVING total_spent > 0
    ORDER BY total_spent DESC
    LIMIT 50
")->fetchAll();

// =============================================
// GÜNLÜK GELİR GRAFİĞİ (Son 30 gün)
// =============================================
$dailyRevenue = $db->query("
    SELECT 
        DATE(ct.created_at) as date,
        COALESCE(SUM(cp.price), 0) as revenue,
        COUNT(*) as sales
    FROM credit_transactions ct
    JOIN credit_packages cp ON cp.id = ct.package_id
    WHERE ct.type = 'purchase' 
    AND ct.created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
    GROUP BY DATE(ct.created_at)
    ORDER BY date ASC
")->fetchAll();

// =============================================
// ÇEKİM TALEPLERİ ÖZET
// =============================================
$withdrawalStats = $db->query("
    SELECT 
        COUNT(CASE WHEN status = 'pending' THEN 1 END) as pending,
        COUNT(CASE WHEN status = 'approved' THEN 1 END) as approved,
        COUNT(CASE WHEN status = 'completed' THEN 1 END) as paid,
        COUNT(CASE WHEN status = 'rejected' THEN 1 END) as rejected,
        SUM(CASE WHEN status = 'completed' THEN credits_withdrawn ELSE 0 END) as total_paid_credits
    FROM withdrawal_requests
")->fetch();
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Muhasebe - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        .stat-card {
            border-radius: 12px;
            border: none;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }

        .stat-card .stat-value {
            font-size: 2rem;
            font-weight: 700;
        }

        .stat-card .stat-label {
            color: #6c757d;
            font-size: 0.875rem;
        }

        .revenue-card {
            background: linear-gradient(135deg, #28a745, #20c997);
            color: white;
        }

        .credits-card {
            background: linear-gradient(135deg, #007bff, #6610f2);
            color: white;
        }

        .users-card {
            background: linear-gradient(135deg, #fd7e14, #dc3545);
            color: white;
        }

        .spending-card {
            background: linear-gradient(135deg, #6c757d, #495057);
            color: white;
        }
    </style>
</head>

<body>
    <?php include 'includes/navbar.php'; ?>

    <div class="container-fluid">
        <div class="row">
            <?php include 'includes/sidebar.php'; ?>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 py-4">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h1 class="h2"><i class="bi bi-graph-up me-2"></i>Muhasebe</h1>

                    <!-- Dönem Filtresi -->
                    <form class="d-flex gap-2" method="GET">
                        <select name="period" class="form-select" onchange="this.form.submit()">
                            <option value="today" <?= $period === 'today' ? 'selected' : '' ?>>Bugün</option>
                            <option value="week" <?= $period === 'week' ? 'selected' : '' ?>>Son 7 Gün</option>
                            <option value="month" <?= $period === 'month' ? 'selected' : '' ?>>Son 30 Gün</option>
                            <option value="year" <?= $period === 'year' ? 'selected' : '' ?>>Son 1 Yıl</option>
                            <option value="custom" <?= $period === 'custom' ? 'selected' : '' ?>>Özel</option>
                        </select>
                        <?php if ($period === 'custom'): ?>
                            <input type="date" name="start_date" class="form-control" value="<?= $startDate ?>">
                            <input type="date" name="end_date" class="form-control" value="<?= $endDate ?>">
                            <button type="submit" class="btn btn-primary">Filtrele</button>
                        <?php endif; ?>
                    </form>
                </div>

                <p class="text-muted mb-4">Dönem: <strong><?= $periodLabel ?></strong></p>

                <!-- Özet Kartlar -->
                <div class="row mb-4">
                    <div class="col-md-3">
                        <div class="card stat-card revenue-card">
                            <div class="card-body">
                                <div class="stat-value">₺<?= number_format($totalRevenue, 2, ',', '.') ?></div>
                                <div class="stat-label">Toplam Gelir</div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card stat-card credits-card">
                            <div class="card-body">
                                <div class="stat-value"><?= number_format($totalCreditsSold) ?></div>
                                <div class="stat-label">Satılan Kredi</div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card stat-card spending-card">
                            <div class="card-body">
                                <div class="stat-value"><?= number_format($totalCreditsSpent) ?></div>
                                <div class="stat-label">Harcanan Kredi</div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card stat-card users-card">
                            <div class="card-body">
                                <div class="stat-value"><?= number_format($activeUsers) ?></div>
                                <div class="stat-label">Aktif Kullanıcı</div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="row">
                    <!-- Gelir Grafiği -->
                    <div class="col-md-8">
                        <div class="card mb-4">
                            <div class="card-header">
                                <i class="bi bi-bar-chart me-2"></i>Günlük Gelir (Son 30 Gün)
                            </div>
                            <div class="card-body">
                                <canvas id="revenueChart" height="100"></canvas>
                            </div>
                        </div>
                    </div>

                    <!-- Çekim Talepleri Özet -->
                    <div class="col-md-4">
                        <div class="card mb-4">
                            <div class="card-header bg-warning text-dark">
                                <i class="bi bi-wallet2 me-2"></i>Çekim Talepleri
                            </div>
                            <div class="card-body">
                                <div class="d-flex justify-content-between mb-2">
                                    <span>Bekleyen:</span>
                                    <span class="badge bg-warning text-dark"><?= $withdrawalStats['pending'] ?></span>
                                </div>
                                <div class="d-flex justify-content-between mb-2">
                                    <span>Onaylanan:</span>
                                    <span class="badge bg-success"><?= $withdrawalStats['approved'] ?></span>
                                </div>
                                <div class="d-flex justify-content-between mb-2">
                                    <span>Ödenen:</span>
                                    <span class="badge bg-primary"><?= $withdrawalStats['paid'] ?></span>
                                </div>
                                <div class="d-flex justify-content-between mb-2">
                                    <span>Reddedilen:</span>
                                    <span class="badge bg-danger"><?= $withdrawalStats['rejected'] ?></span>
                                </div>
                                <hr>
                                <div class="d-flex justify-content-between">
                                    <strong>Toplam Ödenen:</strong>
                                    <strong><?= number_format($withdrawalStats['total_paid_credits'] ?? 0) ?>
                                        kredi</strong>
                                </div>
                                <a href="withdrawals.php" class="btn btn-outline-primary btn-sm mt-3 w-100">
                                    Detayları Gör
                                </a>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="row">
                    <!-- Paket Satışları -->
                    <div class="col-md-6">
                        <div class="card mb-4">
                            <div class="card-header">
                                <i class="bi bi-box me-2"></i>Paket Satışları
                            </div>
                            <div class="card-body">
                                <table class="table table-sm">
                                    <thead>
                                        <tr>
                                            <th>Paket</th>
                                            <th>Kredi</th>
                                            <th>Fiyat</th>
                                            <th>Satış</th>
                                            <th>Gelir</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($packageSales as $pkg): ?>
                                            <tr>
                                                <td><?= htmlspecialchars($pkg['package_name']) ?></td>
                                                <td><?= number_format($pkg['credits']) ?></td>
                                                <td>₺<?= number_format($pkg['price'], 2) ?></td>
                                                <td><?= $pkg['sale_count'] ?></td>
                                                <td class="text-success">₺<?= number_format($pkg['total_revenue'], 2) ?>
                                                </td>
                                            </tr>
                                        <?php endforeach; ?>
                                        <?php if (empty($packageSales)): ?>
                                            <tr>
                                                <td colspan="5" class="text-center text-muted">Bu dönemde satış yok</td>
                                            </tr>
                                        <?php endif; ?>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- İşlem Tipi Harcamalar -->
                    <div class="col-md-6">
                        <div class="card mb-4">
                            <div class="card-header">
                                <i class="bi bi-pie-chart me-2"></i>Harcama Dağılımı
                            </div>
                            <div class="card-body">
                                <table class="table table-sm">
                                    <thead>
                                        <tr>
                                            <th>İşlem Tipi</th>
                                            <th>Adet</th>
                                            <th>Kredi</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($spendingByType as $type): ?>
                                            <tr>
                                                <td><?= $type['type_label'] ?></td>
                                                <td><?= number_format($type['transaction_count']) ?></td>
                                                <td class="text-danger"><?= number_format($type['total_credits']) ?></td>
                                            </tr>
                                        <?php endforeach; ?>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Admin Performans -->
                <div class="card mb-4">
                    <div class="card-header">
                        <i class="bi bi-people me-2"></i>Admin Performans
                    </div>
                    <div class="card-body">
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th>Admin</th>
                                    <th>Email</th>
                                    <th>Müşteri</th>
                                    <th>İşlem</th>
                                    <th>Harcattığı Kredi</th>
                                    <th>Çekilen</th>
                                    <th>Detay</th>
                                </tr>
                            </thead>
                            <tbody>
                                <?php foreach ($adminStats as $admin): ?>
                                    <tr>
                                        <td><strong><?= htmlspecialchars($admin['admin_name']) ?></strong></td>
                                        <td><?= htmlspecialchars($admin['admin_email']) ?></td>
                                        <td><?= $admin['unique_customers'] ?></td>
                                        <td><?= $admin['total_actions'] ?></td>
                                        <td class="text-primary"><?= number_format($admin['total_credits_spent']) ?></td>
                                        <td class="text-danger"><?= number_format($admin['total_withdrawn']) ?></td>
                                        <td>
                                            <a href="admin_stats.php?admin_id=<?= $admin['admin_id'] ?>"
                                                class="btn btn-sm btn-outline-primary">
                                                <i class="bi bi-eye"></i>
                                            </a>
                                        </td>
                                    </tr>
                                <?php endforeach; ?>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- En Çok Harcayan Müşteriler -->
                <div class="card mb-4">
                    <div class="card-header">
                        <i class="bi bi-trophy me-2"></i>En Çok Harcayan Müşteriler (Top 50)
                    </div>
                    <div class="card-body">
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Kullanıcı</th>
                                    <th>Email</th>
                                    <th>Satın Aldığı</th>
                                    <th>Harcadığı</th>
                                    <th>Bakiye</th>
                                    <th>İşlem</th>
                                </tr>
                            </thead>
                            <tbody>
                                <?php foreach ($topSpenders as $i => $user): ?>
                                    <tr>
                                        <td><?= $i + 1 ?></td>
                                        <td><strong><?= htmlspecialchars($user['nickname']) ?></strong></td>
                                        <td><?= htmlspecialchars($user['email']) ?></td>
                                        <td class="text-success"><?= number_format($user['total_purchased']) ?></td>
                                        <td class="text-danger"><?= number_format($user['total_spent']) ?></td>
                                        <td><?= number_format($user['current_balance']) ?></td>
                                        <td><?= $user['transaction_count'] ?></td>
                                    </tr>
                                <?php endforeach; ?>
                            </tbody>
                        </table>
                    </div>
                </div>

            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Gelir grafiği
        const ctx = document.getElementById('revenueChart').getContext('2d');
        const revenueData = <?= json_encode($dailyRevenue) ?>;

        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: revenueData.map(d => d.date),
                datasets: [{
                    label: 'Gelir (₺)',
                    data: revenueData.map(d => d.revenue),
                    backgroundColor: 'rgba(40, 167, 69, 0.6)',
                    borderColor: 'rgba(40, 167, 69, 1)',
                    borderWidth: 1
                }]
            },
            options: {
                responsive: true,
                scales: {
                    y: {
                        beginAtZero: true
                    }
                }
            }
        });
    </script>
</body>

</html>