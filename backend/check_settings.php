<?php
// check_settings.php
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

$db = \App\Core\Database::getInstance();

$keys = ['cost_update_biography', 'cost_update_story', 'cost_add_biography', 'cost_add_story_text'];
echo "Checking settings keys:\n";
foreach ($keys as $key) {
    $row = $db->query("SELECT * FROM system_settings WHERE setting_key = ?", [$key])->fetch();
    if ($row) {
        echo "$key: " . $row['setting_value'] . "\n";
    } else {
        echo "$key: NOT FOUND\n";
    }
}
