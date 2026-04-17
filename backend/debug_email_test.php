<?php
ini_set('display_errors', 1);
error_reporting(E_ALL);

echo "Diagnostic Tool Started...\n";

// 1. Check vendor/autoload.php
$autoload = __DIR__ . '/vendor/autoload.php';
if (file_exists($autoload)) {
    echo "[OK] vendor/autoload.php found.\n";
    require_once $autoload;
} else {
    echo "[FAIL] vendor/autoload.php NOT found.\n";
}

// 2. Check PHPMailer files physically
$files = [
    __DIR__ . '/vendor/phpmailer/phpmailer/src/PHPMailer.php',
    __DIR__ . '/vendor/phpmailer/phpmailer/src/SMTP.php',
    __DIR__ . '/vendor/phpmailer/phpmailer/src/Exception.php',
];

$allFound = true;
foreach ($files as $file) {
    if (file_exists($file)) {
        echo "[OK] Found: " . basename($file) . "\n";
    } else {
        echo "[FAIL] Missing: " . $file . "\n";
        $allFound = false;
    }
}

// 3. Try to instantiate
if (class_exists('PHPMailer\PHPMailer\PHPMailer')) {
    echo "[OK] Class PHPMailer loaded via Autoload.\n";
} else {
    echo "[WARN] Class PHPMailer NOT loaded via Autoload.\n";

    if ($allFound) {
        echo "[INFO] Files exist. Attempting manual require...\n";
        foreach ($files as $file)
            require_once $file;

        if (class_exists('PHPMailer\PHPMailer\PHPMailer')) {
            echo "[SUCCESS] PHPMailer loaded manually!\n";
        } else {
            echo "[FAIL] Manual require failed to load class.\n";
        }
    }
}
