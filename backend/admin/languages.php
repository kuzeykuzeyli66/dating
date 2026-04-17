<?php
/**
 * DatingTP - Admin Dil Yönetimi
 * Dil ekleme, düzenleme, silme ve çeviri yönetimi
 */
require_once 'auth_check.php';

$action = $_GET['action'] ?? 'list';
$languageId = $_GET['id'] ?? null;

// Yeni dil ekle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_language'])) {
    $code = trim($_POST['code']);
    $name = trim($_POST['name']);
    $nativeName = trim($_POST['native_name']);
    $direction = $_POST['direction'] ?? 'ltr';
    $isActive = isset($_POST['is_active']) ? 1 : 0;
    $isDefault = isset($_POST['is_default']) ? 1 : 0;

    if (!empty($code) && !empty($name) && !empty($nativeName)) {
        // Kod benzersiz mi?
        $exists = $db->query("SELECT id FROM languages WHERE code = ?", [$code])->fetch();
        if (!$exists) {
            // Default yapılacaksa diğerlerini kaldır
            if ($isDefault) {
                $db->query("UPDATE languages SET is_default = 0");
            }

            $maxSort = $db->query("SELECT MAX(sort_order) as max FROM languages")->fetch();
            $sortOrder = ($maxSort['max'] ?? 0) + 1;

            $db->query("
                INSERT INTO languages (code, name, native_name, direction, is_active, is_default, sort_order, created_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, NOW())
            ", [$code, $name, $nativeName, $direction, $isActive, $isDefault, $sortOrder]);

            header("Location: languages.php?success=added");
            exit;
        } else {
            $error = "Bu dil kodu zaten mevcut";
        }
    }
}

// Dil güncelle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_language'])) {
    $id = (int) $_POST['id'];
    $name = trim($_POST['name']);
    $nativeName = trim($_POST['native_name']);
    $direction = $_POST['direction'] ?? 'ltr';
    $isActive = isset($_POST['is_active']) ? 1 : 0;
    $isDefault = isset($_POST['is_default']) ? 1 : 0;

    // Default yapılacaksa diğerlerini kaldır
    if ($isDefault) {
        $db->query("UPDATE languages SET is_default = 0");
    }

    $db->query("
        UPDATE languages 
        SET name = ?, native_name = ?, direction = ?, is_active = ?, is_default = ?
        WHERE id = ?
    ", [$name, $nativeName, $direction, $isActive, $isDefault, $id]);

    header("Location: languages.php?success=updated");
    exit;
}

// Dil sil
if (isset($_GET['delete'])) {
    $id = (int) $_GET['delete'];
    $lang = $db->query("SELECT * FROM languages WHERE id = ?", [$id])->fetch();

    if ($lang && !$lang['is_default']) {
        $db->query("DELETE FROM translations WHERE language_code = ?", [$lang['code']]);
        $db->query("DELETE FROM languages WHERE id = ?", [$id]);
    }

    header("Location: languages.php?success=deleted");
    exit;
}

// Çeviri ekle/güncelle
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['save_translation'])) {
    $langId = (int) $_POST['language_id'];
    $key = trim($_POST['translation_key']);
    $value = trim($_POST['translation_value']);

    $lang = $db->query("SELECT code FROM languages WHERE id = ?", [$langId])->fetch();

    if ($lang && !empty($key) && !empty($value)) {
        $existing = $db->query(
            "SELECT id FROM translations WHERE language_code = ? AND translation_key = ?",
            [$lang['code'], $key]
        )->fetch();

        if ($existing) {
            $db->query(
                "UPDATE translations SET translation_value = ?, updated_at = NOW() WHERE id = ?",
                [$value, $existing['id']]
            );
        } else {
            $db->query(
                "INSERT INTO translations (language_code, translation_key, translation_value, created_at, updated_at) VALUES (?, ?, ?, NOW(), NOW())",
                [$lang['code'], $key, $value]
            );
        }

        header("Location: languages.php?action=translations&id=$langId&success=saved");
        exit;
    }
}

// Çeviri sil
if (isset($_GET['delete_translation'])) {
    $transId = (int) $_GET['delete_translation'];
    $langId = (int) $_GET['id'];

    $db->query("DELETE FROM translations WHERE id = ?", [$transId]);

    header("Location: languages.php?action=translations&id=$langId&success=deleted");
    exit;
}

// Tüm diller
$languages = $db->query("
    SELECT l.*, 
           (SELECT COUNT(*) FROM translations WHERE language_code = l.code) as translation_count
    FROM languages l
    ORDER BY l.sort_order ASC, l.name ASC
")->fetchAll();

// Aktif dil ve çevirileri (translations sayfası için)
$activeLanguage = null;
$translations = [];

if ($action === 'translations' && $languageId) {
    $activeLanguage = $db->query("SELECT * FROM languages WHERE id = ?", [$languageId])->fetch();

    if ($activeLanguage) {
        $translations = $db->query("
            SELECT * FROM translations 
            WHERE language_code = ?
            ORDER BY translation_key ASC
        ", [$activeLanguage['code']])->fetchAll();
    }
}
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dil Yönetimi - DatingTP Admin</title>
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
                <?php if (isset($_GET['success'])): ?>
                    <div class="alert alert-success alert-dismissible fade show">
                        <?php
                        switch ($_GET['success']) {
                            case 'added':
                                echo 'Dil başarıyla eklendi.';
                                break;
                            case 'updated':
                                echo 'Dil başarıyla güncellendi.';
                                break;
                            case 'deleted':
                                echo 'Silme işlemi başarılı.';
                                break;
                            case 'saved':
                                echo 'Çeviri kaydedildi.';
                                break;
                        }
                        ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

                <?php if ($action === 'translations' && $activeLanguage): ?>
                    <!-- Çeviri Yönetimi -->
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <div>
                            <a href="languages.php" class="btn btn-outline-secondary btn-sm">
                                <i class="bi bi-arrow-left"></i> Geri
                            </a>
                            <h4 class="d-inline ms-3">
                                <?= htmlspecialchars($activeLanguage['name']) ?>
                                (<?= htmlspecialchars($activeLanguage['code']) ?>) - Çeviriler
                            </h4>
                        </div>
                        <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addTranslationModal">
                            <i class="bi bi-plus-lg"></i> Çeviri Ekle
                        </button>
                    </div>

                    <div class="card">
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Anahtar (Key)</th>
                                            <th>Değer (Value)</th>
                                            <th>Son Güncelleme</th>
                                            <th width="100">İşlem</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php if (empty($translations)): ?>
                                            <tr>
                                                <td colspan="4" class="text-center text-muted py-4">
                                                    Henüz çeviri eklenmemiş
                                                </td>
                                            </tr>
                                        <?php else: ?>
                                            <?php foreach ($translations as $trans): ?>
                                                <tr>
                                                    <td><code><?= htmlspecialchars($trans['translation_key']) ?></code></td>
                                                    <td><?= htmlspecialchars($trans['translation_value']) ?></td>
                                                    <td><?= date('d.m.Y H:i', strtotime($trans['updated_at'])) ?></td>
                                                    <td>
                                                        <button class="btn btn-sm btn-outline-primary edit-translation"
                                                            data-id="<?= $trans['id'] ?>"
                                                            data-key="<?= htmlspecialchars($trans['translation_key']) ?>"
                                                            data-value="<?= htmlspecialchars($trans['translation_value']) ?>">
                                                            <i class="bi bi-pencil"></i>
                                                        </button>
                                                        <a href="languages.php?action=translations&id=<?= $languageId ?>&delete_translation=<?= $trans['id'] ?>"
                                                            class="btn btn-sm btn-outline-danger"
                                                            onclick="return confirm('Silmek istediğinize emin misiniz?')">
                                                            <i class="bi bi-trash"></i>
                                                        </a>
                                                    </td>
                                                </tr>
                                            <?php endforeach; ?>
                                        <?php endif; ?>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- Çeviri Ekle Modal -->
                    <div class="modal fade" id="addTranslationModal" tabindex="-1">
                        <div class="modal-dialog">
                            <div class="modal-content">
                                <form method="POST">
                                    <div class="modal-header">
                                        <h5 class="modal-title">Çeviri Ekle/Düzenle</h5>
                                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                    </div>
                                    <div class="modal-body">
                                        <input type="hidden" name="language_id" value="<?= $languageId ?>">
                                        <div class="mb-3">
                                            <label class="form-label">Anahtar (Key)</label>
                                            <input type="text" name="translation_key" id="translationKey"
                                                class="form-control" placeholder="home.welcome" required>
                                            <small class="text-muted">Örn: home.welcome, button.submit,
                                                error.required</small>
                                        </div>
                                        <div class="mb-3">
                                            <label class="form-label">Değer (Value)</label>
                                            <textarea name="translation_value" id="translationValue" class="form-control"
                                                rows="3" required></textarea>
                                        </div>
                                    </div>
                                    <div class="modal-footer">
                                        <button type="button" class="btn btn-secondary"
                                            data-bs-dismiss="modal">İptal</button>
                                        <button type="submit" name="save_translation"
                                            class="btn btn-primary">Kaydet</button>
                                    </div>
                                </form>
                            </div>
                        </div>
                    </div>

                <?php else: ?>
                    <!-- Dil Listesi -->
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h4>Dil Yönetimi</h4>
                        <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addLanguageModal">
                            <i class="bi bi-plus-lg"></i> Yeni Dil Ekle
                        </button>
                    </div>

                    <div class="card">
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Kod</th>
                                            <th>İsim</th>
                                            <th>Yerel İsim</th>
                                            <th>Yön</th>
                                            <th>Çeviri</th>
                                            <th>Durum</th>
                                            <th width="180">İşlemler</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php if (empty($languages)): ?>
                                            <tr>
                                                <td colspan="7" class="text-center text-muted py-4">
                                                    Henüz dil eklenmemiş
                                                </td>
                                            </tr>
                                        <?php else: ?>
                                            <?php foreach ($languages as $lang): ?>
                                                <tr>
                                                    <td><code><?= htmlspecialchars($lang['code']) ?></code></td>
                                                    <td><?= htmlspecialchars($lang['name']) ?></td>
                                                    <td><?= htmlspecialchars($lang['native_name']) ?></td>
                                                    <td>
                                                        <span
                                                            class="badge bg-<?= $lang['direction'] === 'rtl' ? 'warning' : 'secondary' ?>">
                                                            <?= strtoupper($lang['direction']) ?>
                                                        </span>
                                                    </td>
                                                    <td>
                                                        <span class="badge bg-info"><?= $lang['translation_count'] ?></span>
                                                    </td>
                                                    <td>
                                                        <?php if ($lang['is_default']): ?>
                                                            <span class="badge bg-primary">Varsayılan</span>
                                                        <?php endif; ?>
                                                        <?php if ($lang['is_active']): ?>
                                                            <span class="badge bg-success">Aktif</span>
                                                        <?php else: ?>
                                                            <span class="badge bg-secondary">Pasif</span>
                                                        <?php endif; ?>
                                                    </td>
                                                    <td>
                                                        <a href="languages.php?action=translations&id=<?= $lang['id'] ?>"
                                                            class="btn btn-sm btn-outline-info">
                                                            <i class="bi bi-translate"></i> Çeviriler
                                                        </a>
                                                        <button class="btn btn-sm btn-outline-primary edit-language"
                                                            data-id="<?= $lang['id'] ?>"
                                                            data-code="<?= htmlspecialchars($lang['code']) ?>"
                                                            data-name="<?= htmlspecialchars($lang['name']) ?>"
                                                            data-native="<?= htmlspecialchars($lang['native_name']) ?>"
                                                            data-direction="<?= $lang['direction'] ?>"
                                                            data-active="<?= $lang['is_active'] ?>"
                                                            data-default="<?= $lang['is_default'] ?>">
                                                            <i class="bi bi-pencil"></i>
                                                        </button>
                                                        <?php if (!$lang['is_default']): ?>
                                                            <a href="languages.php?delete=<?= $lang['id'] ?>"
                                                                class="btn btn-sm btn-outline-danger"
                                                                onclick="return confirm('Bu dili ve tüm çevirilerini silmek istediğinize emin misiniz?')">
                                                                <i class="bi bi-trash"></i>
                                                            </a>
                                                        <?php endif; ?>
                                                    </td>
                                                </tr>
                                            <?php endforeach; ?>
                                        <?php endif; ?>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- Dil Ekle Modal -->
                    <div class="modal fade" id="addLanguageModal" tabindex="-1">
                        <div class="modal-dialog">
                            <div class="modal-content">
                                <form method="POST">
                                    <div class="modal-header">
                                        <h5 class="modal-title">Yeni Dil Ekle</h5>
                                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                    </div>
                                    <div class="modal-body">
                                        <div class="row">
                                            <div class="col-md-4 mb-3">
                                                <label class="form-label">Kod *</label>
                                                <input type="text" name="code" class="form-control" placeholder="tr"
                                                    maxlength="5" required>
                                            </div>
                                            <div class="col-md-4 mb-3">
                                                <label class="form-label">İsim *</label>
                                                <input type="text" name="name" class="form-control" placeholder="Turkish"
                                                    required>
                                            </div>
                                            <div class="col-md-4 mb-3">
                                                <label class="form-label">Yerel İsim *</label>
                                                <input type="text" name="native_name" class="form-control"
                                                    placeholder="Türkçe" required>
                                            </div>
                                        </div>
                                        <div class="mb-3">
                                            <label class="form-label">Yazı Yönü</label>
                                            <select name="direction" class="form-select">
                                                <option value="ltr">Soldan Sağa (LTR)</option>
                                                <option value="rtl">Sağdan Sola (RTL)</option>
                                            </select>
                                        </div>
                                        <div class="form-check mb-2">
                                            <input type="checkbox" name="is_active" class="form-check-input" id="isActive"
                                                checked>
                                            <label class="form-check-label" for="isActive">Aktif</label>
                                        </div>
                                        <div class="form-check">
                                            <input type="checkbox" name="is_default" class="form-check-input"
                                                id="isDefault">
                                            <label class="form-check-label" for="isDefault">Varsayılan Dil</label>
                                        </div>
                                    </div>
                                    <div class="modal-footer">
                                        <button type="button" class="btn btn-secondary"
                                            data-bs-dismiss="modal">İptal</button>
                                        <button type="submit" name="add_language" class="btn btn-primary">Ekle</button>
                                    </div>
                                </form>
                            </div>
                        </div>
                    </div>

                    <!-- Dil Düzenle Modal -->
                    <div class="modal fade" id="editLanguageModal" tabindex="-1">
                        <div class="modal-dialog">
                            <div class="modal-content">
                                <form method="POST">
                                    <div class="modal-header">
                                        <h5 class="modal-title">Dil Düzenle</h5>
                                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                    </div>
                                    <div class="modal-body">
                                        <input type="hidden" name="id" id="editId">
                                        <div class="row">
                                            <div class="col-md-4 mb-3">
                                                <label class="form-label">Kod</label>
                                                <input type="text" id="editCode" class="form-control" disabled>
                                            </div>
                                            <div class="col-md-4 mb-3">
                                                <label class="form-label">İsim *</label>
                                                <input type="text" name="name" id="editName" class="form-control" required>
                                            </div>
                                            <div class="col-md-4 mb-3">
                                                <label class="form-label">Yerel İsim *</label>
                                                <input type="text" name="native_name" id="editNative" class="form-control"
                                                    required>
                                            </div>
                                        </div>
                                        <div class="mb-3">
                                            <label class="form-label">Yazı Yönü</label>
                                            <select name="direction" id="editDirection" class="form-select">
                                                <option value="ltr">Soldan Sağa (LTR)</option>
                                                <option value="rtl">Sağdan Sola (RTL)</option>
                                            </select>
                                        </div>
                                        <div class="form-check mb-2">
                                            <input type="checkbox" name="is_active" class="form-check-input"
                                                id="editIsActive">
                                            <label class="form-check-label" for="editIsActive">Aktif</label>
                                        </div>
                                        <div class="form-check">
                                            <input type="checkbox" name="is_default" class="form-check-input"
                                                id="editIsDefault">
                                            <label class="form-check-label" for="editIsDefault">Varsayılan Dil</label>
                                        </div>
                                    </div>
                                    <div class="modal-footer">
                                        <button type="button" class="btn btn-secondary"
                                            data-bs-dismiss="modal">İptal</button>
                                        <button type="submit" name="update_language"
                                            class="btn btn-primary">Güncelle</button>
                                    </div>
                                </form>
                            </div>
                        </div>
                    </div>
                <?php endif; ?>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Dil düzenleme
        document.querySelectorAll('.edit-language').forEach(btn => {
            btn.addEventListener('click', function () {
                document.getElementById('editId').value = this.dataset.id;
                document.getElementById('editCode').value = this.dataset.code;
                document.getElementById('editName').value = this.dataset.name;
                document.getElementById('editNative').value = this.dataset.native;
                document.getElementById('editDirection').value = this.dataset.direction;
                document.getElementById('editIsActive').checked = this.dataset.active == '1';
                document.getElementById('editIsDefault').checked = this.dataset.default == '1';

                new bootstrap.Modal(document.getElementById('editLanguageModal')).show();
            });
        });

        // Çeviri düzenleme
        document.querySelectorAll('.edit-translation').forEach(btn => {
            btn.addEventListener('click', function () {
                document.getElementById('translationKey').value = this.dataset.key;
                document.getElementById('translationValue').value = this.dataset.value;

                new bootstrap.Modal(document.getElementById('addTranslationModal')).show();
            });
        });
    </script>
</body>

</html>