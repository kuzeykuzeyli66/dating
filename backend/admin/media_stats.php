<?php
/**
 * DatingTP - Medya İstatistikleri (Superadmin)
 * Bot başına kalan video/ses, müşteri bazında izlenmeyen medya
 */
require_once 'auth_check.php';

// Sadece superadmin erişebilir
if ($_SESSION['admin_type'] !== 'superadmin') {
    header('Location: dashboard.php');
    exit;
}

// Bot medya istatistikleri
$botMediaStats = $db->query("
    SELECT 
        u.id as bot_id,
        u.nickname as bot_name,
        u.is_online,
        up.profile_photo,
        -- Toplam medya sayıları
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'video_call') as total_video_call,
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'audio_call') as total_audio_call,
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'video_message') as total_video_msg,
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'audio_message') as total_audio_msg,
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'photo_message') as total_photo_msg,
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'story') as total_story,
        -- Görüntülenme istatistikleri
        (SELECT COUNT(DISTINCT customer_id) FROM bot_call_blocks WHERE bot_id = u.id AND call_type = 'video') as video_called_by,
        (SELECT COUNT(DISTINCT customer_id) FROM bot_call_blocks WHERE bot_id = u.id AND call_type = 'audio') as audio_called_by,
        (SELECT COUNT(DISTINCT customer_id) FROM bot_sent_messages WHERE bot_id = u.id) as msg_sent_to
    FROM users u
    LEFT JOIN user_profiles up ON up.user_id = u.id
    WHERE u.type = 'bot' AND u.deleted_at IS NULL
    ORDER BY u.nickname ASC
")->fetchAll();

// Müşteri bazında medya tüketimi (en çok izleyen)
$topViewers = $db->query("
    SELECT 
        u.id as customer_id,
        u.nickname,
        u.email,
        (SELECT COUNT(*) FROM bot_call_blocks WHERE customer_id = u.id) as total_calls,
        (SELECT COUNT(*) FROM bot_sent_messages WHERE customer_id = u.id) as total_messages
    FROM users u
    WHERE u.type = 'customer' AND u.deleted_at IS NULL
    HAVING total_calls > 0 OR total_messages > 0
    ORDER BY total_calls DESC, total_messages DESC
    LIMIT 50
")->fetchAll();

// Tükenmiş botlar (hiç medyası kalmayan)
$exhaustedBots = $db->query("
    SELECT 
        u.id as bot_id,
        u.nickname as bot_name,
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id) as total_media,
        (SELECT COUNT(DISTINCT customer_id) FROM bot_call_blocks WHERE bot_id = u.id) as total_callers,
        (SELECT COUNT(DISTINCT customer_id) FROM bot_sent_messages WHERE bot_id = u.id) as total_messaged
    FROM users u
    WHERE u.type = 'bot' AND u.deleted_at IS NULL
    AND (
        (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'video_call') = 0
        OR (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'audio_call') = 0
    )
    ORDER BY total_callers DESC
")->fetchAll();

// Özet istatistikler
$summary = $db->query("
    SELECT 
        (SELECT COUNT(*) FROM bot_media WHERE media_type = 'video_call') as total_video_call,
        (SELECT COUNT(*) FROM bot_media WHERE media_type = 'audio_call') as total_audio_call,
        (SELECT COUNT(*) FROM bot_media WHERE media_type IN ('video_message', 'audio_message', 'photo_message')) as total_messages,
        (SELECT COUNT(DISTINCT bot_id) FROM bot_media) as bots_with_media,
        (SELECT COUNT(*) FROM bot_call_blocks) as total_calls_made,
        (SELECT COUNT(*) FROM bot_sent_messages) as total_messages_sent
")->fetch();
?>
<!DOCTYPE html>
<html lang="tr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Medya İstatistikleri - DatingTP Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="assets/admin.css" rel="stylesheet">
    <style>
        .media-badge {
            display: inline-block;
            padding: 2px 8px;
            border-radius: 4px;
            font-size: 0.75rem;
            font-weight: 600;
        }

        .media-exhausted {
            background: #f8d7da;
            color: #842029;
        }

        .media-low {
            background: #fff3cd;
            color: #856404;
        }

        .media-ok {
            background: #d1e7dd;
            color: #0f5132;
        }
    </style>
</head>

<body>
    <?php include 'includes/navbar.php'; ?>

    <div class="container-fluid">
        <div class="row">
            <?php include 'includes/sidebar.php'; ?>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 py-4">
                <h1 class="h2 mb-4"><i class="bi bi-film me-2"></i>Medya İstatistikleri</h1>

                <!-- Özet Kartlar -->
                <div class="row mb-4">
                    <div class="col-md-2">
                        <div class="card bg-primary text-white">
                            <div class="card-body text-center">
                                <h3><?= number_format($summary['total_video_call']) ?></h3>
                                <small>Video Arama</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-2">
                        <div class="card bg-success text-white">
                            <div class="card-body text-center">
                                <h3><?= number_format($summary['total_audio_call']) ?></h3>
                                <small>Sesli Arama</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-2">
                        <div class="card bg-info text-white">
                            <div class="card-body text-center">
                                <h3><?= number_format($summary['total_messages']) ?></h3>
                                <small>Mesaj Medyası</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-2">
                        <div class="card bg-secondary text-white">
                            <div class="card-body text-center">
                                <h3><?= number_format($summary['bots_with_media']) ?></h3>
                                <small>Medyalı Bot</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-2">
                        <div class="card bg-warning">
                            <div class="card-body text-center">
                                <h3><?= number_format($summary['total_calls_made']) ?></h3>
                                <small>Yapılan Arama</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-2">
                        <div class="card bg-dark text-white">
                            <div class="card-body text-center">
                                <h3><?= number_format($summary['total_messages_sent']) ?></h3>
                                <small>Gönderilen Medya</small>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Tükenmiş/Düşük Medyalı Botlar -->
                <?php if (!empty($exhaustedBots)): ?>
                    <div class="alert alert-warning">
                        <h5><i class="bi bi-exclamation-triangle me-2"></i>Dikkat: Medyası Azalan/Biten Botlar</h5>
                        <p class="mb-2">Aşağıdaki botların video veya sesli arama medyası tükenmiş/azalmış:</p>
                        <div class="d-flex flex-wrap gap-2">
                            <?php foreach (array_slice($exhaustedBots, 0, 10) as $bot): ?>
                                <a href="bots.php?edit=<?= $bot['bot_id'] ?>" class="badge bg-danger text-decoration-none">
                                    <?= htmlspecialchars($bot['bot_name']) ?>
                                </a>
                            <?php endforeach; ?>
                            <?php if (count($exhaustedBots) > 10): ?>
                                <span class="badge bg-secondary">+<?= count($exhaustedBots) - 10 ?> daha</span>
                            <?php endif; ?>
                        </div>
                    </div>
                <?php endif; ?>

                <!-- Bot Medya Detayları -->
                <div class="card mb-4">
                    <div class="card-header">
                        <i class="bi bi-robot me-2"></i>Bot Medya Durumu
                    </div>
                    <div class="card-body">
                        <div class="table-responsive">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th>Bot</th>
                                        <th class="text-center">🎥 Video</th>
                                        <th class="text-center">🎤 Ses</th>
                                        <th class="text-center">📹 V.Mesaj</th>
                                        <th class="text-center">🔊 S.Mesaj</th>
                                        <th class="text-center">📷 Foto</th>
                                        <th class="text-center">📖 Story</th>
                                        <th class="text-center">Arayan</th>
                                        <th class="text-center">Mesaj Alan</th>
                                        <th>İşlem</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <?php foreach ($botMediaStats as $bot): ?>
                                        <?php
                                        $videoStatus = $bot['total_video_call'] == 0 ? 'exhausted' : ($bot['total_video_call'] < 3 ? 'low' : 'ok');
                                        $audioStatus = $bot['total_audio_call'] == 0 ? 'exhausted' : ($bot['total_audio_call'] < 3 ? 'low' : 'ok');
                                        ?>
                                        <tr>
                                            <td>
                                                <strong><?= htmlspecialchars($bot['bot_name']) ?></strong>
                                                <?php if ($bot['is_online']): ?>
                                                    <span class="badge bg-success ms-1">Online</span>
                                                <?php endif; ?>
                                            </td>
                                            <td class="text-center">
                                                <span
                                                    class="media-badge media-<?= $videoStatus ?>"><?= $bot['total_video_call'] ?></span>
                                            </td>
                                            <td class="text-center">
                                                <span
                                                    class="media-badge media-<?= $audioStatus ?>"><?= $bot['total_audio_call'] ?></span>
                                            </td>
                                            <td class="text-center"><?= $bot['total_video_msg'] ?></td>
                                            <td class="text-center"><?= $bot['total_audio_msg'] ?></td>
                                            <td class="text-center"><?= $bot['total_photo_msg'] ?></td>
                                            <td class="text-center"><?= $bot['total_story'] ?></td>
                                            <td class="text-center text-primary">
                                                <?= $bot['video_called_by'] + $bot['audio_called_by'] ?>
                                            </td>
                                            <td class="text-center text-info"><?= $bot['msg_sent_to'] ?></td>
                                            <td>
                                                <a href="bots.php?edit=<?= $bot['bot_id'] ?>"
                                                    class="btn btn-sm btn-outline-primary">
                                                    <i class="bi bi-pencil"></i>
                                                </a>
                                            </td>
                                        </tr>
                                    <?php endforeach; ?>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>

                <!-- En Çok İzleyen Müşteriler -->
                <div class="card">
                    <div class="card-header">
                        <i class="bi bi-eye me-2"></i>En Çok Medya Tüketen Müşteriler
                    </div>
                    <div class="card-body">
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Müşteri</th>
                                    <th>Email</th>
                                    <th>Arama Sayısı</th>
                                    <th>Mesaj Medyası</th>
                                    <th>Toplam</th>
                                </tr>
                            </thead>
                            <tbody>
                                <?php foreach ($topViewers as $i => $viewer): ?>
                                    <tr>
                                        <td><?= $i + 1 ?></td>
                                        <td><strong><?= htmlspecialchars($viewer['nickname']) ?></strong></td>
                                        <td><?= htmlspecialchars($viewer['email']) ?></td>
                                        <td class="text-primary"><?= $viewer['total_calls'] ?></td>
                                        <td class="text-info"><?= $viewer['total_messages'] ?></td>
                                        <td><strong><?= $viewer['total_calls'] + $viewer['total_messages'] ?></strong></td>
                                    </tr>
                                <?php endforeach; ?>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="alert alert-info mt-4">
                    <i class="bi bi-info-circle me-2"></i>
                    <strong>Not:</strong> Bir bot'un video/ses arama medyası tükenirse, o bot artık online olarak
                    gösterilmez.
                    Müşteriler tüm videoları izlediyse online kimseyi göremeyecektir. Yeni medya eklemek için
                    <a href="bots.php">Bot Yönetimi</a> sayfasını kullanın.
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>

</html>