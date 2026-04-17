<?php
/**
 * DatingTP - Ülke Yönetimi (Superadmin Only)
 */
require_once 'auth_check.php';

// Sadece superadmin erişebilir
if (!isset($_SESSION['admin_type']) || $_SESSION['admin_type'] !== 'superadmin') {
    header('Location: dashboard.php');
    exit;
}

$message = '';
$error = '';

// Ülke ekleme
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_country'])) {
    $code = strtoupper(trim($_POST['code']));
    $name = trim($_POST['name']);
    $nameTr = trim($_POST['name_tr']);
    $sortOrder = (int) $_POST['sort_order'];

    if (strlen($code) < 2 || strlen($code) > 3) {
        $error = 'Ülke kodu 2-3 karakter olmalı';
    } elseif (empty($name) || empty($nameTr)) {
        $error = 'Ülke adları boş olamaz';
    } else {
        try {
            $db->query(
                "INSERT INTO countries (code, name, name_tr, sort_order) VALUES (?, ?, ?, ?)",
                [$code, $name, $nameTr, $sortOrder]
            );
            $message = 'Ülke eklendi';
        } catch (Exception $e) {
            $error = 'Bu ülke kodu zaten var';
        }
    }
}

// Ülke güncelleme
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_country'])) {
    $id = (int) $_POST['id'];
    $name = trim($_POST['name']);
    $nameTr = trim($_POST['name_tr']);
    $sortOrder = (int) $_POST['sort_order'];
    $isActive = isset($_POST['is_active']) ? 1 : 0;

    $db->query(
        "UPDATE countries SET name = ?, name_tr = ?, sort_order = ?, is_active = ? WHERE id = ?",
        [$name, $nameTr, $sortOrder, $isActive, $id]
    );
    $message = 'Ülke güncellendi';
}

// Ülke silme
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['delete_country'])) {
    $id = (int) $_POST['id'];

    // Kullanıcı kontrolü
    $userCount = $db->query("SELECT COUNT(*) as c FROM users WHERE country_id = ?", [$id])->fetch()['c'];

    if ($userCount > 0) {
        $error = "Bu ülkeye kayıtlı $userCount kullanıcı var, silinemez";
    } else {
        $db->query("DELETE FROM countries WHERE id = ?", [$id]);
        $message = 'Ülke silindi';
    }
}

// Ülkeleri getir
$countries = $db->query("
    SELECT c.*, 
           (SELECT COUNT(*) FROM users WHERE country_id = c.id) as user_count
    FROM countries c
    ORDER BY c.sort_order, c.name_tr
")->fetchAll();
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ülke Yönetimi - DatingTP Admin</title>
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
                    <i class="bi bi-globe text-primary"></i> Ülke Yönetimi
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

                <div class="row">
                    <!-- Ülke Ekle -->
                    <div class="col-md-4">
                        <div class="card">
                            <div class="card-header bg-primary text-white">
                                <i class="bi bi-plus-circle"></i> Yeni Ülke Ekle
                            </div>
                            <div class="card-body">
                                <form method="POST">
                                    <div class="mb-3">
                                        <label class="form-label">Ülke Kodu</label>
                                        <input type="text" name="code" class="form-control" maxlength="3"
                                            placeholder="TR" required>
                                        <small class="text-muted">2-3 karakter (ISO kodu)</small>
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label">İngilizce Adı</label>
                                        <input type="text" name="name" class="form-control" placeholder="Turkey"
                                            required>
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label">Türkçe Adı</label>
                                        <input type="text" name="name_tr" class="form-control" placeholder="Türkiye"
                                            required>
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label">Sıralama</label>
                                        <input type="number" name="sort_order" class="form-control" value="0" min="0">
                                    </div>
                                    <button type="submit" name="add_country" class="btn btn-primary w-100">
                                        <i class="bi bi-plus"></i> Ekle
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>

                    <!-- Ülke Listesi -->
                    <div class="col-md-8">
                        <div class="card">
                            <div class="card-header">
                                <i class="bi bi-list"></i> Ülkeler (
                                <?= count($countries) ?>)
                            </div>
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table table-hover">
                                        <thead>
                                            <tr>
                                                <th>Kod</th>
                                                <th>Türkçe Ad</th>
                                                <th>İngilizce Ad</th>
                                                <th>Sıra</th>
                                                <th>Kullanıcı</th>
                                                <th>Durum</th>
                                                <th>İşlemler</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <?php foreach ($countries as $country): ?>
                                                <tr>
                                                    <td><span class="badge bg-secondary">
                                                            <?= $country['code'] ?>
                                                        </span></td>
                                                    <td>
                                                        <?= htmlspecialchars($country['name_tr']) ?>
                                                    </td>
                                                    <td>
                                                        <?= htmlspecialchars($country['name']) ?>
                                                    </td>
                                                    <td>
                                                        <?= $country['sort_order'] ?>
                                                    </td>
                                                    <td>
                                                        <span class="badge bg-info">
                                                            <?= $country['user_count'] ?>
                                                        </span>
                                                    </td>
                                                    <td>
                                                        <?php if ($country['is_active']): ?>
                                                            <span class="badge bg-success">Aktif</span>
                                                        <?php else: ?>
                                                            <span class="badge bg-danger">Pasif</span>
                                                        <?php endif; ?>
                                                    </td>
                                                    <td>
                                                        <div class="btn-group btn-group-sm">
                                                            <button type="button" class="btn btn-outline-primary"
                                                                data-bs-toggle="modal"
                                                                data-bs-target="#editModal<?= $country['id'] ?>">
                                                                <i class="bi bi-pencil"></i>
                                                            </button>
                                                            <?php if ($country['user_count'] == 0): ?>
                                                                <form method="POST" style="display:inline;"
                                                                    onsubmit="return confirm('Silmek istediğinize emin misiniz?')">
                                                                    <input type="hidden" name="id"
                                                                        value="<?= $country['id'] ?>">
                                                                    <button type="submit" name="delete_country"
                                                                        class="btn btn-outline-danger">
                                                                        <i class="bi bi-trash"></i>
                                                                    </button>
                                                                </form>
                                                            <?php endif; ?>
                                                        </div>

                                                        <!-- Edit Modal -->
                                                        <div class="modal fade" id="editModal<?= $country['id'] ?>"
                                                            tabindex="-1">
                                                            <div class="modal-dialog">
                                                                <div class="modal-content">
                                                                    <form method="POST">
                                                                        <input type="hidden" name="id"
                                                                            value="<?= $country['id'] ?>">
                                                                        <div class="modal-header">
                                                                            <h5 class="modal-title">Ülke Düzenle</h5>
                                                                            <button type="button" class="btn-close"
                                                                                data-bs-dismiss="modal"></button>
                                                                        </div>
                                                                        <div class="modal-body">
                                                                            <div class="mb-3">
                                                                                <label class="form-label">Kod</label>
                                                                                <input type="text" class="form-control"
                                                                                    value="<?= $country['code'] ?>"
                                                                                    disabled>
                                                                            </div>
                                                                            <div class="mb-3">
                                                                                <label class="form-label">İngilizce
                                                                                    Adı</label>
                                                                                <input type="text" name="name"
                                                                                    class="form-control"
                                                                                    value="<?= htmlspecialchars($country['name']) ?>"
                                                                                    required>
                                                                            </div>
                                                                            <div class="mb-3">
                                                                                <label class="form-label">Türkçe Adı</label>
                                                                                <input type="text" name="name_tr"
                                                                                    class="form-control"
                                                                                    value="<?= htmlspecialchars($country['name_tr']) ?>"
                                                                                    required>
                                                                            </div>
                                                                            <div class="mb-3">
                                                                                <label class="form-label">Sıralama</label>
                                                                                <input type="number" name="sort_order"
                                                                                    class="form-control"
                                                                                    value="<?= $country['sort_order'] ?>"
                                                                                    min="0">
                                                                            </div>
                                                                            <div class="form-check">
                                                                                <input type="checkbox" name="is_active"
                                                                                    class="form-check-input"
                                                                                    id="active<?= $country['id'] ?>"
                                                                                    <?= $country['is_active'] ? 'checked' : '' ?>>
                                                                                <label class="form-check-label"
                                                                                    for="active<?= $country['id'] ?>">
                                                                                    Aktif
                                                                                </label>
                                                                            </div>
                                                                        </div>
                                                                        <div class="modal-footer">
                                                                            <button type="button" class="btn btn-secondary"
                                                                                data-bs-dismiss="modal">İptal</button>
                                                                            <button type="submit" name="update_country"
                                                                                class="btn btn-primary">Kaydet</button>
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