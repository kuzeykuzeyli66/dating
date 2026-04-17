<?php
/**
 * DatingTP - Admin Dashboard
 */
require_once 'auth_check.php';

// İstatistikler
$userStats = $db->query("
    SELECT 
        COUNT(*) as total_users,
        SUM(CASE WHEN type = 'customer' THEN 1 ELSE 0 END) as customers,
        SUM(CASE WHEN type = 'bot' THEN 1 ELSE 0 END) as bots,
        SUM(CASE WHEN is_online = 1 THEN 1 ELSE 0 END) as online_users,
        SUM(CASE WHEN DATE(created_at) = CURDATE() THEN 1 ELSE 0 END) as new_today
    FROM users WHERE deleted_at IS NULL
")->fetch();

$messageStats = $db->query("
    SELECT 
        COUNT(*) as total,
        SUM(CASE WHEN DATE(created_at) = CURDATE() THEN 1 ELSE 0 END) as today
    FROM messages
")->fetch();

// Bekleyen mesajlar (okunmamış müşteri mesajları)
$pendingMessages = $db->query("
    SELECT COUNT(*) as count 
    FROM messages m 
    JOIN users sender ON sender.id = m.sender_id 
    WHERE sender.type = 'customer' 
    AND m.is_read = 0
")->fetch()['count'] ?? 0;

// Aktif sohbetler
$myActiveChats = $db->query("
    SELECT COUNT(DISTINCT conversation_id) as count 
    FROM messages 
    WHERE sender_id = ? OR receiver_id = ?
", [$adminId, $adminId])->fetch()['count'] ?? 0;

$creditStats = $db->query("
    SELECT 
        SUM(CASE WHEN amount > 0 THEN amount ELSE 0 END) as earned,
        SUM(CASE WHEN amount < 0 THEN ABS(amount) ELSE 0 END) as spent
    FROM credit_transactions
")->fetch();

// bot_call_history tablosu olmayabilir, try-catch ile kontrol
try {
    $callStats = $db->query("
        SELECT COUNT(*) as total, COALESCE(SUM(credits_spent), 0) as credits 
        FROM bot_call_history
    ")->fetch();
} catch (Exception $e) {
    $callStats = ['total' => 0, 'credits' => 0];
}

?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - DatingTP Admin</title>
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
                    <h1 class="h2">Dashboard</h1>
                    <span class="text-muted"><?= date('d.m.Y H:i') ?></span>
                </div>

                <!-- Bekleyen Mesajlar Uyarısı -->
                <?php if ($pendingMessages > 0): ?>
                    <div class="alert alert-warning d-flex align-items-center">
                        <i class="bi bi-exclamation-triangle-fill me-2 fs-4"></i>
                        <div>
                            <strong><?= $pendingMessages ?> bekleyen mesaj var!</strong>
                            <a href="messages.php" class="ms-2">Mesajlara Git →</a>
                        </div>
                    </div>
                <?php endif; ?>

                <!-- İstatistik Kartları -->
                <div class="row g-4 mb-4">
                    <div class="col-xl-3 col-md-6">
                        <div class="card stat-card bg-primary text-white">
                            <div class="card-body">
                                <div class="d-flex justify-content-between">
                                    <div>
                                        <h6 class="mb-0">Toplam Kullanıcı</h6>
                                        <h2 class="mb-0"><?= number_format($userStats['total_users']) ?></h2>
                                    </div>
                                    <i class="bi bi-people fs-1 opacity-50"></i>
                                </div>
                                <small>+<?= $userStats['new_today'] ?> bugün</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-xl-3 col-md-6">
                        <div class="card stat-card bg-success text-white">
                            <div class="card-body">
                                <div class="d-flex justify-content-between">
                                    <div>
                                        <h6 class="mb-0">Çevrimiçi</h6>
                                        <h2 class="mb-0"><?= number_format($userStats['online_users']) ?></h2>
                                    </div>
                                    <i class="bi bi-circle-fill fs-1 opacity-50"></i>
                                </div>
                                <small><?= $userStats['bots'] ?> bot aktif</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-xl-3 col-md-6">
                        <div class="card stat-card bg-info text-white">
                            <div class="card-body">
                                <div class="d-flex justify-content-between">
                                    <div>
                                        <h6 class="mb-0">Mesajlar</h6>
                                        <h2 class="mb-0"><?= number_format($messageStats['total']) ?></h2>
                                    </div>
                                    <i class="bi bi-chat-dots fs-1 opacity-50"></i>
                                </div>
                                <small>+<?= $messageStats['today'] ?> bugün</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-xl-3 col-md-6">
                        <div class="card stat-card bg-warning text-dark">
                            <div class="card-body">
                                <div class="d-flex justify-content-between">
                                    <div>
                                        <h6 class="mb-0">Benim Sohbetlerim</h6>
                                        <h2 class="mb-0"><?= $myActiveChats ?></h2>
                                    </div>
                                    <i class="bi bi-chat-left-text fs-1 opacity-50"></i>
                                </div>
                                <small><?= $pendingMessages ?> bekleyen</small>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Kredi ve Arama -->
                <div class="row g-4">
                    <div class="col-md-6">
                        <div class="card">
                            <div class="card-header">
                                <i class="bi bi-coin me-2"></i>Kredi İstatistikleri
                            </div>
                            <div class="card-body">
                                <div class="row text-center">
                                    <div class="col-6">
                                        <h4 class="text-success"><?= number_format($creditStats['earned'] ?? 0) ?></h4>
                                        <small class="text-muted">Toplam Kazanılan</small>
                                    </div>
                                    <div class="col-6">
                                        <h4 class="text-danger"><?= number_format($creditStats['spent'] ?? 0) ?></h4>
                                        <small class="text-muted">Toplam Harcanan</small>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="card">
                            <div class="card-header">
                                <i class="bi bi-telephone me-2"></i>Arama İstatistikleri
                            </div>
                            <div class="card-body">
                                <div class="row text-center">
                                    <div class="col-6">
                                        <h4><?= number_format($callStats['total'] ?? 0) ?></h4>
                                        <small class="text-muted">Toplam Arama</small>
                                    </div>
                                    <div class="col-6">
                                        <h4 class="text-warning"><?= number_format($callStats['credits'] ?? 0) ?></h4>
                                        <small class="text-muted">Harcanan Kredi</small>
                                    </div>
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