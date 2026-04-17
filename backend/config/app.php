<?php
/**
 * DatingTP - Ana Uygulama Yapılandırması
 */

return [
    // Uygulama Bilgileri
    'name' => getenv('APP_NAME') ?: 'DatingTP',
    'env' => getenv('APP_ENV') ?: 'production',
    'debug' => (bool) (getenv('APP_DEBUG') ?: false),
    'url' => getenv('APP_URL') ?: 'https://kuzeyazilim.com/datingtp',
    'timezone' => 'Europe/Istanbul',

    // E-posta Ayarları (SMTP)
    'mail' => [
        'driver' => 'smtp',
        'host' => 'smtp.gmail.com', // Yandex için: smtp.yandex.com
        'port' => 587, // SSL için 465, TLS için 587
        'username' => 'kuzeykuzeyli66@gmail.com',
        'password' => 'rhsvvdrksrpokfey', // App Password (boşluksuz)
        'encryption' => 'tls', // ssl veya tls
        'from_email' => 'kuzeykuzeyli66@gmail.com',
        'from_name' => 'DatingTP',
    ],

    // JWT Ayarları
    'jwt' => [
        'secret' => getenv('JWT_SECRET') ?: 'your-secret-key-change-in-production',
        'algorithm' => 'HS256',
        'access_token_ttl' => 60 * 60, // 1 saat (saniye)
        'refresh_token_ttl' => 60 * 60 * 24 * 30, // 30 gün (saniye)
        'issuer' => getenv('APP_URL') ?: 'http://localhost',
    ],

    // Dosya Yükleme Ayarları
    'upload' => [
        'max_file_size' => 10 * 1024 * 1024, // 10 MB
        'allowed_image_types' => ['image/jpeg', 'image/png', 'image/gif', 'image/webp'],
        'allowed_video_types' => ['video/mp4', 'video/webm', 'video/quicktime'],
        'allowed_audio_types' => ['audio/mpeg', 'audio/wav', 'audio/ogg', 'audio/mp4'],
        'image_max_width' => 2048,
        'image_max_height' => 2048,
        'thumbnail_width' => 300,
        'thumbnail_height' => 300,
    ],

    // CORS Ayarları
    'cors' => [
        'allowed_origins' => ['*'],
        'allowed_methods' => ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
        'allowed_headers' => ['Content-Type', 'Authorization', 'X-Requested-With', 'Accept', 'Accept-Language'],
        'max_age' => 86400,
    ],

    // Rate Limiting
    'rate_limit' => [
        'enabled' => true,
        'requests_per_minute' => 60,
        'requests_per_hour' => 1000,
    ],

    // Pagination
    'pagination' => [
        'default_per_page' => 20,
        'max_per_page' => 100,
    ],

    // Paths
    'paths' => [
        'uploads' => __DIR__ . '/../../uploads',
        'profiles' => __DIR__ . '/../../uploads/profiles',
        'messages' => __DIR__ . '/../../uploads/messages',
        'stories' => __DIR__ . '/../../uploads/stories',
        'bots' => __DIR__ . '/../../uploads/bots',
        'gifts' => __DIR__ . '/../../uploads/gifts',
    ],

    // Firebase Cloud Messaging (Push Notifications)
    'firebase' => [
        'project_id' => getenv('FIREBASE_PROJECT_ID') ?: 'datingtp-25ee1', // Firebase Console'dan alınır
        'service_account_path' => __DIR__ . '/firebase-service-account.json', // Google Cloud Service Account JSON
    ],

    // Push Notification Ayarları
    'notifications' => [
        'enabled' => true,
        'default_priority' => 'high', // high, normal, low
        'android_channel_id' => 'high_importance_channel',
        'ios_badge_count' => true,
    ],
];
