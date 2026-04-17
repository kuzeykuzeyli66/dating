<?php
/**
 * DatingTP - Admin Yönetimi (Superadmin)
 * Admin oluşturma, düzenleme, çekim limiti belirleme
 */
require_once 'auth_check.php';

// Sadece superadmin erişebilir
if ($_SESSION['admin_type'] !== 'superadmin') {
    header('Location: dashboard.php');
    exit;
}

$message = '';
$error = '';
$editAdmin = null;

// Varsayılan çekim limiti
try {
    $defaultWithdrawalLimit = $db->query("SELECT setting_value FROM settings WHERE setting_key = 'default_withdrawal_limit'")->fetch()['setting_value'] ?? 1000;
} catch (Exception $e) {
    $defaultWithdrawalLimit = 1000;
}

// Admin oluştur
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['create_admin'])) {
    $email = strtolower(trim($_POST['email']));
    $nickname = trim($_POST['nickname']);
    $password = $_POST['password'];
    $withdrawalLimit = (int) $_POST['withdrawal_limit'];
    $canWithdraw = isset($_POST['can_withdraw']) ? 1 : 0;

    // Validasyonlar
    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $error = 'Geçersiz email formatı';
    } elseif (strlen($password) < 6) {
        $error = 'Şifre en az 6 karakter olmalı';
    } elseif (strlen($nickname) < 3) {
        $error = 'Rumuz en az 3 karakter olmalı';
    } else {
        // Email kontrolü
        $existing = $db->query("SELECT id FROM users WHERE email = ?", [$email])->fetch();
        if ($existing) {
            $error = 'Bu email zaten kayıtlı';
        } else {
            try {
                $db->beginTransaction();

                // Admin kullanıcı oluştur
                $db->query("
                    INSERT INTO users (email, password_hash, nickname, type, status, admin_created_by, admin_can_withdraw, created_at)
                    VALUES (?, ?, ?, 'admin', 1, ?, ?, NOW())
                ", [
                    $email,
                    password_hash($password, PASSWORD_BCRYPT),
                    $nickname,
                    $_SESSION['admin_id'],
                    $canWithdraw
                ]);

                $newAdminId = $db->lastInsertId();

                // Çekim limiti oluştur
                $db->query("
                    INSERT INTO admin_withdrawal_limits (admin_id, min_credits_to_withdraw, current_earned_credits)
                    VALUES (?, ?, 0)
                ", [$newAdminId, $withdrawalLimit]);

                // Online status oluştur
                $db->query("
                    INSERT INTO admin_online_status (admin_id, is_accepting_messages)
                    VALUES (?, 0)
                ", [$newAdminId]);

                $db->commit();
                $message = 'Admin başarıyla oluşturuldu';
            } catch (\Exception $e) {
                $db->rollback();
                $error = 'Hata: ' . $e->getMessage();
            }
        }
    }
}

// Admin güncelle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_admin'])) {
    $adminId = (int) $_POST['admin_id'];
    $nickname = trim($_POST['nickname']);
    $withdrawalLimit = (int) $_POST['withdrawal_limit'];
    $canWithdraw = isset($_POST['can_withdraw']) ? 1 : 0;
    $newPassword = $_POST['new_password'] ?? '';

    try {
        // Kullanıcı güncelle
        $db->query("
            UPDATE users 
            SET nickname = ?, admin_can_withdraw = ?
            WHERE id = ? AND type = 'admin'
        ", [$nickname, $canWithdraw, $adminId]);

        // Şifre güncelle
        if (!empty($newPassword) && strlen($newPassword) >= 6) {
            $db->query("
                UPDATE users SET password_hash = ? WHERE id = ?
            ", [password_hash($newPassword, PASSWORD_BCRYPT), $adminId]);
        }

        // Çekim limiti güncelle
        $db->query("
            UPDATE admin_withdrawal_limits 
            SET min_credits_to_withdraw = ?
            WHERE admin_id = ?
        ", [$withdrawalLimit, $adminId]);

        $message = 'Admin güncellendi';
    } catch (\Exception $e) {
        $error = 'Hata: ' . $e->getMessage();
    }
}

// Admin sil
if (isset($_GET['delete'])) {
    $deleteId = (int) $_GET['delete'];
    $db->query("UPDATE users SET deleted_at = NOW() WHERE id = ? AND type = 'admin'", [$deleteId]);
    $message = 'Admin silindi';
}

// Admin düzenleme
if (isset($_GET['edit'])) {
    $editId = (int) $_GET['edit'];
    $editAdmin = $db->query("
        SELECT u.*, awl.min_credits_to_withdraw, awl.current_earned_credits, awl.total_withdrawn_credits
        FROM users u
        LEFT JOIN admin_withdrawal_limits awl ON awl.admin_id = u.id
        WHERE u.id = ? AND u.type = 'admin'
    ", [$editId])->fetch();
}

// Admin listesi
$admins = $db->query("
    SELECT u.*, 
           awl.min_credits_to_withdraw, 
           awl.current_earned_credits, 
           awl.total_withdrawn_credits,
           aos.is_accepting_messages,
           aos.last_activity_at,
           creator.email as creator_email,
           (SELECT COUNT(*) FROM admin_credit_stats WHERE admin_id = u.id) as total_actions,
           (SELECT COALESCE(SUM(credits_spent), 0) FROM admin_credit_stats WHERE admin_id = u.id) as total_credits_earned
    FROM users u
    LEFT JOIN admin_withdrawal_limits awl ON awl.admin_id = u.id
    LEFT JOIN admin_online_status aos ON aos.admin_id = u.id
    LEFT JOIN users creator ON creator.id = u.admin_created_by
    WHERE u.type = 'admin' AND u.deleted_at IS NULL
    ORDER BY u.created_at DESC
")->fetchAll();
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Yönetimi - DatingTP</title>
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

                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h1 class="h2"><i class="bi bi-people-fill me-2"></i>Admin Yönetimi</h1>
                    <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#createAdminModal">
                        <i class="bi bi-plus-lg me-1"></i> Yeni Admin
                    </button>
                </div>

                <!-- Admin Listesi -->
                <div class="card">
                    <div class="card-header">
                        <i class="bi bi-list me-2"></i>Adminler (<?= count($admins) ?>)
                    </div>
                    <div class="card-body">
                        <div class="table-responsive">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th>Admin</th>
                                        <th>Email</th>
                                        <th>Durum</th>
                                        <th>Kazandığı</th>
                                        <th>Çekilen</th>
                                        <th>Limit</th>
                                        <th>İşlem Sayısı</th>
                                        <th>Oluşturan</th>
                                        <th>İşlem</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <?php foreach ($admins as $admin): ?>
                                        <tr>
                                            <td>
                                                <strong><?= htmlspecialchars($admin['nickname']) ?></strong>
                                                <?php if ($admin['is_accepting_messages']): ?>
                                                    <span class="badge bg-success ms-1">Online</span>
                                                <?php endif; ?>
                                            </td>
                                            <td><?= htmlspecialchars($admin['email']) ?></td>
                                            <td>
                                                <?php if (!($admin['is_banned'] ?? false)): ?>
                                                    <span class="badge bg-success">Aktif</span>
                                                <?php else: ?>
                                                    <span class="badge bg-danger">Pasif</span>
                                                <?php endif; ?>
                                                <?php if (!($admin['admin_can_withdraw'] ?? true)): ?>
                                                    <span class="badge bg-warning text-dark">Çekim YOK</span>
                                                <?php endif; ?>
                                            </td>
                                            <td class="text-primary">
                                                <?= number_format($admin['current_earned_credits'] ?? 0) ?>
                                            </td>
                                            <td class="text-success">
                                                <?= number_format($admin['total_withdrawn_credits'] ?? 0) ?>
                                            </td>
                                            <td><?= number_format($admin['min_credits_to_withdraw'] ?? $defaultWithdrawalLimit) ?>
                                            </td>
                                            <td><?= number_format($admin['total_actions']) ?></td>
                                            <td>
                                                <small
                                                    class="text-muted"><?= htmlspecialchars($admin['creator_email'] ?? '-') ?></small>
                                            </td>
                                            <td>
                                                <a href="?edit=<?= $admin['id'] ?>" class="btn btn-sm btn-outline-primary">
                                                    <i class="bi bi-pencil"></i>
                                                </a>
                                                <a href="admin_stats.php?admin_id=<?= $admin['id'] ?>"
                                                    class="btn btn-sm btn-outline-info">
                                                    <i class="bi bi-bar-chart"></i>
                                                </a>
                                                <a href="?delete=<?= $admin['id'] ?>" class="btn btn-sm btn-outline-danger"
                                                    onclick="return confirm('Bu admini silmek istediğinize emin misiniz?')">
                                                    <i class="bi bi-trash"></i>
                                                </a>
                                            </td>
                                        </tr>
                                    <?php endforeach; ?>
                                    <?php if (empty($admins)): ?>
                                        <tr>
                                            <td colspan="9" class="text-center text-muted py-4">Henüz admin yok</td>
                                        </tr>
                                    <?php endif; ?>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>

                <!-- Admin Düzenleme -->
                <?php if ($editAdmin): ?>
                    <div class="card mt-4">
                        <div class="card-header bg-warning text-dark">
                            <i class="bi bi-pencil me-2"></i>Admin Düzenle: <?= htmlspecialchars($editAdmin['nickname']) ?>
                        </div>
                        <div class="card-body">
                            <form method="POST">
                                <input type="hidden" name="admin_id" value="<?= $editAdmin['id'] ?>">

                                <div class="row">
                                    <div class="col-md-4">
                                        <div class="mb-3">
                                            <label class="form-label">Email</label>
                                            <input type="email" class="form-control"
                                                value="<?= htmlspecialchars($editAdmin['email']) ?>" disabled>
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="mb-3">
                                            <label class="form-label">Rumuz</label>
                                            <input type="text" class="form-control" name="nickname"
                                                value="<?= htmlspecialchars($editAdmin['nickname']) ?>" required>
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="mb-3">
                                            <label class="form-label">Yeni Şifre (opsiyonel)</label>
                                            <input type="password" class="form-control" name="new_password"
                                                placeholder="Değiştirmek için yazın">
                                        </div>
                                    </div>
                                </div>

                                <div class="row">
                                    <div class="col-md-4">
                                        <div class="mb-3">
                                            <label class="form-label">Çekim Limiti (Kredi)</label>
                                            <input type="number" class="form-control" name="withdrawal_limit"
                                                value="<?= $editAdmin['min_credits_to_withdraw'] ?? $defaultWithdrawalLimit ?>"
                                                min="100">
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="mb-3">
                                            <label class="form-label">Mevcut Bakiye</label>
                                            <input type="text" class="form-control"
                                                value="<?= number_format($editAdmin['current_earned_credits'] ?? 0) ?> kredi"
                                                disabled>
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="mb-3">
                                            <label class="form-label">Toplam Çekilen</label>
                                            <input type="text" class="form-control"
                                                value="<?= number_format($editAdmin['total_withdrawn_credits'] ?? 0) ?> kredi"
                                                disabled>
                                        </div>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <div class="form-check">
                                        <input type="checkbox" class="form-check-input" name="can_withdraw"
                                            id="edit_can_withdraw" <?= $editAdmin['admin_can_withdraw'] ? 'checked' : '' ?>>
                                        <label class="form-check-label" for="edit_can_withdraw">Çekim yapabilir</label>
                                    </div>
                                </div>

                                <button type="submit" name="update_admin" class="btn btn-success">
                                    <i class="bi bi-check me-1"></i> Güncelle
                                </button>
                                <a href="admins.php" class="btn btn-secondary">İptal</a>
                            </form>
                        </div>
                    </div>
                <?php endif; ?>
            </main>
        </div>
    </div>

    <!-- Yeni Admin Modal -->
    <div class="modal fade" id="createAdminModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <form method="POST">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="bi bi-person-plus me-2"></i>Yeni Admin Oluştur</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">Email *</label>
                            <input type="email" class="form-control" name="email" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Rumuz *</label>
                            <input type="text" class="form-control" name="nickname" required minlength="3">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Şifre *</label>
                            <input type="password" class="form-control" name="password" required minlength="6">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Çekim Limiti (Kredi)</label>
                            <input type="number" class="form-control" name="withdrawal_limit"
                                value="<?= $defaultWithdrawalLimit ?>" min="100">
                            <small class="text-muted">Bu kadar kredi kazandığında çekim yapabilir</small>
                        </div>
                        <div class="form-check">
                            <input type="checkbox" class="form-check-input" name="can_withdraw" id="can_withdraw"
                                checked>
                            <label class="form-check-label" for="can_withdraw">Çekim yapabilir</label>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">İptal</button>
                        <button type="submit" name="create_admin" class="btn btn-primary">
                            <i class="bi bi-plus-lg me-1"></i> Oluştur
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>

</html>