<?php
/**
 * DatingTP - Admin İstatistikleri
 * Admin bazında kredi harcatma raporları (günlük/haftalık/aylık/yıllık)
 */
require_once 'auth_check.php';

// Admin ID (kendi veya superadmin başka admininkini görebilir)
$viewAdminId = $_GET['admin_id'] ?? $_SESSION['admin_id'];
$currentAdminType = $_SESSION['admin_type'];
$currentAdminId = $_SESSION['admin_id'];

// Sadece kendi istatistiklerini veya superadmin herkesinkini görebilir
if ($currentAdminType !== 'superadmin' && $viewAdminId != $currentAdminId) {
    header('Location: admin_stats.php');
    exit;
}

// Admin bilgisi
$adminInfo = $db->query("
    SELECT u.*, awl.current_earned_credits, awl.total_withdrawn_credits, awl.min_credits_to_withdraw
    FROM users u
    LEFT JOIN admin_withdrawal_limits awl ON awl.admin_id = u.id
    WHERE u.id = ? AND u.type = 'admin'
", [$viewAdminId])->fetch();

if (!$adminInfo) {
    header('Location: dashboard.php');
    exit;
}

// Dönem seçimi
$period = $_GET['period'] ?? 'month';

switch ($period) {
    case 'today':
        $dateCondition = "DATE(created_at) = CURDATE()";
        $dateConditionAcs = "DATE(acs.created_at) = CURDATE()";
        $periodLabel = "Bugün";
        break;
    case 'week':
        $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)";
        $dateConditionAcs = "acs.created_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)";
        $periodLabel = "Son 7 Gün";
        break;
    case 'month':
        $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)";
        $dateConditionAcs = "acs.created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)";
        $periodLabel = "Son 30 Gün";
        break;
    case 'year':
        $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)";
        $dateConditionAcs = "acs.created_at >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)";
        $periodLabel = "Son 1 Yıl";
        break;
    default:
        $dateCondition = "1=1";
        $dateConditionAcs = "1=1";
        $periodLabel = "Tüm Zamanlar";
}

// Özet istatistikler
$summary = $db->query("
    SELECT 
        COUNT(DISTINCT customer_id) as unique_customers,
        COUNT(*) as total_actions,
        COALESCE(SUM(credits_spent), 0) as total_credits_spent
    FROM admin_credit_stats
    WHERE admin_id = ? AND $dateCondition
", [$viewAdminId])->fetch();

// İşlem tipi dağılımı
$byActionType = $db->query("
    SELECT 
        action_type,
        CASE action_type
            WHEN 'message_text' THEN 'Metin Mesaj'
            WHEN 'message_photo' THEN 'Fotoğraf Mesaj'
            WHEN 'message_video' THEN 'Video Mesaj'
            WHEN 'message_audio' THEN 'Sesli Mesaj'
            WHEN 'call_video' THEN 'Görüntülü Arama'
            WHEN 'call_audio' THEN 'Sesli Arama'
            WHEN 'gift' THEN 'Hediye'
            WHEN 'story_read' THEN 'Hikaye'
            WHEN 'photo_view' THEN 'Fotoğraf'
            WHEN 'swipe_like' THEN 'Beğeni'
            WHEN 'swipe_super_like' THEN 'Süper Beğeni'
            ELSE 'Diğer'
        END as type_label,
        COUNT(*) as action_count,
        COALESCE(SUM(credits_spent), 0) as credits
    FROM admin_credit_stats
    WHERE admin_id = ? AND $dateCondition
    GROUP BY action_type
    ORDER BY credits DESC
", [$viewAdminId])->fetchAll();

// Günlük kırılım
$dailyStats = $db->query("
    SELECT 
        DATE(created_at) as date,
        COUNT(DISTINCT customer_id) as customers,
        COUNT(*) as actions,
        SUM(credits_spent) as credits
    FROM admin_credit_stats
    WHERE admin_id = ? AND created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
    GROUP BY DATE(created_at)
    ORDER BY date DESC
", [$viewAdminId])->fetchAll();

// En çok etkileşim kurulan müşteriler
$topCustomers = $db->query("
    SELECT 
        u.id, u.nickname, u.email,
        COUNT(acs.id) as action_count,
        SUM(acs.credits_spent) as total_credits
    FROM admin_credit_stats acs
    JOIN users u ON u.id = acs.customer_id
    WHERE acs.admin_id = ? AND $dateConditionAcs
    GROUP BY u.id
    ORDER BY total_credits DESC
    LIMIT 20
", [$viewAdminId])->fetchAll();

// Komisyon oranı
try {
    $commissionPercent = $db->query("SELECT setting_value FROM settings WHERE setting_key = 'admin_commission_percent'")->fetch()['setting_value'] ?? 30;
} catch (Exception $e) {
    $commissionPercent = 30;
}
$earnedCredits = round($summary['total_credits_spent'] * $commissionPercent / 100);
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin İstatistikleri - DatingTP</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>

<body>
    <?php include 'includes/navbar.php'; ?>

    <div class="container-fluid">
        <div class="row">
            <?php include 'includes/sidebar.php'; ?>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 py-4">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <div>
                        <h1 class="h2"><i class="bi bi-bar-chart me-2"></i>Admin İstatistikleri</h1>
                        <h5 class="text-muted"><?= htmlspecialchars($adminInfo['nickname']) ?>
                            (<?= htmlspecialchars($adminInfo['email']) ?>)</h5>
                    </div>

                    <!-- Dönem Filtresi -->
                    <div class="d-flex gap-2">
                        <?php if ($currentAdminType === 'superadmin'): ?>
                            <a href="admins.php" class="btn btn-outline-secondary">
                                <i class="bi bi-arrow-left me-1"></i> Geri
                            </a>
                        <?php endif; ?>
                        <select class="form-select"
                            onchange="location.href='?admin_id=<?= $viewAdminId ?>&period='+this.value">
                            <option value="today" <?= $period === 'today' ? 'selected' : '' ?>>Bugün</option>
                            <option value="week" <?= $period === 'week' ? 'selected' : '' ?>>Son 7 Gün</option>
                            <option value="month" <?= $period === 'month' ? 'selected' : '' ?>>Son 30 Gün</option>
                            <option value="year" <?= $period === 'year' ? 'selected' : '' ?>>Son 1 Yıl</option>
                            <option value="all" <?= $period === 'all' ? 'selected' : '' ?>>Tüm Zamanlar</option>
                        </select>
                    </div>
                </div>

                <p class="text-muted mb-4">Dönem: <strong><?= $periodLabel ?></strong></p>

                <!-- Özet Kartlar -->
                <div class="row mb-4">
                    <div class="col-md-3">
                        <div class="card bg-primary text-white">
                            <div class="card-body">
                                <h3><?= number_format($summary['total_credits_spent']) ?></h3>
                                <small>Harcattığı Kredi</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card bg-success text-white">
                            <div class="card-body">
                                <h3><?= number_format($earnedCredits) ?></h3>
                                <small>Kazandığı Kredi (%<?= $commissionPercent ?>)</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card bg-info text-white">
                            <div class="card-body">
                                <h3><?= number_format($summary['unique_customers']) ?></h3>
                                <small>Tekil Müşteri</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card bg-secondary text-white">
                            <div class="card-body">
                                <h3><?= number_format($summary['total_actions']) ?></h3>
                                <small>Toplam İşlem</small>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Bakiye Bilgisi -->
                <div class="row mb-4">
                    <div class="col-md-6">
                        <div class="card">
                            <div class="card-header">
                                <i class="bi bi-wallet me-2"></i>Bakiye Durumu
                            </div>
                            <div class="card-body">
                                <div class="row text-center">
                                    <div class="col-4">
                                        <h4 class="text-primary">
                                            <?= number_format($adminInfo['current_earned_credits'] ?? 0) ?>
                                        </h4>
                                        <small>Çekilebilir</small>
                                    </div>
                                    <div class="col-4">
                                        <h4 class="text-success">
                                            <?= number_format($adminInfo['total_withdrawn_credits'] ?? 0) ?>
                                        </h4>
                                        <small>Toplam Çekilen</small>
                                    </div>
                                    <div class="col-4">
                                        <h4 class="text-warning">
                                            <?= number_format($adminInfo['min_credits_to_withdraw'] ?? 1000) ?>
                                        </h4>
                                        <small>Çekim Limiti</small>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="card">
                            <div class="card-header">
                                <i class="bi bi-pie-chart me-2"></i>İşlem Dağılımı
                            </div>
                            <div class="card-body">
                                <canvas id="actionChart" height="150"></canvas>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="row">
                    <!-- Günlük İstatistikler -->
                    <div class="col-md-8">
                        <div class="card mb-4">
                            <div class="card-header">
                                <i class="bi bi-calendar-day me-2"></i>Günlük Kırılım
                            </div>
                            <div class="card-body">
                                <table class="table table-sm">
                                    <thead>
                                        <tr>
                                            <th>Tarih</th>
                                            <th>Müşteri</th>
                                            <th>İşlem</th>
                                            <th>Harcattığı</th>
                                            <th>Kazandığı</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($dailyStats as $day): ?>
                                            <?php $dayEarned = round($day['credits'] * $commissionPercent / 100); ?>
                                            <tr>
                                                <td><?= date('d.m.Y', strtotime($day['date'])) ?></td>
                                                <td><?= $day['customers'] ?></td>
                                                <td><?= $day['actions'] ?></td>
                                                <td class="text-primary"><?= number_format($day['credits']) ?></td>
                                                <td class="text-success"><?= number_format($dayEarned) ?></td>
                                            </tr>
                                        <?php endforeach; ?>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- İşlem Tipi -->
                    <div class="col-md-4">
                        <div class="card mb-4">
                            <div class="card-header">
                                <i class="bi bi-list-check me-2"></i>İşlem Tipleri
                            </div>
                            <div class="card-body">
                                <table class="table table-sm">
                                    <thead>
                                        <tr>
                                            <th>Tip</th>
                                            <th>Adet</th>
                                            <th>Kredi</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($byActionType as $type): ?>
                                            <tr>
                                                <td><?= $type['type_label'] ?></td>
                                                <td><?= $type['action_count'] ?></td>
                                                <td class="text-primary"><?= number_format($type['credits']) ?></td>
                                            </tr>
                                        <?php endforeach; ?>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- En Çok Etkileşim -->
                <div class="card">
                    <div class="card-header">
                        <i class="bi bi-people me-2"></i>En Çok Etkileşim Kurulan Müşteriler
                    </div>
                    <div class="card-body">
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Müşteri</th>
                                    <th>Email</th>
                                    <th>İşlem</th>
                                    <th>Harcattığı</th>
                                </tr>
                            </thead>
                            <tbody>
                                <?php foreach ($topCustomers as $i => $cust): ?>
                                    <tr>
                                        <td><?= $i + 1 ?></td>
                                        <td><?= htmlspecialchars($cust['nickname']) ?></td>
                                        <td><?= htmlspecialchars($cust['email']) ?></td>
                                        <td><?= $cust['action_count'] ?></td>
                                        <td class="text-primary"><?= number_format($cust['total_credits']) ?></td>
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
        // İşlem dağılımı grafiği
        const ctx = document.getElementById('actionChart').getContext('2d');
        const actionData = <?= json_encode($byActionType) ?>;

        new Chart(ctx, {
            type: 'doughnut',
            data: {
                labels: actionData.map(d => d.type_label),
                datasets: [{
                    data: actionData.map(d => d.credits),
                    backgroundColor: [
                        '#007bff', '#28a745', '#dc3545', '#ffc107',
                        '#17a2b8', '#6610f2', '#fd7e14', '#20c997'
                    ]
                }]
            },
            options: {
                responsive: true,
                plugins: {
                    legend: {
                        position: 'right'
                    }
                }
            }
        });
    </script>
</body>

</html>