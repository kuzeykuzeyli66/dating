<?php
/**
 * DatingTP - Kullanıcı Raporları Yönetimi (Superadmin Only)
 */
require_once 'auth_check.php';

// Sadece superadmin erişebilir
if (!isset($_SESSION['admin_type']) || $_SESSION['admin_type'] !== 'superadmin') {
    header('Location: dashboard.php');
    exit;
}

$page = (int) ($_GET['page'] ?? 1);
$perPage = 20;
$offset = ($page - 1) * $perPage;

$search = $_GET['search'] ?? '';
$status = $_GET['status'] ?? '';

$message = '';
$error = '';

// Raporu incelendi olarak işaretle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['mark_reviewed'])) {
    $reportId = (int) $_POST['report_id'];
    $adminNotes = trim($_POST['admin_notes'] ?? '');

    $db->query(
        "UPDATE user_reports SET status = 'reviewed', admin_notes = ?, updated_at = NOW() WHERE id = ?",
        [$adminNotes, $reportId]
    );
    $message = 'Rapor incelendi olarak işaretlendi';
}

// Raporu çözümlendi olarak işaretle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['mark_resolved'])) {
    $reportId = (int) $_POST['report_id'];
    $adminNotes = trim($_POST['admin_notes'] ?? '');

    $db->query(
        "UPDATE user_reports SET status = 'resolved', admin_notes = ?, updated_at = NOW() WHERE id = ?",
        [$adminNotes, $reportId]
    );
    $message = 'Rapor çözümlendi olarak işaretlendi';
}

// Kullanıcıyı banla
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['ban_user'])) {
    $userId = (int) $_POST['user_id'];
    $reportId = (int) $_POST['report_id'];

    $db->query("UPDATE users SET is_banned = 1 WHERE id = ?", [$userId]);
    $db->query(
        "UPDATE user_reports SET status = 'resolved', admin_notes = 'Kullanıcı yasaklandı', updated_at = NOW() WHERE id = ?",
        [$reportId]
    );
    $message = 'Kullanıcı yasaklandı ve rapor kapatıldı';
}

// Filtreleme
$where = "WHERE 1=1";
$params = [];

if ($search) {
    $where .= " AND (reporter.nickname LIKE ? OR reported.nickname LIKE ? OR r.reason LIKE ?)";
    $params[] = "%$search%";
    $params[] = "%$search%";
    $params[] = "%$search%";
}

if ($status && in_array($status, ['pending', 'reviewed', 'resolved'])) {
    $where .= " AND r.status = ?";
    $params[] = $status;
}

// Raporları getir
$reports = $db->query("
    SELECT r.*,
           reporter.id as reporter_id, reporter.nickname as reporter_nickname, reporter.email as reporter_email,
           reported.id as reported_id, reported.nickname as reported_nickname, reported.email as reported_email, reported.is_banned as reported_is_banned,
           reporter_profile.profile_photo as reporter_photo,
           reported_profile.profile_photo as reported_photo
    FROM user_reports r
    JOIN users reporter ON reporter.id = r.reporter_id
    JOIN users reported ON reported.id = r.reported_id
    LEFT JOIN user_profiles reporter_profile ON reporter_profile.user_id = r.reporter_id
    LEFT JOIN user_profiles reported_profile ON reported_profile.user_id = r.reported_id
    $where
    ORDER BY 
        CASE r.status 
            WHEN 'pending' THEN 1 
            WHEN 'reviewed' THEN 2 
            ELSE 3 
        END,
        r.created_at DESC
    LIMIT ? OFFSET ?
", array_merge($params, [$perPage, $offset]))->fetchAll();

$total = $db->query("SELECT COUNT(*) as c FROM user_reports r 
    JOIN users reporter ON reporter.id = r.reporter_id 
    JOIN users reported ON reported.id = r.reported_id 
    $where", $params)->fetch()['c'];
$totalPages = ceil($total / $perPage);

// İstatistikler
$stats = [
    'pending' => $db->query("SELECT COUNT(*) as c FROM user_reports WHERE status = 'pending'")->fetch()['c'],
    'reviewed' => $db->query("SELECT COUNT(*) as c FROM user_reports WHERE status = 'reviewed'")->fetch()['c'],
    'resolved' => $db->query("SELECT COUNT(*) as c FROM user_reports WHERE status = 'resolved'")->fetch()['c'],
];
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kullanıcı Raporları - DatingTP Admin</title>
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
                <h1 class="h2 mb-4">
                    <i class="bi bi-flag text-danger"></i> Kullanıcı Raporları
                </h1>

                <?php if ($message): ?>
                    <div class="alert alert-success alert-dismissible fade show">
                        <?= htmlspecialchars($message) ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <?php if ($error): ?>
                    <div class="alert alert-danger alert-dismissible fade show">
                        <?= htmlspecialchars($error) ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <!-- İstatistikler -->
                <div class="row mb-4">
                    <div class="col-md-4">
                        <div class="card text-bg-danger">
                            <div class="card-body">
                                <h5 class="card-title">Bekleyen</h5>
                                <h3>
                                    <?= $stats['pending'] ?>
                                </h3>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card text-bg-warning">
                            <div class="card-body">
                                <h5 class="card-title">İncelenen</h5>
                                <h3>
                                    <?= $stats['reviewed'] ?>
                                </h3>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card text-bg-success">
                            <div class="card-body">
                                <h5 class="card-title">Çözümlenen</h5>
                                <h3>
                                    <?= $stats['resolved'] ?>
                                </h3>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Filtreler -->
                <div class="card mb-4">
                    <div class="card-body">
                        <form method="GET" class="row g-3">
                            <div class="col-md-6">
                                <input type="text" name="search" class="form-control"
                                    placeholder="Ara (kullanıcı adı veya neden)"
                                    value="<?= htmlspecialchars($search) ?>">
                            </div>
                            <div class="col-md-3">
                                <select name="status" class="form-select">
                                    <option value="">Tüm Durumlar</option>
                                    <option value="pending" <?= $status === 'pending' ? 'selected' : '' ?>>Bekleyen
                                    </option>
                                    <option value="reviewed" <?= $status === 'reviewed' ? 'selected' : '' ?>>İncelenen
                                    </option>
                                    <option value="resolved" <?= $status === 'resolved' ? 'selected' : '' ?>>Çözümlenen
                                    </option>
                                </select>
                            </div>
                            <div class="col-md-3">
                                <button type="submit" class="btn btn-primary w-100">Filtrele</button>
                            </div>
                        </form>
                    </div>
                </div>

                <!-- Rapor Listesi -->
                <div class="card">
                    <div class="card-body">
                        <?php if (empty($reports)): ?>
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-check-circle" style="font-size: 3rem;"></i>
                                <p class="mt-3">Rapor bulunmuyor</p>
                            </div>
                        <?php else: ?>
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>ID</th>
                                            <th>Raporlayan</th>
                                            <th>Raporlanan</th>
                                            <th>Sebep</th>
                                            <th>Durum</th>
                                            <th>Tarih</th>
                                            <th>İşlemler</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($reports as $report): ?>
                                            <tr class="<?= $report['status'] === 'pending' ? 'table-warning' : '' ?>">
                                                <td>
                                                    <?= $report['id'] ?>
                                                </td>
                                                <td>
                                                    <div class="d-flex align-items-center">
                                                        <img src="<?= $report['reporter_photo'] ? '../uploads/' . $report['reporter_photo'] : 'https://via.placeholder.com/30' ?>"
                                                            class="rounded-circle me-2"
                                                            style="width:30px;height:30px;object-fit:cover;">
                                                        <div>
                                                            <strong>
                                                                <?= htmlspecialchars($report['reporter_nickname']) ?>
                                                            </strong>
                                                            <br><small class="text-muted">
                                                                <?= htmlspecialchars($report['reporter_email']) ?>
                                                            </small>
                                                        </div>
                                                    </div>
                                                </td>
                                                <td>
                                                    <div class="d-flex align-items-center">
                                                        <img src="<?= $report['reported_photo'] ? '../uploads/' . $report['reported_photo'] : 'https://via.placeholder.com/30' ?>"
                                                            class="rounded-circle me-2"
                                                            style="width:30px;height:30px;object-fit:cover;">
                                                        <div>
                                                            <strong>
                                                                <?= htmlspecialchars($report['reported_nickname']) ?>
                                                            </strong>
                                                            <?php if ($report['reported_is_banned']): ?>
                                                                <span class="badge bg-danger">Yasaklı</span>
                                                            <?php endif; ?>
                                                            <br><small class="text-muted">
                                                                <?= htmlspecialchars($report['reported_email']) ?>
                                                            </small>
                                                        </div>
                                                    </div>
                                                </td>
                                                <td>
                                                    <span class="badge bg-secondary">
                                                        <?= htmlspecialchars($report['reason']) ?>
                                                    </span>
                                                    <?php if ($report['admin_notes']): ?>
                                                        <br><small class="text-muted mt-1">Not:
                                                            <?= htmlspecialchars($report['admin_notes']) ?>
                                                        </small>
                                                    <?php endif; ?>
                                                </td>
                                                <td>
                                                    <?php
                                                    $statusLabels = ['pending' => 'Bekleyen', 'reviewed' => 'İncelenen', 'resolved' => 'Çözümlenen'];
                                                    $statusColors = ['pending' => 'warning', 'reviewed' => 'info', 'resolved' => 'success'];
                                                    ?>
                                                    <span class="badge bg-<?= $statusColors[$report['status']] ?>">
                                                        <?= $statusLabels[$report['status']] ?>
                                                    </span>
                                                </td>
                                                <td>
                                                    <?= date('d.m.Y H:i', strtotime($report['created_at'])) ?>
                                                </td>
                                                <td>
                                                    <?php if ($report['status'] !== 'resolved'): ?>
                                                        <div class="btn-group btn-group-sm">
                                                            <!-- İncele -->
                                                            <button type="button" class="btn btn-outline-info"
                                                                data-bs-toggle="modal"
                                                                data-bs-target="#reviewModal<?= $report['id'] ?>">
                                                                <i class="bi bi-eye"></i>
                                                            </button>

                                                            <!-- Yasakla -->
                                                            <?php if (!$report['reported_is_banned']): ?>
                                                                <button type="button" class="btn btn-outline-danger"
                                                                    data-bs-toggle="modal"
                                                                    data-bs-target="#banModal<?= $report['id'] ?>">
                                                                    <i class="bi bi-slash-circle"></i>
                                                                </button>
                                                            <?php endif; ?>
                                                        </div>

                                                        <!-- İncele Modal -->
                                                        <div class="modal fade" id="reviewModal<?= $report['id'] ?>" tabindex="-1">
                                                            <div class="modal-dialog">
                                                                <div class="modal-content">
                                                                    <form method="POST">
                                                                        <input type="hidden" name="report_id"
                                                                            value="<?= $report['id'] ?>">
                                                                        <div class="modal-header">
                                                                            <h5 class="modal-title">Raporu İncele - #
                                                                                <?= $report['id'] ?>
                                                                            </h5>
                                                                            <button type="button" class="btn-close"
                                                                                data-bs-dismiss="modal"></button>
                                                                        </div>
                                                                        <div class="modal-body">
                                                                            <p><strong>Raporlayan:</strong>
                                                                                <?= htmlspecialchars($report['reporter_nickname']) ?>
                                                                            </p>
                                                                            <p><strong>Raporlanan:</strong>
                                                                                <?= htmlspecialchars($report['reported_nickname']) ?>
                                                                            </p>
                                                                            <p><strong>Sebep:</strong>
                                                                                <?= htmlspecialchars($report['reason']) ?>
                                                                            </p>
                                                                            <hr>
                                                                            <div class="mb-3">
                                                                                <label class="form-label">Admin Notu</label>
                                                                                <textarea name="admin_notes" class="form-control"
                                                                                    rows="3"
                                                                                    placeholder="İnceleme notunuzu yazın..."><?= htmlspecialchars($report['admin_notes'] ?? '') ?></textarea>
                                                                            </div>
                                                                        </div>
                                                                        <div class="modal-footer">
                                                                            <button type="button" class="btn btn-secondary"
                                                                                data-bs-dismiss="modal">İptal</button>
                                                                            <button type="submit" name="mark_reviewed"
                                                                                class="btn btn-info">İncelendi</button>
                                                                            <button type="submit" name="mark_resolved"
                                                                                class="btn btn-success">Çözümlendi</button>
                                                                        </div>
                                                                    </form>
                                                                </div>
                                                            </div>
                                                        </div>

                                                        <!-- Yasakla Modal -->
                                                        <div class="modal fade" id="banModal<?= $report['id'] ?>" tabindex="-1">
                                                            <div class="modal-dialog">
                                                                <div class="modal-content">
                                                                    <form method="POST">
                                                                        <input type="hidden" name="report_id"
                                                                            value="<?= $report['id'] ?>">
                                                                        <input type="hidden" name="user_id"
                                                                            value="<?= $report['reported_id'] ?>">
                                                                        <div class="modal-header bg-danger text-white">
                                                                            <h5 class="modal-title">Kullanıcıyı Yasakla</h5>
                                                                            <button type="button" class="btn-close btn-close-white"
                                                                                data-bs-dismiss="modal"></button>
                                                                        </div>
                                                                        <div class="modal-body">
                                                                            <p class="text-danger fw-bold">
                                                                                <i class="bi bi-exclamation-triangle"></i>
                                                                                "
                                                                                <?= htmlspecialchars($report['reported_nickname']) ?>"
                                                                                kullanıcısını yasaklamak istediğinize emin misiniz?
                                                                            </p>
                                                                            <p class="text-muted">
                                                                                Bu kullanıcı artık giriş yapamayacak ve tüm
                                                                                işlevleri devre dışı kalacaktır.
                                                                            </p>
                                                                        </div>
                                                                        <div class="modal-footer">
                                                                            <button type="button" class="btn btn-secondary"
                                                                                data-bs-dismiss="modal">İptal</button>
                                                                            <button type="submit" name="ban_user"
                                                                                class="btn btn-danger">Yasakla</button>
                                                                        </div>
                                                                    </form>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    <?php else: ?>
                                                        <span class="text-muted">-</span>
                                                    <?php endif; ?>
                                                </td>
                                            </tr>
                                        <?php endforeach; ?>
                                    </tbody>
                                </table>
                            </div>

                            <!-- Pagination -->
                            <?php if ($totalPages > 1): ?>
                                <nav class="mt-3">
                                    <ul class="pagination justify-content-center">
                                        <?php for ($i = 1; $i <= $totalPages; $i++): ?>
                                            <li class="page-item <?= $i === $page ? 'active' : '' ?>">
                                                <a class="page-link"
                                                    href="?page=<?= $i ?>&search=<?= urlencode($search) ?>&status=<?= $status ?>">
                                                    <?= $i ?>
                                                </a>
                                            </li>
                                        <?php endfor; ?>
                                    </ul>
                                </nav>
                            <?php endif; ?>
                        <?php endif; ?>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>

</html>