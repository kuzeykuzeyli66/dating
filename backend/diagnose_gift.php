<?php
// backend/diagnose_gift.php

ini_set('display_errors', 1);
ini_set('display_startup_errors', 1);
error_reporting(E_ALL);

echo "=== DIAGNOSING GIFT SYSTEM ===\n";

// 1. Check Database Connection
try {
    require_once __DIR__ . '/config/database.php';
    require_once __DIR__ . '/Core/Database.php';

    $db = \App\Core\Database::getInstance();
    echo "[PASS] Database connection successful\n";
} catch (Exception $e) {
    die("[FAIL] Database connection failed: " . $e->getMessage() . "\n");
}

// 2. Check Tables
$tables = ['sent_gifts', 'messages', 'gifts'];
foreach ($tables as $table) {
    try {
        echo "\n--- Table: $table ---\n";
        $columns = $db->query("DESCRIBE $table")->fetchAll(\PDO::FETCH_ASSOC);
        foreach ($columns as $col) {
            echo "{$col['Field']} ({$col['Type']}) " .
                ($col['Null'] === 'YES' ? 'NULL' : 'NOT NULL') .
                ($col['Default'] !== null ? " DEFAULT '{$col['Default']}'" : "") . "\n";
        }
    } catch (Exception $e) {
        echo "[FAIL] Could not describe table $table: " . $e->getMessage() . "\n";
    }
}

// 3. Check GiftController Syntax and Class
echo "\n--- Checking GiftController ---\n";
$controllerPath = __DIR__ . '/Controllers/Api/V1/GiftController.php';
if (!file_exists($controllerPath)) {
    echo "[FAIL] File not found: $controllerPath\n";
} else {
    echo "[PASS] File exists: $controllerPath\n";

    // Check syntax
    $output = shell_exec("php -l " . escapeshellarg($controllerPath));
    if (strpos($output, 'No syntax errors') !== false) {
        echo "[PASS] Syntax check passed\n";
    } else {
        echo "[FAIL] Syntax check failed:\n$output\n";
    }

    // Try to include
    try {
        require_once $controllerPath;
        if (class_exists('App\Controllers\Api\V1\GiftController')) {
            echo "[PASS] Class 'App\Controllers\Api\V1\GiftController' loaded successfully\n";
        } else {
            echo "[FAIL] Class 'App\Controllers\Api\V1\GiftController' NOT found after include\n";
        }
    } catch (Throwable $e) {
        echo "[FAIL] Error loading class: " . $e->getMessage() . "\n";
    }
}

echo "\n=== DIAGNOSIS COMPLETE ===\n";
