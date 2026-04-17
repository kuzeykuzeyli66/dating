<?php
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

try {
    $db = Database::getInstance();
    $columns = $db->query("DESCRIBE sent_gifts")->fetchAll();

    echo "=== SENT_GIFTS TABLOSU ===\n";
    foreach ($columns as $col) {
        echo $col['Field'] . "\n";
    }
} catch (Exception $e) {
    echo "Hata: " . $e->getMessage();
}
?>