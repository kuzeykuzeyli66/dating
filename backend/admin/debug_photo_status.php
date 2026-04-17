<?php
/**
 * Debug: Fotoğraf onay durumunu kontrol et
 */

ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once __DIR__ . '/../autoload.php';

use App\Core\Database;

echo "<h1>Fotoğraf Onay Durumu Debug</h1>";

$db = Database::getInstance();

// Tüm user_media kayıtlarını çek
$photos = $db->query("
    SELECT um.*, u.nickname 
    FROM user_media um
    JOIN users u ON u.id = um.user_id
    WHERE um.type = 'photo'
    ORDER BY um.created_at DESC
    LIMIT 20
")->fetchAll();

echo "<h2>Son 20 Fotoğraf</h2>";
echo "<table border='1' cellpadding='10' style='border-collapse: collapse; font-family: monospace;'>";
echo "<tr>
    <th>ID</th>
    <th>User</th>
    <th>file_path</th>
    <th>is_active</th>
    <th>is_approved</th>
    <th>approved_by</th>
    <th>approved_at</th>
    <th>Preview</th>
</tr>";

foreach ($photos as $p) {
    $activeColor = $p['is_active'] ? '#d4edda' : '#f8d7da';
    $approvedColor = $p['is_approved'] ? '#d4edda' : '#fff3cd';

    echo "<tr>";
    echo "<td>{$p['id']}</td>";
    echo "<td>{$p['nickname']} (ID:{$p['user_id']})</td>";
    echo "<td style='font-size:10px;'>{$p['file_path']}</td>";
    echo "<td style='background:$activeColor; text-align:center;'>{$p['is_active']}</td>";
    echo "<td style='background:$approvedColor; text-align:center;'>{$p['is_approved']}</td>";
    echo "<td>{$p['approved_by']}</td>";
    echo "<td>{$p['approved_at']}</td>";
    echo "<td><img src='serve_media.php?path=" . urlencode($p['file_path']) . "' width='60' onerror=\"this.src='https://via.placeholder.com/60?text=ERR'\"></td>";
    echo "</tr>";
}
echo "</table>";

// is_approved = 1 olan fotoğrafları say
$approved = $db->query("SELECT COUNT(*) as cnt FROM user_media WHERE type = 'photo' AND is_approved = 1")->fetch()['cnt'];
$pending = $db->query("SELECT COUNT(*) as cnt FROM user_media WHERE type = 'photo' AND is_approved = 0")->fetch()['cnt'];

echo "<h2>Özet</h2>";
echo "<p>✅ Onaylı fotoğraflar: <strong>$approved</strong></p>";
echo "<p>⏳ Onay bekleyen: <strong>$pending</strong></p>";

// Fotoğraf ID ile test
echo "<h2>Fotoğraf ID ile Test</h2>";
echo "<form method='get'>";
echo "<input type='number' name='test_id' placeholder='Photo ID'>";
echo "<button type='submit'>Test</button>";
echo "</form>";

if (isset($_GET['test_id'])) {
    $testId = (int) $_GET['test_id'];
    $testPhoto = $db->query("SELECT * FROM user_media WHERE id = ?", [$testId])->fetch();

    if ($testPhoto) {
        echo "<h3>Fotoğraf #$testId Detayları</h3>";
        echo "<pre>" . print_r($testPhoto, true) . "</pre>";

        // Bu fotoğraf getUserPhotos sorgusunda gelir mi?
        $wouldShow = $db->query("
            SELECT * FROM user_media 
            WHERE id = ? AND type = 'photo' AND is_active = 1 AND is_approved = 1
        ", [$testId])->fetch();

        if ($wouldShow) {
            echo "<p style='color:green;'>✅ Bu fotoğraf getUserPhotos sorgusunda GÖRÜNECEKTİR</p>";
        } else {
            echo "<p style='color:red;'>❌ Bu fotoğraf getUserPhotos sorgusunda GÖRÜNMEYECEK</p>";
            echo "<p>Sebep: ";
            if (!$testPhoto['is_active'])
                echo "is_active = 0 ";
            if (!$testPhoto['is_approved'])
                echo "is_approved = 0 ";
            echo "</p>";
        }
    } else {
        echo "<p style='color:red;'>Fotoğraf bulunamadı</p>";
    }
}
