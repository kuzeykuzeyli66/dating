<?php
/**
 * DatingTP - Kullanıcı Yönetimi
 */
require_once 'auth_check.php';

$page = (int) ($_GET['page'] ?? 1);
$perPage = 20;
$offset = ($page - 1) * $perPage;

$search = $_GET['search'] ?? '';
$type = $_GET['type'] ?? '';
$status = $_GET['status'] ?? '';

$message = '';

// Durum güncelleme
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_status'])) {
    $userId = (int) $_POST['user_id'];
    $newStatus = (int) $_POST['status'];

    // status 1 = active (is_banned = 0), status 0 = banned (is_banned = 1)
    $isBanned = $newStatus == 0 ? 1 : 0;

    $db->query("UPDATE users SET is_banned = ? WHERE id = ?", [$isBanned, $userId]);
    $message = 'Kullanıcı durumu güncellendi';
}

// Kredi ekleme
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_credits'])) {
    $userId = (int) $_POST['user_id'];
    $amount = (int) $_POST['amount'];
    $reason = trim($_POST['reason']);

    if ($amount > 0) {
        $db->query("UPDATE users SET credits = credits + ? WHERE id = ?", [$amount, $userId]);

        $db->query("
            INSERT INTO credit_transactions (user_id, amount, balance_after, type, action, action_description, created_at)
            VALUES (?, ?, (SELECT credits FROM users WHERE id = ?), 'earn', 'admin_gift', ?, NOW())
        ", [$userId, $amount, $userId, $reason]);

        $message = "$amount kredi eklendi";
    }
}

// Filtreleme
$where = "WHERE deleted_at IS NULL";
$params = [];

if ($search) {
    $where .= " AND (nickname LIKE ? OR email LIKE ?)";
    $params[] = "%$search%";
    $params[] = "%$search%";
}

if ($type && in_array($type, ['customer', 'bot', 'admin'])) {
    $where .= " AND type = ?";
    $params[] = $type;
}

if ($status !== '' && in_array($status, ['0', '1', '2'])) {
    $where .= " AND status = ?";
    $params[] = (int) $status;
}

$users = $db->query("
    SELECT u.*, up.profile_photo,
           (SELECT COUNT(*) FROM messages WHERE sender_id = u.id) as message_count
    FROM users u
    LEFT JOIN user_profiles up ON up.user_id = u.id
    $where
    ORDER BY u.created_at DESC
    LIMIT ? OFFSET ?
", array_merge($params, [$perPage, $offset]))->fetchAll();

$total = $db->query("SELECT COUNT(*) as c FROM users $where", $params)->fetch()['c'];
$totalPages = ceil($total / $perPage);
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kullanıcılar - DatingTP Admin</title>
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
                <h1 class="h2 mb-4">Kullanıcı Yönetimi</h1>

                <?php if ($message): ?>
                    <div class="alert alert-success alert-dismissible fade show">
                        <?= htmlspecialchars($message) ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <!-- Filtreler -->
                <div class="card mb-4">
                    <div class="card-body">
                        <form method="GET" class="row g-3">
                            <div class="col-md-4">
                                <input type="text" name="search" class="form-control"
                                    placeholder="Ara (isim veya email)" value="<?= htmlspecialchars($search) ?>">
                            </div>
                            <div class="col-md-2">
                                <select name="type" class="form-select">
                                    <option value="">Tüm Tipler</option>
                                    <option value="customer" <?= $type === 'customer' ? 'selected' : '' ?>>Müşteri</option>
                                    <option value="bot" <?= $type === 'bot' ? 'selected' : '' ?>>Bot</option>
                                    <option value="admin" <?= $type === 'admin' ? 'selected' : '' ?>>Admin</option>
                                </select>
                            </div>
                            <div class="col-md-2">
                                <select name="status" class="form-select">
                                    <option value="">Tüm Durumlar</option>
                                    <option value="0" <?= $status === '0' ? 'selected' : '' ?>>Onaysız</option>
                                    <option value="1" <?= $status === '1' ? 'selected' : '' ?>>Onaylı</option>
                                    <option value="2" <?= $status === '2' ? 'selected' : '' ?>>İptal</option>
                                </select>
                            </div>
                            <div class="col-md-2">
                                <button type="submit" class="btn btn-primary w-100">Filtrele</button>
                            </div>
                        </form>
                    </div>
                </div>

                <!-- Kullanıcı Listesi -->
                <div class="card">
                    <div class="card-body">
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th></th>
                                    <th>İsim</th>
                                    <th>Email</th>
                                    <th>Tip</th>
                                    <th>Durum</th>
                                    <th>Kredi</th>
                                    <th>Kayıt</th>
                                    <th>İşlemler</th>
                                </tr>
                            </thead>
                            <tbody>
                                <?php foreach ($users as $user): ?>
                                    <tr>
                                        <td>
                                            <img src="<?= $user['profile_photo'] ? '../uploads/' . $user['profile_photo'] : 'https://via.placeholder.com/35' ?>"
                                                class="rounded-circle" style="width:35px;height:35px;object-fit:cover;">
                                        </td>
                                        <td><strong><?= htmlspecialchars($user['nickname']) ?></strong></td>
                                        <td><?= htmlspecialchars($user['email']) ?></td>
                                        <td>
                                            <?php
                                            $typeLabels = ['customer' => 'Müşteri', 'bot' => 'Bot', 'admin' => 'Admin', 'superadmin' => 'SuperAdmin'];
                                            $typeColors = ['customer' => 'primary', 'bot' => 'warning', 'admin' => 'info', 'superadmin' => 'danger'];
                                            ?>
                                            <span class="badge bg-<?= $typeColors[$user['type']] ?? 'secondary' ?>">
                                                <?= $typeLabels[$user['type']] ?? $user['type'] ?>
                                            </span>
                                        </td>
                                        <td>
                                            <?php
                                            // users tablosunda status yok, is_banned var
                                            $isBanned = $user['is_banned'] ?? 0;
                                            ?>
                                            <?php if (!$isBanned): ?>
                                                <span class="badge bg-success">Aktif</span>
                                            <?php else: ?>
                                                <span class="badge bg-danger">Yasaklı</span>
                                            <?php endif; ?>
                                        </td>
                                        <td>
                                            <span class="text-warning fw-bold"><?= number_format($user['credits']) ?></span>
                                        </td>
                                        <td><?= date('d.m.Y', strtotime($user['created_at'])) ?></td>
                                        <td>
                                            <div class="btn-group btn-group-sm">
                                                <!-- Durum Değiştir -->
                                                <button type="button" class="btn btn-outline-secondary dropdown-toggle"
                                                    data-bs-toggle="dropdown">
                                                    <i class="bi bi-gear"></i>
                                                </button>
                                                <ul class="dropdown-menu">
                                                    <li>
                                                        <form method="POST" class="dropdown-item">
                                                            <input type="hidden" name="user_id" value="<?= $user['id'] ?>">
                                                            <input type="hidden" name="status" value="1">
                                                            <button type="submit" name="update_status"
                                                                class="btn btn-link text-success p-0">
                                                                <i class="bi bi-check-circle"></i> Onayla
                                                            </button>
                                                        </form>
                                                    </li>
                                                    <li>
                                                        <form method="POST" class="dropdown-item">
                                                            <input type="hidden" name="user_id" value="<?= $user['id'] ?>">
                                                            <input type="hidden" name="status" value="2">
                                                            <button type="submit" name="update_status"
                                                                class="btn btn-link text-danger p-0">
                                                                <i class="bi bi-x-circle"></i> İptal Et
                                                            </button>
                                                        </form>
                                                    </li>
                                                </ul>

                                                <!-- Kredi Ekle -->
                                                <button type="button" class="btn btn-outline-warning" data-bs-toggle="modal"
                                                    data-bs-target="#creditModal<?= $user['id'] ?>">
                                                    <i class="bi bi-coin"></i>
                                                </button>
                                            </div>

                                            <!-- Kredi Modal -->
                                            <div class="modal fade" id="creditModal<?= $user['id'] ?>" tabindex="-1">
                                                <div class="modal-dialog">
                                                    <div class="modal-content">
                                                        <form method="POST">
                                                            <input type="hidden" name="user_id" value="<?= $user['id'] ?>">
                                                            <div class="modal-header">
                                                                <h5 class="modal-title">Kredi Ekle -
                                                                    <?= htmlspecialchars($user['nickname']) ?>
                                                                </h5>
                                                                <button type="button" class="btn-close"
                                                                    data-bs-dismiss="modal"></button>
                                                            </div>
                                                            <div class="modal-body">
                                                                <div class="mb-3">
                                                                    <label class="form-label">Miktar</label>
                                                                    <input type="number" name="amount" class="form-control"
                                                                        min="1" required>
                                                                </div>
                                                                <div class="mb-3">
                                                                    <label class="form-label">Açıklama</label>
                                                                    <input type="text" name="reason" class="form-control"
                                                                        placeholder="Admin hediyesi" required>
                                                                </div>
                                                            </div>
                                                            <div class="modal-footer">
                                                                <button type="button" class="btn btn-secondary"
                                                                    data-bs-dismiss="modal">İptal</button>
                                                                <button type="submit" name="add_credits"
                                                                    class="btn btn-warning">Ekle</button>
                                                            </div>
                                                        </form>
                                                    </div>
                                                </div>
                                            </div>
                                        </td>
                                    </tr>
                                <?php endforeach; ?>
                            </tbody>
                        </table>

                        <!-- Pagination -->
                        <?php if ($totalPages > 1): ?>
                            <nav class="mt-3">
                                <ul class="pagination justify-content-center">
                                    <?php for ($i = 1; $i <= $totalPages; $i++): ?>
                                        <li class="page-item <?= $i === $page ? 'active' : '' ?>">
                                            <a class="page-link"
                                                href="?page=<?= $i ?>&search=<?= urlencode($search) ?>&type=<?= $type ?>&status=<?= $status ?>">
                                                <?= $i ?>
                                            </a>
                                        </li>
                                    <?php endfor; ?>
                                </ul>
                            </nav>
                        <?php endif; ?>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>

</html>