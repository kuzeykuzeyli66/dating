<?php
/**
 * DatingTP - Çekim Talepleri (Sadece Superadmin)
 * Admin çekim taleplerini görüntüleme, onaylama, reddetme
 */
require_once 'auth_check.php';

// Sadece superadmin erişebilir
if ($_SESSION['admin_type'] !== 'superadmin') {
    header('Location: dashboard.php');
    exit;
}

$message = '';
$error = '';

// Talep işleme
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $requestId = (int) $_POST['request_id'];
    $action = $_POST['action'];
    $superadminNote = trim($_POST['superadmin_note'] ?? '');
    $superadminId = $_SESSION['admin_id'];

    $request = $db->query("SELECT * FROM withdrawal_requests WHERE id = ?", [$requestId])->fetch();

    if ($request && $request['status'] === 'pending') {
        if ($action === 'approve') {
            $db->query("
                UPDATE withdrawal_requests 
                SET status = 'approved', processed_by = ?, processed_at = NOW()
                WHERE id = ?
            ", [$superadminId, $requestId]);

            $message = 'Talep onaylandı';
        } elseif ($action === 'reject') {
            // Krediyi iade et
            $db->query("
                UPDATE admin_withdrawal_limits 
                SET current_earned_credits = current_earned_credits + ?
                WHERE admin_id = ?
            ", [$request['credits_withdrawn'], $request['admin_id']]);

            $db->query("
                UPDATE withdrawal_requests 
                SET status = 'rejected', processed_by = ?, rejection_reason = ?, processed_at = NOW()
                WHERE id = ?
            ", [$superadminId, $superadminNote, $requestId]);

            $message = 'Talep reddedildi, kredi iade edildi';
        } elseif ($action === 'mark_paid') {
            $db->query("
                UPDATE withdrawal_requests 
                SET status = 'paid', processed_at = NOW()
                WHERE id = ?
            ", [$requestId]);

            // Toplam çekilen güncelle
            $db->query("
                UPDATE admin_withdrawal_limits 
                SET total_withdrawn_credits = total_withdrawn_credits + ?
                WHERE admin_id = ?
            ", [$request['credits_withdrawn'], $request['admin_id']]);

            $message = 'Ödeme yapıldı olarak işaretlendi';
        }
    } else {
        $error = 'Talep bulunamadı veya zaten işlendi';
    }
}

// Bekleyen Talepler
$pendingRequests = $db->query("
    SELECT wr.*, u.nickname as admin_name, u.email as admin_email,
           awl.current_earned_credits, awl.total_withdrawn_credits
    FROM withdrawal_requests wr
    JOIN users u ON u.id = wr.admin_id
    LEFT JOIN admin_withdrawal_limits awl ON awl.admin_id = wr.admin_id
    WHERE wr.status = 'pending'
    ORDER BY wr.created_at ASC
")->fetchAll();

// Onaylanan Talepler (Ödeme bekliyor)
$approvedRequests = $db->query("
    SELECT wr.*, u.nickname as admin_name, u.email as admin_email
    FROM withdrawal_requests wr
    JOIN users u ON u.id = wr.admin_id
    WHERE wr.status = 'approved'
    ORDER BY wr.processed_at DESC
")->fetchAll();

// Geçmiş Talepler
$historyRequests = $db->query("
    SELECT wr.*, u.nickname as admin_name, u.email as admin_email,
           sa.email as superadmin_email
    FROM withdrawal_requests wr
    JOIN users u ON u.id = wr.admin_id
    LEFT JOIN users sa ON sa.id = wr.processed_by
    WHERE wr.status IN ('completed', 'rejected')
    ORDER BY wr.processed_at DESC
    LIMIT 100
")->fetchAll();

// Kredi-TL oranı
try {
    $creditToTL = $db->query("SELECT setting_value FROM settings WHERE setting_key = 'credit_to_currency_rate'")->fetch()['setting_value'] ?? 0.10;
} catch (Exception $e) {
    $creditToTL = 0.10;
}
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Çekim Talepleri - DatingTP Admin</title>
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
                    <h1 class="h2"><i class="bi bi-wallet2 me-2"></i>Çekim Talepleri</h1>
                    <div>
                        <span class="badge bg-warning text-dark fs-6">Bekleyen: <?= count($pendingRequests) ?></span>
                        <span class="badge bg-success fs-6 ms-2">Onaylı: <?= count($approvedRequests) ?></span>
                    </div>
                </div>

                <!-- Bekleyen Talepler -->
                <div class="card mb-4">
                    <div class="card-header bg-warning text-dark">
                        <i class="bi bi-hourglass-split me-2"></i>Bekleyen Talepler (<?= count($pendingRequests) ?>)
                    </div>
                    <div class="card-body">
                        <?php if (empty($pendingRequests)): ?>
                            <p class="text-muted text-center py-4">Bekleyen talep yok</p>
                        <?php else: ?>
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Admin</th>
                                            <th>Kredi</th>
                                            <th>TL Karşılık</th>
                                            <th>Yöntem</th>
                                            <th>Detay</th>
                                            <th>Not</th>
                                            <th>Tarih</th>
                                            <th>İşlem</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($pendingRequests as $req): ?>
                                            <?php $details = json_decode($req['account_info'] ?? '{}', true) ?: []; ?>
                                            <tr>
                                                <td>
                                                    <strong><?= htmlspecialchars($req['admin_name']) ?></strong>
                                                    <br><small
                                                        class="text-muted"><?= htmlspecialchars($req['admin_email']) ?></small>
                                                    <br><small>Kazandığı:
                                                        <?= number_format($req['current_earned_credits'] ?? 0) ?></small>
                                                </td>
                                                <td><strong
                                                        class="text-primary"><?= number_format($req['credits_withdrawn'] ?? 0) ?></strong>
                                                </td>
                                                <td>₺<?= number_format(($req['credits_withdrawn'] ?? 0) * $creditToTL, 2) ?>
                                                </td>
                                                <td>
                                                    <?php if (($req['method'] ?? '') === 'iban'): ?>
                                                        <span class="badge bg-primary">IBAN</span>
                                                    <?php else: ?>
                                                        <span class="badge bg-info">Kripto</span>
                                                    <?php endif; ?>
                                                </td>
                                                <td>
                                                    <?php if (($req['method'] ?? '') === 'iban'): ?>
                                                        <small>
                                                            <?= $details['bank_name'] ?? '' ?><br>
                                                            <?= $details['iban'] ?? '' ?><br>
                                                            <?= $details['account_holder'] ?? '' ?>
                                                        </small>
                                                    <?php else: ?>
                                                        <small>
                                                            <?= $details['network'] ?? '' ?><br>
                                                            <code><?= substr($details['address'] ?? '', 0, 20) ?>...</code>
                                                        </small>
                                                    <?php endif; ?>
                                                </td>
                                                <td><?= htmlspecialchars($req['admin_note'] ?? '-') ?></td>
                                                <td><?= date('d.m.Y H:i', strtotime($req['created_at'])) ?></td>
                                                <td>
                                                    <form method="POST" class="d-inline">
                                                        <input type="hidden" name="request_id" value="<?= $req['id'] ?>">
                                                        <input type="text" name="superadmin_note"
                                                            class="form-control form-control-sm mb-1" placeholder="Not"
                                                            style="width:150px;">
                                                        <button type="submit" name="action" value="approve"
                                                            class="btn btn-success btn-sm">
                                                            <i class="bi bi-check"></i> Onayla
                                                        </button>
                                                        <button type="submit" name="action" value="reject"
                                                            class="btn btn-danger btn-sm">
                                                            <i class="bi bi-x"></i> Reddet
                                                        </button>
                                                    </form>
                                                </td>
                                            </tr>
                                        <?php endforeach; ?>
                                    </tbody>
                                </table>
                            </div>
                        <?php endif; ?>
                    </div>
                </div>

                <!-- Onaylanan (Ödeme Bekliyor) -->
                <div class="card mb-4">
                    <div class="card-header bg-success text-white">
                        <i class="bi bi-check-circle me-2"></i>Ödeme Bekliyor (<?= count($approvedRequests) ?>)
                    </div>
                    <div class="card-body">
                        <?php if (empty($approvedRequests)): ?>
                            <p class="text-muted text-center py-4">Ödeme bekleyen talep yok</p>
                        <?php else: ?>
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Admin</th>
                                            <th>Kredi</th>
                                            <th>TL</th>
                                            <th>Yöntem</th>
                                            <th>Detay</th>
                                            <th>Onay Tarihi</th>
                                            <th>İşlem</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($approvedRequests as $req): ?>
                                            <?php $details = json_decode($req['account_info'], true); ?>
                                            <tr>
                                                <td><?= htmlspecialchars($req['admin_name']) ?></td>
                                                <td><strong><?= number_format($req['credits_withdrawn']) ?></strong></td>
                                                <td>₺<?= number_format($req['credits_withdrawn'] * $creditToTL, 2) ?></td>
                                                <td>
                                                    <?= $req['method'] === 'iban' ? 'IBAN' : 'Kripto' ?>
                                                </td>
                                                <td>
                                                    <?php if ($req['method'] === 'iban'): ?>
                                                        <?= $details['iban'] ?? '' ?>
                                                    <?php else: ?>
                                                        <?= $details['network'] ?>: <?= substr($details['address'], 0, 15) ?>...
                                                    <?php endif; ?>
                                                </td>
                                                <td><?= date('d.m.Y H:i', strtotime($req['processed_at'])) ?></td>
                                                <td>
                                                    <form method="POST" class="d-inline">
                                                        <input type="hidden" name="request_id" value="<?= $req['id'] ?>">
                                                        <button type="submit" name="action" value="mark_paid"
                                                            class="btn btn-primary btn-sm">
                                                            <i class="bi bi-check2-all"></i> Ödendi
                                                        </button>
                                                    </form>
                                                </td>
                                            </tr>
                                        <?php endforeach; ?>
                                    </tbody>
                                </table>
                            </div>
                        <?php endif; ?>
                    </div>
                </div>

                <!-- Geçmiş -->
                <div class="card">
                    <div class="card-header">
                        <i class="bi bi-clock-history me-2"></i>Geçmiş İşlemler
                    </div>
                    <div class="card-body">
                        <table class="table table-sm">
                            <thead>
                                <tr>
                                    <th>Admin</th>
                                    <th>Kredi</th>
                                    <th>Durum</th>
                                    <th>İşleyen</th>
                                    <th>Not</th>
                                    <th>Tarih</th>
                                </tr>
                            </thead>
                            <tbody>
                                <?php foreach ($historyRequests as $req): ?>
                                    <tr>
                                        <td><?= htmlspecialchars($req['admin_name']) ?></td>
                                        <td><?= number_format($req['credits_withdrawn']) ?></td>
                                        <td>
                                            <?php if ($req['status'] === 'paid'): ?>
                                                <span class="badge bg-success">Ödendi</span>
                                            <?php else: ?>
                                                <span class="badge bg-danger">Reddedildi</span>
                                            <?php endif; ?>
                                        </td>
                                        <td><?= htmlspecialchars($req['superadmin_email'] ?? '-') ?></td>
                                        <td><?= htmlspecialchars($req['superadmin_note'] ?? '-') ?></td>
                                        <td><?= date('d.m.Y', strtotime($req['processed_at'])) ?></td>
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
</body>

</html>
