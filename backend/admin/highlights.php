<?php
/**
 * DatingTP - Admin Öne Çıkarılanlar Yönetimi
 * Superadmin ve Admin tarafından görüntülenebilir
 */
require_once 'auth_check.php';

$db = \App\Core\Database::getInstance();

// Öne çıkarılanları getir (aktif + geçmiş)
$highlights = $db->query("
    SELECT uh.*, 
           u.nickname, u.email, u.gender, u.type,
           up.profile_photo
    FROM user_highlights uh
    JOIN users u ON u.id = uh.user_id
    LEFT JOIN user_profiles up ON up.user_id = u.id
    WHERE u.deleted_at IS NULL
    ORDER BY uh.created_at DESC
    LIMIT 100
")->fetchAll();

// Toplam gelir hesapla
$totalRevenue = $db->query("SELECT SUM(credits_spent) as total FROM user_highlights")->fetch()['total'] ?? 0;

// Aktif öne çıkarılanlar sayısı
$activeCount = $db->query("SELECT COUNT(*) as count FROM user_highlights WHERE expires_at > NOW()")->fetch()['count'] ?? 0;
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Öne Çıkarılanlar - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        .highlight-card {
            border-radius: 12px;
            transition: transform 0.2s;
        }

        .highlight-card:hover {
            transform: translateY(-2px);
        }

        .highlight-active {
            border: 2px solid #ffc107;
        }

        .highlight-expired {
            opacity: 0.6;
        }

        .user-avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            object-fit: cover;
        }

        .stat-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 16px;
            color: white;
        }

        .stat-card.gold {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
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
                    <h1 class="h3">
                        <i class="bi bi-star-fill text-warning"></i> Öne Çıkarılanlar
                    </h1>
                </div>

                <!-- İstatistikler -->
                <div class="row mb-4">
                    <div class="col-md-4">
                        <div class="card stat-card p-4">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <h6 class="mb-1">Aktif Öne Çıkanlar</h6>
                                    <h2 class="mb-0">
                                        <?= $activeCount ?>
                                    </h2>
                                </div>
                                <i class="bi bi-star-fill fs-1 opacity-50"></i>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card stat-card gold p-4">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <h6 class="mb-1">Toplam Gelir</h6>
                                    <h2 class="mb-0">
                                        <?= number_format($totalRevenue) ?> Kredi
                                    </h2>
                                </div>
                                <i class="bi bi-currency-dollar fs-1 opacity-50"></i>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card stat-card p-4">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <h6 class="mb-1">Toplam İşlem</h6>
                                    <h2 class="mb-0">
                                        <?= count($highlights) ?>
                                    </h2>
                                </div>
                                <i class="bi bi-graph-up fs-1 opacity-50"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Öne Çıkarılanlar Listesi -->
                <div class="card">
                    <div class="card-header bg-white">
                        <h5 class="mb-0"><i class="bi bi-list"></i> Öne Çıkarma Geçmişi</h5>
                    </div>
                    <div class="card-body p-0">
                        <?php if (empty($highlights)): ?>
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-star fs-1"></i>
                                <p class="mt-2">Henüz öne çıkarma işlemi yapılmamış</p>
                            </div>
                        <?php else: ?>
                            <div class="table-responsive">
                                <table class="table table-hover mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Kullanıcı</th>
                                            <th>Tip</th>
                                            <th>Harcanan Kredi</th>
                                            <th>Başlangıç</th>
                                            <th>Bitiş</th>
                                            <th>Durum</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($highlights as $highlight): ?>
                                            <?php
                                            $isActive = strtotime($highlight['expires_at']) > time();
                                            ?>
                                            <tr class="<?= $isActive ? '' : 'table-secondary' ?>">
                                                <td>
                                                    <div class="d-flex align-items-center">
                                                        <?php if ($highlight['profile_photo']): ?>
                                                            <img src="../uploads/photos/<?= htmlspecialchars($highlight['profile_photo']) ?>"
                                                                class="user-avatar me-2"
                                                                alt="<?= htmlspecialchars($highlight['nickname']) ?>">
                                                        <?php else: ?>
                                                            <div
                                                                class="user-avatar me-2 bg-secondary d-flex align-items-center justify-content-center text-white">
                                                                <i class="bi bi-person"></i>
                                                            </div>
                                                        <?php endif; ?>
                                                        <div>
                                                            <strong>
                                                                <?= htmlspecialchars($highlight['nickname']) ?>
                                                            </strong>
                                                            <br>
                                                            <small class="text-muted">
                                                                <?= htmlspecialchars($highlight['email']) ?>
                                                            </small>
                                                        </div>
                                                    </div>
                                                </td>
                                                <td>
                                                    <?php if ($highlight['type'] === 'bot'): ?>
                                                        <span class="badge bg-info">Bot</span>
                                                    <?php else: ?>
                                                        <span class="badge bg-primary">Gerçek</span>
                                                    <?php endif; ?>
                                                </td>
                                                <td>
                                                    <span class="text-warning fw-bold">
                                                        <i class="bi bi-diamond-fill"></i>
                                                        <?= $highlight['credits_spent'] ?>
                                                    </span>
                                                </td>
                                                <td>
                                                    <?= date('d.m.Y H:i', strtotime($highlight['created_at'])) ?>
                                                </td>
                                                <td>
                                                    <?= date('d.m.Y H:i', strtotime($highlight['expires_at'])) ?>
                                                </td>
                                                <td>
                                                    <?php if ($isActive): ?>
                                                        <span class="badge bg-success">
                                                            <i class="bi bi-star-fill"></i> Aktif
                                                        </span>
                                                    <?php else: ?>
                                                        <span class="badge bg-secondary">Sona Erdi</span>
                                                    <?php endif; ?>
                                                </td>
                                            </tr>
                                        <?php endforeach; ?>
                                    </tbody>
                                </table>
                            </div>
                        <?php endif; ?>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>

</html>