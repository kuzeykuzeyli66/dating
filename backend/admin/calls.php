<?php
/**
 * DatingTP - Arama Geçmişi
 * Bot arama istatistikleri ve geçmişi
 */
require_once 'auth_check.php';

// Filtreler
$filterBot = $_GET['bot_id'] ?? '';
$filterCustomer = $_GET['customer_id'] ?? '';
$filterType = $_GET['call_type'] ?? '';
$filterDateFrom = $_GET['date_from'] ?? date('Y-m-d', strtotime('-30 days'));
$filterDateTo = $_GET['date_to'] ?? date('Y-m-d');

// Sorgu oluştur
$where = "WHERE bch.created_at BETWEEN ? AND ?";
$params = [$filterDateFrom . ' 00:00:00', $filterDateTo . ' 23:59:59'];

if ($filterBot) {
    $where .= " AND bch.bot_id = ?";
    $params[] = $filterBot;
}

if ($filterCustomer) {
    $where .= " AND bch.customer_id = ?";
    $params[] = $filterCustomer;
}

if ($filterType) {
    $where .= " AND bch.call_type = ?";
    $params[] = $filterType;
}

// Arama geçmişi
$calls = $db->query("
    SELECT bch.*, 
           bot.nickname as bot_nickname,
           customer.nickname as customer_nickname,
           customer.email as customer_email
    FROM bot_call_history bch
    JOIN users bot ON bot.id = bch.bot_id
    JOIN users customer ON customer.id = bch.customer_id
    $where
    ORDER BY bch.created_at DESC
    LIMIT 500
", $params)->fetchAll();

// İstatistikler
$stats = $db->query("
    SELECT 
        COUNT(*) as total_calls,
        SUM(CASE WHEN call_type = 'video' THEN 1 ELSE 0 END) as video_calls,
        SUM(CASE WHEN call_type = 'audio' THEN 1 ELSE 0 END) as audio_calls,
        SUM(duration_seconds) as total_duration,
        SUM(credits_spent) as total_credits
    FROM bot_call_history bch
    $where
", $params)->fetch();

// En çok aranan botlar
$topBots = $db->query("
    SELECT bot.id, bot.nickname, 
           COUNT(*) as call_count,
           SUM(bch.duration_seconds) as total_duration,
           SUM(bch.credits_spent) as total_credits
    FROM bot_call_history bch
    JOIN users bot ON bot.id = bch.bot_id
    $where
    GROUP BY bot.id
    ORDER BY call_count DESC
    LIMIT 10
", $params)->fetchAll();
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Aramalar - DatingTP Admin</title>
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
                    <h1 class="h2"><i class="bi bi-telephone me-2"></i>Arama Geçmişi</h1>
                </div>

                <!-- İstatistik Kartları -->
                <div class="row g-4 mb-4">
                    <div class="col-md-3">
                        <div class="card bg-primary text-white">
                            <div class="card-body">
                                <h6>Toplam Arama</h6>
                                <h3><?= number_format($stats['total_calls'] ?? 0) ?></h3>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card bg-info text-white">
                            <div class="card-body">
                                <h6>Görüntülü</h6>
                                <h3><?= number_format($stats['video_calls'] ?? 0) ?></h3>
                                <small>🎥 Video</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card bg-success text-white">
                            <div class="card-body">
                                <h6>Sesli</h6>
                                <h3><?= number_format($stats['audio_calls'] ?? 0) ?></h3>
                                <small>🎤 Audio</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card bg-warning text-dark">
                            <div class="card-body">
                                <h6>Kazanılan Kredi</h6>
                                <h3><?= number_format($stats['total_credits'] ?? 0) ?></h3>
                                <small><?= round(($stats['total_duration'] ?? 0) / 60) ?> dk toplam</small>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="row">
                    <!-- En Çok Aranan Botlar -->
                    <div class="col-md-4 mb-4">
                        <div class="card h-100">
                            <div class="card-header">
                                <i class="bi bi-star me-2"></i>En Çok Aranan Botlar
                            </div>
                            <div class="card-body">
                                <table class="table table-sm">
                                    <thead>
                                        <tr>
                                            <th>Bot</th>
                                            <th>Arama</th>
                                            <th>Kredi</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($topBots as $bot): ?>
                                            <tr>
                                                <td><?= htmlspecialchars($bot['nickname']) ?></td>
                                                <td><span class="badge bg-primary"><?= $bot['call_count'] ?></span></td>
                                                <td><span
                                                        class="badge bg-warning text-dark"><?= number_format($bot['total_credits']) ?></span>
                                                </td>
                                            </tr>
                                        <?php endforeach; ?>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- Filtreler ve Liste -->
                    <div class="col-md-8">
                        <!-- Filtreler -->
                        <div class="card mb-4">
                            <div class="card-body">
                                <form method="GET" class="row g-3">
                                    <div class="col-md-2">
                                        <label class="form-label">Tür</label>
                                        <select name="call_type" class="form-select">
                                            <option value="">Tümü</option>
                                            <option value="video" <?= $filterType === 'video' ? 'selected' : '' ?>>
                                                Görüntülü</option>
                                            <option value="audio" <?= $filterType === 'audio' ? 'selected' : '' ?>>Sesli
                                            </option>
                                        </select>
                                    </div>
                                    <div class="col-md-2">
                                        <label class="form-label">Bot ID</label>
                                        <input type="number" name="bot_id" class="form-control"
                                            value="<?= $filterBot ?>">
                                    </div>
                                    <div class="col-md-2">
                                        <label class="form-label">Müşteri ID</label>
                                        <input type="number" name="customer_id" class="form-control"
                                            value="<?= $filterCustomer ?>">
                                    </div>
                                    <div class="col-md-2">
                                        <label class="form-label">Başlangıç</label>
                                        <input type="date" name="date_from" class="form-control"
                                            value="<?= $filterDateFrom ?>">
                                    </div>
                                    <div class="col-md-2">
                                        <label class="form-label">Bitiş</label>
                                        <input type="date" name="date_to" class="form-control"
                                            value="<?= $filterDateTo ?>">
                                    </div>
                                    <div class="col-md-2 d-flex align-items-end">
                                        <button type="submit" class="btn btn-primary btn-sm w-100">
                                            <i class="bi bi-search"></i>
                                        </button>
                                    </div>
                                </form>
                            </div>
                        </div>

                        <!-- Arama Tablosu -->
                        <div class="card">
                            <div class="card-header">
                                <i class="bi bi-list me-2"></i>Arama Geçmişi (Son 500)
                            </div>
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table table-hover">
                                        <thead>
                                            <tr>
                                                <th>ID</th>
                                                <th>Bot</th>
                                                <th>Müşteri</th>
                                                <th>Tür</th>
                                                <th>Süre</th>
                                                <th>Kredi</th>
                                                <th>Tarih</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <?php foreach ($calls as $call): ?>
                                                <tr>
                                                    <td><?= $call['id'] ?></td>
                                                    <td>
                                                        <small><?= htmlspecialchars($call['bot_nickname']) ?></small>
                                                    </td>
                                                    <td>
                                                        <small>
                                                            <?= htmlspecialchars($call['customer_nickname']) ?>
                                                            <span
                                                                class="text-muted d-block"><?= htmlspecialchars($call['customer_email']) ?></span>
                                                        </small>
                                                    </td>
                                                    <td>
                                                        <?php if ($call['call_type'] === 'video'): ?>
                                                            <span class="badge bg-info">🎥 Görüntülü</span>
                                                        <?php else: ?>
                                                            <span class="badge bg-success">🎤 Sesli</span>
                                                        <?php endif; ?>
                                                    </td>
                                                    <td>
                                                        <?php
                                                        $mins = floor($call['duration_seconds'] / 60);
                                                        $secs = $call['duration_seconds'] % 60;
                                                        echo sprintf('%d:%02d', $mins, $secs);
                                                        ?>
                                                    </td>
                                                    <td>
                                                        <span
                                                            class="badge bg-warning text-dark"><?= $call['credits_spent'] ?></span>
                                                    </td>
                                                    <td>
                                                        <small><?= date('d.m.Y H:i', strtotime($call['created_at'])) ?></small>
                                                    </td>
                                                </tr>
                                            <?php endforeach; ?>
                                            <?php if (empty($calls)): ?>
                                                <tr>
                                                    <td colspan="7" class="text-center text-muted py-4">
                                                        <i class="bi bi-telephone-x display-4 d-block mb-2"></i>
                                                        Arama kaydı bulunamadı
                                                    </td>
                                                </tr>
                                            <?php endif; ?>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>

</html>