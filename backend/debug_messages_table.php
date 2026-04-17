<?php
// messages tablosunun yapısını göster
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

try {
    $db = Database::getInstance();
    $columns = $db->query("DESCRIBE messages")->fetchAll();

    echo "=== MESSAGES TABLOSU ===\n";
    foreach ($columns as $col) {
        echo $col['Field'] . " (" . $col['Type'] . ")\n";
    }
} catch (Exception $e) {
    echo "Hata: " . $e->getMessage();
}
?>