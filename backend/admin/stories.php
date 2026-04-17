<?php
/**
 * DatingTP - Admin Story Onay Paneli
 * Müşteri storylerini onaylama/reddetme
 */
require_once 'auth_check.php';

$message = '';
$error = '';

// Story onaylama/reddetme
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action'])) {
    $storyId = (int) $_POST['story_id'];
    $action = $_POST['action']; // approve, reject
    $rejectionReason = trim($_POST['admin_note'] ?? '');
    $adminId = $_SESSION['admin_id'];

    $story = $db->query("SELECT * FROM customer_stories WHERE id = ?", [$storyId])->fetch();

    if ($story && $story['status'] === 'pending') {
        if ($action === 'approve') {
            // Story süresini al (varsayılan 24 saat)
            try {
                $durationHours = $db->query(
                    "SELECT setting_value FROM system_settings WHERE setting_key = 'story_duration_hours'"
                )->fetch()['setting_value'] ?? 24;
            } catch (Exception $e) {
                $durationHours = 24;
            }

            $expiresAt = date('Y-m-d H:i:s', strtotime("+{$durationHours} hours"));

            $db->query("
                UPDATE customer_stories 
                SET status = 'approved', admin_id = ?, reviewed_at = NOW(), expires_at = ?
                WHERE id = ?
            ", [$adminId, $expiresAt, $storyId]);

            $message = 'Story onaylandı';
        } elseif ($action === 'reject') {
            $db->query("
                UPDATE customer_stories 
                SET status = 'rejected', admin_id = ?, admin_note = ?, reviewed_at = NOW()
                WHERE id = ?
            ", [$adminId, $rejectionReason, $storyId]);

            $message = 'Story reddedildi';
        }
    } else {
        $error = 'Story bulunamadı veya zaten işlendi';
    }
}

// Bekleyen storiler
try {
    $pendingStoriesResult = $db->query("
        SELECT s.*, u.nickname, u.email, u.gender, up.profile_photo
        FROM customer_stories s
        JOIN users u ON u.id = s.user_id
        LEFT JOIN user_profiles up ON up.user_id = u.id
        WHERE s.status = 'pending'
        ORDER BY s.created_at ASC
    ");
    $pendingStories = $pendingStoriesResult ? $pendingStoriesResult->fetchAll() : [];
} catch (Exception $e) {
    $pendingStories = [];
    error_log("stories.php pending query error: " . $e->getMessage());
}

// Son işlenenler
$recentStories = $db->query("
    SELECT s.*, u.nickname, a.email as admin_email
    FROM customer_stories s
    JOIN users u ON u.id = s.user_id
    LEFT JOIN users a ON a.id = s.admin_id
    WHERE s.status != 'pending'
    ORDER BY s.reviewed_at DESC
    LIMIT 20
")->fetchAll();

// İstatistikler
$stats = $db->query("
    SELECT 
        COUNT(CASE WHEN status = 'pending' THEN 1 END) as pending,
        COUNT(CASE WHEN status = 'approved' THEN 1 END) as approved,
        COUNT(CASE WHEN status = 'rejected' THEN 1 END) as rejected,
        COUNT(*) as total
    FROM customer_stories
")->fetch();
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Story Onay - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <style>
        .story-card {
            transition: all 0.3s;
        }

        .story-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }

        .story-media {
            max-height: 300px;
            object-fit: cover;
            border-radius: 8px;
        }

        .story-video {
            max-height: 300px;
            border-radius: 8px;
        }

        .status-pending {
            background: #fff3cd;
        }

        .status-approved {
            background: #d1e7dd;
        }

        .status-rejected {
            background: #f8d7da;
        }
    </style>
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
                    <h1 class="h2">Story Onay</h1>
                    <div>
                        <span class="badge bg-warning text-dark me-2">Bekleyen: <?= $stats['pending'] ?></span>
                        <span class="badge bg-success me-2">Onaylı: <?= $stats['approved'] ?></span>
                        <span class="badge bg-danger">Reddedilen: <?= $stats['rejected'] ?></span>
                    </div>
                </div>

                <!-- Bekleyen Storiler -->
                <div class="card mb-4">
                    <div class="card-header bg-warning">
                        <i class="bi bi-hourglass-split me-2"></i>Onay Bekleyen Storiler
                        (<?= is_array($pendingStories) ? count($pendingStories) : 0 ?>)
                    </div>
                    <div class="card-body">
                        <?php if (empty($pendingStories)): ?>
                            <div class="text-center text-muted py-5">
                                <i class="bi bi-check-circle" style="font-size: 3rem;"></i>
                                <p class="mt-2">Onay bekleyen story yok</p>
                            </div>
                        <?php else: ?>
                            <div class="row">
                                <?php foreach ($pendingStories as $story): ?>
                                    <div class="col-md-6 col-lg-4 mb-4">
                                        <div class="card story-card status-pending h-100">
                                            <div class="card-body">
                                                <!-- User info -->
                                                <div class="d-flex align-items-center mb-3">
                                                    <img src="<?= $story['profile_photo'] ? 'serve_media.php?path=' . urlencode($story['profile_photo']) : 'https://via.placeholder.com/40' ?>"
                                                        class="rounded-circle me-2"
                                                        style="width:40px;height:40px;object-fit:cover;">
                                                    <div>
                                                        <strong><?= htmlspecialchars($story['nickname']) ?></strong>
                                                        <small
                                                            class="d-block text-muted"><?= $story['gender'] === 'female' ? '👩' : '👨' ?></small>
                                                    </div>
                                                </div>

                                                <!-- Media -->
                                                <?php if ($story['media_type'] === 'photo'): ?>
                                                    <img src="serve_media.php?path=<?= urlencode($story['media_path']) ?>"
                                                        class="story-media w-100 mb-3">
                                                <?php else: ?>
                                                    <video controls class="story-video w-100 mb-3">
                                                        <source src="serve_media.php?path=<?= urlencode($story['media_path']) ?>">
                                                    </video>
                                                <?php endif; ?>

                                                <!-- Caption -->
                                                <?php if ($story['caption']): ?>
                                                    <p class="small mb-3"><?= htmlspecialchars($story['caption']) ?></p>
                                                <?php endif; ?>

                                                <small class="text-muted d-block mb-3">
                                                    <?= date('d.m.Y H:i', strtotime($story['created_at'])) ?>
                                                    • <?= $story['credits_spent'] ?> kredi
                                                </small>

                                                <!-- Actions -->
                                                <form method="POST" class="d-flex gap-2">
                                                    <input type="hidden" name="story_id" value="<?= $story['id'] ?>">
                                                    <input type="text" name="admin_note" class="form-control form-control-sm"
                                                        placeholder="Not (opsiyonel)">
                                                    <button type="submit" name="action" value="approve"
                                                        class="btn btn-success btn-sm">
                                                        <i class="bi bi-check"></i>
                                                    </button>
                                                    <button type="submit" name="action" value="reject"
                                                        class="btn btn-danger btn-sm">
                                                        <i class="bi bi-x"></i>
                                                    </button>
                                                </form>
                                            </div>
                                        </div>
                                    </div>
                                <?php endforeach; ?>
                            </div>
                        <?php endif; ?>
                    </div>
                </div>

                <!-- Son İşlenenler -->
                <div class="card">
                    <div class="card-header">
                        <i class="bi bi-clock-history me-2"></i>Son İşlenen Storiler
                    </div>
                    <div class="card-body">
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th>Kullanıcı</th>
                                    <th>Tür</th>
                                    <th>Durum</th>
                                    <th>Admin</th>
                                    <th>Not</th>
                                    <th>Tarih</th>
                                </tr>
                            </thead>
                            <tbody>
                                <?php foreach ($recentStories as $story): ?>
                                    <tr>
                                        <td><?= htmlspecialchars($story['nickname']) ?></td>
                                        <td><?= $story['media_type'] === 'photo' ? '📷' : '🎥' ?></td>
                                        <td>
                                            <?php if ($story['status'] === 'approved'): ?>
                                                <span class="badge bg-success">Onaylı</span>
                                            <?php else: ?>
                                                <span class="badge bg-danger">Reddedildi</span>
                                            <?php endif; ?>
                                        </td>
                                        <td><?= htmlspecialchars($story['admin_email'] ?? '-') ?></td>
                                        <td><?= htmlspecialchars($story['admin_note'] ?? '-') ?></td>
                                        <td><?= date('d.m.Y H:i', strtotime($story['reviewed_at'])) ?></td>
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