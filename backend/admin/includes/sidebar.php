<?php
$currentPage = basename($_SERVER['PHP_SELF']);
$isSuperadmin = isset($_SESSION['admin_type']) && $_SESSION['admin_type'] === 'superadmin';

// Onay bekleyen fotoğraf sayısını al (Güvenli şekilde)
$pendingPhotos = 0;
if (isset($db)) {
    try {
        $stmt = $db->query("SELECT COUNT(*) as count FROM user_media WHERE type='photo' AND is_approved=0 AND is_active=1");
        $result = $stmt->fetch();
        $pendingPhotos = $result['count'] ?? 0;
    } catch (Throwable $e) {
        $pendingPhotos = 0;
    }
}
?>
<nav class="col-md-3 col-lg-2 d-md-block sidebar collapse">
    <div class="position-sticky pt-3">
        <ul class="nav flex-column">
            <li class="nav-item">
                <a class="nav-link <?= $currentPage === 'dashboard.php' ? 'active' : '' ?>" href="dashboard.php">
                    <i class="bi bi-speedometer2"></i> Dashboard
                </a>
            </li>

            <!-- SADECE SUPERADMIN: Fotoğraf Onaylama ve Bildirim Gönder -->
            <?php if ($isSuperadmin): ?>
            <li class="nav-item">
                <a class="nav-link <?= $currentPage === 'approve_photos.php' ? 'active' : '' ?>"
                    href="approve_photos.php">
                    <i class="bi bi-images"></i> Fotoğraf Onaylama
                    <?php if ($pendingPhotos > 0): ?>
                        <span class="badge bg-danger ms-2"><?= $pendingPhotos ?></span>
                    <?php endif; ?>
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link <?= $currentPage === 'send_notification.php' ? 'active' : '' ?>"
                    href="send_notification.php">
                    <i class="bi bi-bell"></i> Bildirim Gönder
                </a>
            </li>
            <?php endif; ?>
            <!-- SADECE SUPERADMIN SONU -->

            <li class="nav-item">
                <a class="nav-link <?= $currentPage === 'messages.php' ? 'active' : '' ?>" href="messages.php">
                    <i class="bi bi-chat-dots"></i> Mesajlar
                    <?php
                    try {
                        $pendingCount = 0;
                        if (isset($db)) {
                            $pendingCount = $db->query("
                                SELECT COUNT(*) as c FROM messages m 
                                JOIN users u ON u.id = m.sender_id 
                                WHERE u.type = 'customer' AND m.is_read = 0
                            ")->fetch()['c'] ?? 0;
                        }
                        if ($pendingCount > 0):
                            ?>
                            <span class="badge bg-danger float-end"><?= $pendingCount ?></span>
                        <?php endif;
                    } catch (Throwable $e) {
                        // Ignore query errors in sidebar
                    }
                    ?>
                </a>
            </li>
        </ul>

        <?php if ($isSuperadmin): ?>
            <!-- Superadmin: Bot & Kullanıcı Yönetimi -->
            <h6 class="sidebar-heading d-flex justify-content-between align-items-center px-3 mt-4 mb-1 text-muted">
                <span>Yönetim</span>
            </h6>
            <ul class="nav flex-column mb-2">
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'bots.php' ? 'active' : '' ?>" href="bots.php">
                        <i class="bi bi-robot"></i> Bot Yönetimi
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'bot_location.php' ? 'active' : '' ?>" href="bot_location.php">
                        <i class="bi bi-geo-alt"></i> Lokasyon Bot
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'reminder_bot.php' ? 'active' : '' ?>" href="reminder_bot.php">
                        <i class="bi bi-bell"></i> Hatırlatma Botu
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'welcome_bot.php' ? 'active' : '' ?>" href="welcome_bot.php">
                        <i class="bi bi-hand-wave"></i> Karşılama Botu
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'users.php' ? 'active' : '' ?>" href="users.php">
                        <i class="bi bi-people"></i> Kullanıcılar
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'credits.php' ? 'active' : '' ?>" href="credits.php">
                        <i class="bi bi-coin"></i> Krediler
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'highlights.php' ? 'active' : '' ?>" href="highlights.php">
                        <i class="bi bi-star-fill text-warning"></i> Öne Çıkarılanlar
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'calls.php' ? 'active' : '' ?>" href="calls.php">
                        <i class="bi bi-telephone"></i> Aramalar
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'stories.php' ? 'active' : '' ?>" href="stories.php">
                        <i class="bi bi-play-circle"></i> Story Onay
                        <?php
                        try {
                            $sidebarPendingStories = 0;
                            if (isset($db)) {
                                $sidebarPendingStories = $db->query("SELECT COUNT(*) as c FROM customer_stories WHERE status = 'pending'")->fetch()['c'] ?? 0;
                            }
                            if ($sidebarPendingStories > 0):
                                ?>
                                <span class="badge bg-warning text-dark float-end"><?= $sidebarPendingStories ?></span>
                            <?php endif;
                        } catch (Throwable $e) {
                        }
                        ?>
                    </a>
                </li>
            </ul>

            <!-- Superadmin: Ayarlar -->
            <h6 class="sidebar-heading d-flex justify-content-between align-items-center px-3 mt-4 mb-1 text-muted">
                <span>Ayarlar</span>
            </h6>
            <ul class="nav flex-column mb-2">
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'settings.php' ? 'active' : '' ?>" href="settings.php">
                        <i class="bi bi-gear"></i> Genel Ayarlar
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'credit_packages.php' ? 'active' : '' ?>"
                        href="credit_packages.php">
                        <i class="bi bi-credit-card"></i> Kredi Paketleri
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'gifts.php' ? 'active' : '' ?>" href="gifts.php">
                        <i class="bi bi-gift"></i> Hediyeler
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'languages.php' ? 'active' : '' ?>" href="languages.php">
                        <i class="bi bi-translate"></i> Diller
                    </a>
                </li>
            </ul>
        <?php endif; ?>

        <?php if (isset($_SESSION['admin_type']) && $_SESSION['admin_type'] === 'superadmin'): ?>
            <!-- Superadmin Menüsü -->
            <h6 class="sidebar-heading d-flex justify-content-between align-items-center px-3 mt-4 mb-1 text-muted">
                <span>Superadmin</span>
            </h6>
            <ul class="nav flex-column mb-2">
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'accounting.php' ? 'active' : '' ?>" href="accounting.php">
                        <i class="bi bi-graph-up"></i> Muhasebe
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'admins.php' ? 'active' : '' ?>" href="admins.php">
                        <i class="bi bi-people-fill"></i> Admin Yönetimi
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'withdrawals.php' ? 'active' : '' ?>" href="withdrawals.php">
                        <i class="bi bi-wallet2"></i> Çekim Talepleri
                        <?php
                        $pendingWithdrawals = 0;
                        if (isset($db))
                            $pendingWithdrawals = $db->query("SELECT COUNT(*) as c FROM withdrawal_requests WHERE status = 'pending'")->fetch()['c'];
                        if ($pendingWithdrawals > 0):
                            ?>
                            <span class="badge bg-warning text-dark float-end"><?= $pendingWithdrawals ?></span>
                        <?php endif; ?>
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'media_stats.php' ? 'active' : '' ?>" href="media_stats.php">
                        <i class="bi bi-film"></i> Medya İstatistik
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'reports.php' ? 'active' : '' ?>" href="reports.php">
                        <i class="bi bi-flag"></i> Raporlar
                        <?php
                        try {
                            $pendingReports = 0;
                            if (isset($db))
                                $pendingReports = $db->query("SELECT COUNT(*) as c FROM user_reports WHERE status = 'pending'")->fetch()['c'] ?? 0;
                            if ($pendingReports > 0):
                                ?>
                                <span class="badge bg-danger float-end"><?= $pendingReports ?></span>
                            <?php endif;
                        } catch (Throwable $e) {
                        }
                        ?>
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'countries.php' ? 'active' : '' ?>" href="countries.php">
                        <i class="bi bi-globe"></i> Ülkeler
                    </a>
                </li>
            </ul>
        <?php endif; ?>

        <?php if (isset($_SESSION['admin_type']) && $_SESSION['admin_type'] === 'admin'): ?>
            <!-- Admin Menüsü -->
            <h6 class="sidebar-heading d-flex justify-content-between align-items-center px-3 mt-4 mb-1 text-muted">
                <span>Benim</span>
            </h6>
            <ul class="nav flex-column mb-2">
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'admin_stats.php' ? 'active' : '' ?>" href="admin_stats.php">
                        <i class="bi bi-bar-chart"></i> İstatistiklerim
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <?= $currentPage === 'withdrawal_request.php' ? 'active' : '' ?>"
                        href="withdrawal_request.php">
                        <i class="bi bi-wallet2"></i> Çekim Talebi
                    </a>
                </li>
            </ul>
        <?php endif; ?>

        <!-- Kullanıcı Bilgisi ve Çıkış -->
        <div class="sidebar-user mt-auto pt-3 border-top">
            <div class="d-flex align-items-center px-3 py-2">
                <i class="bi bi-person-circle me-2" style="font-size: 1.5rem;"></i>
                <div>
                    <div class="fw-bold"><?= htmlspecialchars($_SESSION['admin_nickname'] ?? 'Admin') ?></div>
                    <small class="text-muted"><?= ucfirst($_SESSION['admin_type'] ?? 'admin') ?></small>
                </div>
            </div>
            <a href="logout.php" class="nav-link text-danger px-3 py-2">
                <i class="bi bi-box-arrow-right"></i> Çıkış Yap
            </a>
        </div>
    </div>
</nav>