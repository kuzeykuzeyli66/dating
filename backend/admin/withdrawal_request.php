<?php
/**
 * DatingTP - Çekim Talebi (Admin)
 * Adminlerin çekim talebi oluşturması
 */
require_once 'auth_check.php';

// Admin mi kontrol
if ($_SESSION['admin_type'] !== 'admin') {
    header('Location: dashboard.php');
    exit;
}

$adminId = $_SESSION['admin_id'];
$message = '';
$error = '';

// Admin limit bilgilerini al veya oluştur
$limits = $db->query("SELECT * FROM admin_withdrawal_limits WHERE admin_id = ?", [$adminId])->fetch();

if (!$limits) {
    // Varsayılan limit al
    try {
        $defaultLimit = $db->query("SELECT setting_value FROM settings WHERE setting_key = 'default_withdrawal_limit'")->fetch()['setting_value'] ?? 1000;
    } catch (Exception $e) {
        $defaultLimit = 1000;
    }

    $db->query("
        INSERT INTO admin_withdrawal_limits (admin_id, min_credits_to_withdraw, current_earned_credits)
        VALUES (?, ?, 0)
    ", [$adminId, $defaultLimit]);

    $limits = $db->query("SELECT * FROM admin_withdrawal_limits WHERE admin_id = ?", [$adminId])->fetch();
}

// Kredi-TL oranı
try {
    $creditToTL = $db->query("SELECT setting_value FROM settings WHERE setting_key = 'credit_to_currency_rate'")->fetch()['setting_value'] ?? 0.10;
} catch (Exception $e) {
    $creditToTL = 0.10;
}

// Bekleyen talep var mı (sadece pending durumunda yeni talep engellensin)
$pendingRequest = $db->query("
    SELECT * FROM withdrawal_requests 
    WHERE admin_id = ? AND status = 'pending'
    ORDER BY created_at DESC LIMIT 1
", [$adminId])->fetch();

// Çekim talebi gönder
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['submit_request'])) {
    if ($pendingRequest) {
        $error = 'Zaten bekleyen veya onaylı bir talebiniz var';
    } elseif ($limits['current_earned_credits'] < $limits['min_credits_to_withdraw']) {
        $error = "Minimum çekim limiti: {$limits['min_credits_to_withdraw']} kredi. Şu an: {$limits['current_earned_credits']} kredi";
    } else {
        $paymentMethod = $_POST['payment_method'];
        $creditsAmount = $limits['current_earned_credits']; // Tümünü çek
        $adminNote = trim($_POST['admin_note'] ?? '');

        // Ödeme detayları
        if ($paymentMethod === 'iban') {
            $paymentDetails = json_encode([
                'bank_name' => trim($_POST['bank_name']),
                'iban' => strtoupper(str_replace(' ', '', $_POST['iban'])),
                'account_holder' => trim($_POST['account_holder']),
            ]);

            // IBAN validasyonu
            if (strlen(str_replace(' ', '', $_POST['iban'])) !== 26) {
                $error = 'Geçersiz IBAN formatı';
            }
        } else {
            $paymentDetails = json_encode([
                'network' => $_POST['crypto_network'],
                'address' => trim($_POST['crypto_address']),
            ]);

            if (empty($_POST['crypto_address'])) {
                $error = 'Kripto adresi gerekli';
            }
        }

        if (!$error) {
            // IBAN/Kripto bilgilerini kaydet
            if ($paymentMethod === 'iban') {
                $db->query("
                    UPDATE admin_withdrawal_limits 
                    SET iban = ?
                    WHERE admin_id = ?
                ", [strtoupper(str_replace(' ', '', $_POST['iban'])), $adminId]);
            } else {
                $db->query("
                    UPDATE admin_withdrawal_limits 
                    SET crypto_address = ?, crypto_network = ?
                    WHERE admin_id = ?
                ", [trim($_POST['crypto_address']), $_POST['crypto_network'], $adminId]);
            }

            // Talep oluştur - schema.sql'deki sütun isimleri
            $db->query("
                INSERT INTO withdrawal_requests 
                (admin_id, credits_withdrawn, amount, method, account_info)
                VALUES (?, ?, ?, ?, ?)
            ", [
                $adminId,
                $creditsAmount,
                $creditsAmount * $creditToTL,
                $paymentMethod,
                $paymentDetails
            ]);

            // Krediyi sıfırla (çekildi olarak işaretle)
            $db->query("
                UPDATE admin_withdrawal_limits 
                SET current_earned_credits = 0
                WHERE admin_id = ?
            ", [$adminId]);

            $message = 'Çekim talebiniz oluşturuldu. Superadmin onayı bekleniyor.';

            // Sayfayı yenile
            header('Location: withdrawal_request.php?success=1');
            exit;
        }
    }
}

// Geçmiş talepler
$myRequests = $db->query("
    SELECT wr.*
    FROM withdrawal_requests wr
    WHERE wr.admin_id = ?
    ORDER BY wr.created_at DESC
    LIMIT 20
", [$adminId])->fetchAll();

// Güncel bakiye hesapla (limits tablosunu yenile)
$limits = $db->query("SELECT * FROM admin_withdrawal_limits WHERE admin_id = ?", [$adminId])->fetch();
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Çekim Talebi - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <style>
        .balance-card {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            border-radius: 16px;
        }

        .balance-card .balance-value {
            font-size: 3rem;
            font-weight: 700;
        }
    </style>
</head>

<body>
    <?php include 'includes/navbar.php'; ?>

    <div class="container-fluid">
        <div class="row">
            <?php include 'includes/sidebar.php'; ?>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 py-4">
                <?php if (isset($_GET['success'])): ?>
                    <div class="alert alert-success alert-dismissible fade show">
                        Çekim talebiniz başarıyla oluşturuldu!
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>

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

                <h1 class="h2 mb-4"><i class="bi bi-wallet2 me-2"></i>Çekim Talebi</h1>

                <div class="row">
                    <!-- Bakiye Kartı -->
                    <div class="col-md-4">
                        <div class="card balance-card mb-4">
                            <div class="card-body text-center py-5">
                                <div class="balance-value"><?= number_format($limits['current_earned_credits']) ?></div>
                                <div>Çekilebilir Kredi</div>
                                <hr style="border-color: rgba(255,255,255,0.3);">
                                <div class="d-flex justify-content-around">
                                    <div>
                                        <div class="fs-4"><?= number_format($limits['min_credits_to_withdraw']) ?></div>
                                        <small>Min. Limit</small>
                                    </div>
                                    <div>
                                        <div class="fs-4">
                                            ₺<?= number_format($limits['current_earned_credits'] * $creditToTL, 2) ?>
                                        </div>
                                        <small>TL Karşılık</small>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Toplam Çekilen -->
                        <div class="card mb-4">
                            <div class="card-body">
                                <h6><i class="bi bi-graph-up me-2"></i>Toplam Çekilen</h6>
                                <div class="fs-4 text-success"><?= number_format($limits['total_withdrawn_credits']) ?>
                                    kredi</div>
                                <small
                                    class="text-muted">₺<?= number_format($limits['total_withdrawn_credits'] * $creditToTL, 2) ?></small>
                            </div>
                        </div>
                    </div>

                    <!-- Çekim Formu -->
                    <div class="col-md-8">
                        <?php if ($pendingRequest): ?>
                            <div class="card">
                                <div class="card-header bg-warning text-dark">
                                    <i class="bi bi-hourglass-split me-2"></i>Bekleyen Talep
                                </div>
                                <div class="card-body">
                                    <div class="alert alert-warning">
                                        <strong>Durumu:</strong>
                                        <?php if ($pendingRequest['status'] === 'pending'): ?>
                                            <span class="badge bg-warning text-dark">Onay Bekliyor</span>
                                        <?php else: ?>
                                            <span class="badge bg-success">Onaylandı - Ödeme Bekliyor</span>
                                        <?php endif; ?>
                                    </div>
                                    <p><strong>Miktar:</strong> <?= number_format($pendingRequest['credits_withdrawn']) ?>
                                        kredi
                                        (₺<?= number_format($pendingRequest['amount'], 2) ?>)</p>
                                    <p><strong>Yöntem:</strong>
                                        <?= $pendingRequest['payment_method'] === 'iban' ? 'IBAN' : 'Kripto' ?></p>
                                    <p><strong>Tarih:</strong>
                                        <?= date('d.m.Y H:i', strtotime($pendingRequest['created_at'])) ?></p>
                                </div>
                            </div>
                        <?php elseif ($limits['current_earned_credits'] >= $limits['min_credits_to_withdraw']): ?>
                            <div class="card">
                                <div class="card-header bg-primary text-white">
                                    <i class="bi bi-cash-coin me-2"></i>Yeni Çekim Talebi
                                </div>
                                <div class="card-body">
                                    <form method="POST">
                                        <div class="mb-3">
                                            <label class="form-label">Ödeme Yöntemi</label>
                                            <div class="btn-group w-100" role="group">
                                                <input type="radio" class="btn-check" name="payment_method" id="method_iban"
                                                    value="iban" checked>
                                                <label class="btn btn-outline-primary" for="method_iban">
                                                    <i class="bi bi-bank me-2"></i>IBAN
                                                </label>
                                                <input type="radio" class="btn-check" name="payment_method"
                                                    id="method_crypto" value="crypto">
                                                <label class="btn btn-outline-primary" for="method_crypto">
                                                    <i class="bi bi-currency-bitcoin me-2"></i>Kripto
                                                </label>
                                            </div>
                                        </div>

                                        <!-- IBAN Detayları -->
                                        <div id="iban_details">
                                            <div class="mb-3">
                                                <label class="form-label">Banka Adı</label>
                                                <input type="text" class="form-control" name="bank_name"
                                                    placeholder="Örn: Ziraat Bankası">
                                            </div>
                                            <div class="mb-3">
                                                <label class="form-label">IBAN</label>
                                                <input type="text" class="form-control" name="iban"
                                                    placeholder="TR00 0000 0000 0000 0000 0000 00"
                                                    value="<?= htmlspecialchars($limits['iban'] ?? '') ?>">
                                            </div>
                                            <div class="mb-3">
                                                <label class="form-label">Hesap Sahibi</label>
                                                <input type="text" class="form-control" name="account_holder"
                                                    placeholder="Ad Soyad">
                                            </div>
                                        </div>

                                        <!-- Kripto Detayları -->
                                        <div id="crypto_details" style="display:none;">
                                            <div class="mb-3">
                                                <label class="form-label">Ağ</label>
                                                <select class="form-select" name="crypto_network">
                                                    <option value="TRC20" <?= ($limits['crypto_network'] ?? '') === 'TRC20' ? 'selected' : '' ?>>TRC20 (USDT)</option>
                                                    <option value="ERC20" <?= ($limits['crypto_network'] ?? '') === 'ERC20' ? 'selected' : '' ?>>ERC20 (USDT)</option>
                                                    <option value="BEP20" <?= ($limits['crypto_network'] ?? '') === 'BEP20' ? 'selected' : '' ?>>BEP20 (USDT)</option>
                                                    <option value="BTC" <?= ($limits['crypto_network'] ?? '') === 'BTC' ? 'selected' : '' ?>>Bitcoin</option>
                                                </select>
                                            </div>
                                            <div class="mb-3">
                                                <label class="form-label">Cüzdan Adresi</label>
                                                <input type="text" class="form-control" name="crypto_address"
                                                    placeholder="0x... veya T..."
                                                    value="<?= htmlspecialchars($limits['crypto_address'] ?? '') ?>">
                                            </div>
                                        </div>

                                        <div class="mb-3">
                                            <label class="form-label">Not (Opsiyonel)</label>
                                            <textarea class="form-control" name="admin_note" rows="2"></textarea>
                                        </div>

                                        <div class="alert alert-info">
                                            <i class="bi bi-info-circle me-2"></i>
                                            Çekilecek Miktar:
                                            <strong><?= number_format($limits['current_earned_credits']) ?> kredi</strong>
                                            =
                                            <strong>₺<?= number_format($limits['current_earned_credits'] * $creditToTL, 2) ?></strong>
                                        </div>

                                        <button type="submit" name="submit_request" class="btn btn-success btn-lg w-100">
                                            <i class="bi bi-send me-2"></i>Çekim Talebi Gönder
                                        </button>
                                    </form>
                                </div>
                            </div>
                        <?php else: ?>
                            <div class="card">
                                <div class="card-body text-center py-5">
                                    <i class="bi bi-lock text-muted" style="font-size: 4rem;"></i>
                                    <h4 class="mt-3">Çekim Limiti Dolmadı</h4>
                                    <p class="text-muted">
                                        Çekim yapabilmek için en az
                                        <strong><?= number_format($limits['min_credits_to_withdraw']) ?></strong> kredi
                                        kazanmalısınız.
                                    </p>
                                    <p>
                                        Şu anki bakiyeniz:
                                        <strong><?= number_format($limits['current_earned_credits']) ?></strong> kredi
                                    </p>
                                    <p>
                                        Kalan:
                                        <strong><?= number_format($limits['min_credits_to_withdraw'] - $limits['current_earned_credits']) ?></strong>
                                        kredi
                                    </p>
                                </div>
                            </div>
                        <?php endif; ?>

                        <!-- Geçmiş Talepler -->
                        <div class="card mt-4">
                            <div class="card-header">
                                <i class="bi bi-clock-history me-2"></i>Geçmiş Taleplerim
                            </div>
                            <div class="card-body">
                                <table class="table table-sm">
                                    <thead>
                                        <tr>
                                            <th>Tarih</th>
                                            <th>Kredi</th>
                                            <th>TL</th>
                                            <th>Durum</th>
                                            <th>Not</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($myRequests as $req): ?>
                                            <tr>
                                                <td><?= date('d.m.Y', strtotime($req['created_at'])) ?></td>
                                                <td><?= number_format($req['credits_withdrawn']) ?></td>
                                                <td>₺<?= number_format($req['amount'], 2) ?></td>
                                                <td>
                                                    <?php
                                                    switch ($req['status']) {
                                                        case 'pending':
                                                            echo '<span class="badge bg-warning text-dark">Bekliyor</span>';
                                                            break;
                                                        case 'approved':
                                                            echo '<span class="badge bg-info">Onaylandı</span>';
                                                            break;
                                                        case 'paid':
                                                            echo '<span class="badge bg-success">Ödendi</span>';
                                                            break;
                                                        case 'rejected':
                                                            echo '<span class="badge bg-danger">Reddedildi</span>';
                                                            break;
                                                    }
                                                    ?>
                                                </td>
                                                <td><?= htmlspecialchars($req['rejection_reason'] ?? '-') ?></td>
                                            </tr>
                                        <?php endforeach; ?>
                                        <?php if (empty($myRequests)): ?>
                                            <tr>
                                                <td colspan="5" class="text-center text-muted">Henüz talep yok</td>
                                            </tr>
                                        <?php endif; ?>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Ödeme yöntemi değişince formları göster/gizle
        document.querySelectorAll('input[name="payment_method"]').forEach(radio => {
            radio.addEventListener('change', function () {
                document.getElementById('iban_details').style.display = this.value === 'iban' ? 'block' : 'none';
                document.getElementById('crypto_details').style.display = this.value === 'crypto' ? 'block' : 'none';
            });
        });
    </script>
</body>

</html>