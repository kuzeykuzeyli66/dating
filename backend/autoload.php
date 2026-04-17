<?php
/**
 * DatingTP - PSR-4 Autoloader
 * 
 * Namespace: App\
 * Base Directory: backend/
 */

spl_autoload_register(function ($class) {
    // Proje namespace prefix
    $prefix = 'App\\';

    // Base directory
    $baseDir = __DIR__ . '/';

    // Namespace prefix'i kontrol et
    $len = strlen($prefix);
    if (strncmp($prefix, $class, $len) !== 0) {
        return;
    }

    // Relative class name
    $relativeClass = substr($class, $len);

    // Dosya yolunu oluştur
    $file = $baseDir . str_replace('\\', '/', $relativeClass) . '.php';

    // Dosya varsa yükle
    if (file_exists($file)) {
        require $file;
    }
});

// Composer autoloader (eğer varsa)
$composerAutoload = __DIR__ . '/vendor/autoload.php';
if (file_exists($composerAutoload)) {
    require $composerAutoload;
}
