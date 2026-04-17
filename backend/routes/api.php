<?php
/**
 * DatingTP - API Routes
 */

use App\Core\Router;
use App\Controllers\Api\V1\AuthController;
use App\Controllers\Api\V1\UserController;
use App\Controllers\Api\V1\MediaController;
use App\Controllers\Api\V1\ConversationController;
use App\Controllers\Api\V1\MessageController;
use App\Controllers\Api\V1\CreditController;
use App\Controllers\Api\V1\CallController;
use App\Controllers\Api\V1\AdminController;
use App\Controllers\Api\V1\BotController;
use App\Controllers\Api\V1\MessageQueueController;
use App\Controllers\Api\V1\SocialAuthController;
use App\Controllers\Api\V1\MatchController;
use App\Controllers\Api\V1\AdController;
use App\Controllers\Api\V1\StoryController;
use App\Controllers\Api\V1\GiftController;
use App\Middleware\AuthMiddleware;
use App\Middleware\AdminMiddleware;
use App\Middleware\SuperadminMiddleware;

$router = new Router();

// DEBUG ROUTE - Test route parameters
$router->get('/debug/{id}', function (\App\Core\Request $request, int $id) {
    return \App\Core\Response::success([
        'route_id' => $id,
        'path' => $request->getPath(),
        'params' => $request->getParams(),
    ]);
});

// DEBUG ROUTE - Test Authorization header (REMOVE IN PRODUCTION)
$router->get('/debug-auth', function (\App\Core\Request $request) {
    return \App\Core\Response::success([
        'bearer_token' => $request->getBearerToken(),
        'http_authorization' => $_SERVER['HTTP_AUTHORIZATION'] ?? 'NOT SET',
        'redirect_http_authorization' => $_SERVER['REDIRECT_HTTP_AUTHORIZATION'] ?? 'NOT SET',
        'authorization_header' => $request->getHeader('Authorization'),
        'all_auth_sources' => [
            'HTTP_AUTHORIZATION' => isset($_SERVER['HTTP_AUTHORIZATION']),
            'REDIRECT_HTTP_AUTHORIZATION' => isset($_SERVER['REDIRECT_HTTP_AUTHORIZATION']),
            'apache_request_headers' => function_exists('apache_request_headers'),
            'getallheaders' => function_exists('getallheaders'),
        ],
    ]);
});

// ==============================================
// AUTH ROUTES
// ==============================================

$router->group('/auth', function (Router $router) {
    // Public routes
    $router->post('/register', [AuthController::class, 'register']);
    $router->post('/login', [AuthController::class, 'login']);
    $router->post('/refresh', [AuthController::class, 'refresh']);
    $router->post('/forgot-password', [AuthController::class, 'forgotPassword']);
    $router->post('/reset-password', [AuthController::class, 'resetPassword']);
    $router->post('/verify-email', [AuthController::class, 'verifyEmail']);

    // Protected routes
    $router->post('/logout', [AuthController::class, 'logout'], [AuthMiddleware::class]);
    $router->post('/resend-verification', [AuthController::class, 'resendVerification'], [AuthMiddleware::class]);
    $router->get('/me', [AuthController::class, 'me'], [AuthMiddleware::class]);

    // Social Auth (Google/Apple)
    $router->post('/google', [SocialAuthController::class, 'google']);
    $router->post('/apple', [SocialAuthController::class, 'apple']);
    $router->post('/social/complete', [SocialAuthController::class, 'completeRegistration']);
});

// ==============================================
// USER ROUTES
// ==============================================

$router->group('/users', function (Router $router) {
    // Highlight Profile
    $router->post('/highlight', [UserController::class, 'highlight'], [AuthMiddleware::class]);
    $router->get('/highlighted', [UserController::class, 'getHighlighted'], [AuthMiddleware::class]);

    // Favorites - MUST BE BEFORE /{id}
    $router->get('/favorites', [UserController::class, 'favorites'], [AuthMiddleware::class]);

    // Nearby bots - MUST BE BEFORE /{id}
    $router->get('/nearby-bots', [UserController::class, 'nearbyBots'], [AuthMiddleware::class]);

    // Protected routes
    $router->put('/profile', [UserController::class, 'update'], [AuthMiddleware::class]);
    $router->put('/biography', [UserController::class, 'updateBiography'], [AuthMiddleware::class]);
    $router->put('/story', [UserController::class, 'updateInterestingStory'], [AuthMiddleware::class]);

    // Push Notification - Device Token
    $router->post('/device-token', [UserController::class, 'saveDeviceToken'], [AuthMiddleware::class]);

    // User list (no dynamic param) - AuthMiddleware REQUIRED for already_called fields
    $router->get('', [UserController::class, 'index'], [AuthMiddleware::class]);

    // Dynamic routes with {id} - MUST BE LAST - AuthMiddleware REQUIRED for already_called fields
    $router->get('/{id}', [UserController::class, 'show'], [AuthMiddleware::class]);
    $router->post('/{id}/favorite', [UserController::class, 'addFavorite'], [AuthMiddleware::class]);
    $router->delete('/{id}/favorite', [UserController::class, 'removeFavorite'], [AuthMiddleware::class]);
    $router->post('/{id}/report', [UserController::class, 'report'], [AuthMiddleware::class]);
    $router->post('/{id}/block', [UserController::class, 'block'], [AuthMiddleware::class]);
    $router->delete('/{id}/block', [UserController::class, 'unblock'], [AuthMiddleware::class]);
});

// ==============================================
// MEDIA ROUTES
// ==============================================

$router->group('/media', function (Router $router) {
    // Serve media file (bypass 403)
    $router->get('/file', [\App\Controllers\Api\V1\MediaFileController::class, 'serve']);

    // Get user photos
    $router->get('/photos', [MediaController::class, 'getPhotos'], [AuthMiddleware::class]);

    // Photo upload
    $router->post('/photos', [MediaController::class, 'uploadPhoto'], [AuthMiddleware::class]);

    // Delete photo
    $router->delete('/photos/{id}', [MediaController::class, 'deletePhoto'], [AuthMiddleware::class]);

    // Unlock photo (paid)
    $router->post('/photos/{id}/unlock', [MediaController::class, 'unlockPhoto'], [AuthMiddleware::class]);
});

// ==============================================
// NOTIFICATION ROUTES
// ==============================================

$router->group('/notifications', function (Router $router) {
    // Bildirimleri listele (sayfalı)
    $router->get('/', [\App\Controllers\Api\V1\NotificationController::class, 'index'], [AuthMiddleware::class]);

    // Okunmamış bildirim sayısı
    $router->get('/unread-count', [\App\Controllers\Api\V1\NotificationController::class, 'getUnreadCount'], [AuthMiddleware::class]);

    // Bildirim tercihleri
    $router->get('/settings', [\App\Controllers\Api\V1\NotificationController::class, 'getSettings'], [AuthMiddleware::class]);
    $router->put('/settings', [\App\Controllers\Api\V1\NotificationController::class, 'updateSettings'], [AuthMiddleware::class]);

    // Tüm bildirimleri okundu işaretle
    $router->post('/read-all', [\App\Controllers\Api\V1\NotificationController::class, 'markAllAsRead'], [AuthMiddleware::class]);

    // Tüm bildirimleri sil
    $router->delete('/', [\App\Controllers\Api\V1\NotificationController::class, 'deleteAll'], [AuthMiddleware::class]);

    // Tek bildirimi okundu işaretle
    $router->post('/{id}/read', [\App\Controllers\Api\V1\NotificationController::class, 'markAsRead'], [AuthMiddleware::class]);

    // Tek bildirimi sil
    $router->delete('/{id}', [\App\Controllers\Api\V1\NotificationController::class, 'delete'], [AuthMiddleware::class]);
});

// ==============================================
// CONVERSATION ROUTES
// ==============================================

$router->group('/conversations', function (Router $router) {
    // Tüm sohbetleri listele
    $router->get('/', [ConversationController::class, 'index'], [AuthMiddleware::class]);

    // Yeni sohbet başlat
    $router->post('/', [ConversationController::class, 'create'], [AuthMiddleware::class]);

    // Sohbet detayı (mesajlarla)
    $router->get('/{id}', [ConversationController::class, 'show'], [AuthMiddleware::class]);

    // Mesajları okundu işaretle
    $router->put('/{id}/read', [ConversationController::class, 'markAsRead'], [AuthMiddleware::class]);

    // Sohbeti sil
    $router->delete('/{id}', [ConversationController::class, 'delete'], [AuthMiddleware::class]);
});

// ==============================================
// MESSAGE ROUTES
// ==============================================

$router->group('/messages', function (Router $router) {
    // Mesaj gönder
    $router->post('', [MessageController::class, 'send'], [AuthMiddleware::class]);

    // Mesaj kilidi açma (UNLOCK)
    $router->post('/{id}/unlock', [MessageController::class, 'unlock'], [AuthMiddleware::class]);

    // Sohbetin mesajlarını getir
    $router->get('/{conversationId}', [MessageController::class, 'index'], [AuthMiddleware::class]);

    // Tek mesaj detayı
    $router->get('/detail/{id}', [MessageController::class, 'show'], [AuthMiddleware::class]);
});

// ==============================================
// CREDIT ROUTES
// ==============================================

$router->group('/credits', function (Router $router) {
    // Kredi paketlerini listele
    $router->get('/packages', [CreditController::class, 'getPackages'], [AuthMiddleware::class]);

    // Kredi satın al
    $router->post('/purchase', [CreditController::class, 'purchase'], [AuthMiddleware::class]);

    // Kredi geçmişi
    $router->get('/history', [CreditController::class, 'getHistory'], [AuthMiddleware::class]);

    // Reklam izle (simülasyon)
    $router->post('/watch-ad', [CreditController::class, 'watchAd'], [AuthMiddleware::class]);
});

// ==============================================
// SOCIAL ROUTES
// ==============================================

$router->group('/social', function (Router $router) {
    // Profil beğen
    $router->post('/like', [\App\Controllers\Api\V1\SocialController::class, 'likeProfile'], [AuthMiddleware::class]);

    // Super like
    $router->post('/super-like', [\App\Controllers\Api\V1\SocialController::class, 'superLike'], [AuthMiddleware::class]);

    // Eşleşme araması
    $router->post('/match-search', [\App\Controllers\Api\V1\SocialController::class, 'matchSearch'], [AuthMiddleware::class]);
});

// ==============================================
// GIFT ROUTES
// ==============================================

$router->group('/gifts', function (Router $router) {
    // Hediye kataloğu (public - Flutter için)
    $router->get('/catalog', [\App\Controllers\Api\V1\GiftController::class, 'catalog'], [AuthMiddleware::class]);

    // Hediye gönder
    $router->post('/send', [\App\Controllers\Api\V1\GiftController::class, 'send'], [AuthMiddleware::class]);

    // Gönderilen hediyeler
    $router->get('/sent', [\App\Controllers\Api\V1\GiftController::class, 'sent'], [AuthMiddleware::class]);

    // Alınan hediyeler
    $router->get('/received', [\App\Controllers\Api\V1\GiftController::class, 'received'], [AuthMiddleware::class]);
});

// ==============================================
// CALL ROUTES
// ==============================================

$router->group('/calls', function (Router $router) {
    // Arama geçmişi
    $router->get('/history', [CallController::class, 'history'], [AuthMiddleware::class]);

    // Arama başlat
    $router->post('/initiate', [CallController::class, 'initiate'], [AuthMiddleware::class]);

    // Arama sonlandır (bot_call_blocks kaydı oluşturur)
    $router->post('/{id}/end', [CallController::class, 'endCall'], [AuthMiddleware::class]);

    // Arama detayı
    $router->get('/{id}', [CallController::class, 'show'], [AuthMiddleware::class]);
});

// ==============================================
// MATCH ROUTES (Swipe/Like/Match)
// ==============================================

$router->group('/matches', function (Router $router) {
    // Swipe yap (like/dislike/super_like)
    $router->post('/swipe', [MatchController::class, 'swipe'], [AuthMiddleware::class]);

    // Keşfet (swipe için kullanıcılar)
    $router->get('/discover', [MatchController::class, 'discover'], [AuthMiddleware::class]);

    // Eşleşmeler
    $router->get('', [MatchController::class, 'index'], [AuthMiddleware::class]);

    // Beni beğenenler
    $router->get('/likes', [MatchController::class, 'likes'], [AuthMiddleware::class]);

    // Unmatch
    $router->delete('/{id}', [MatchController::class, 'unmatch'], [AuthMiddleware::class]);
});

// ==============================================
// AD ROUTES (Rewarded Ads)
// ==============================================

$router->group('/ads', function (Router $router) {
    // Reklam ödülü al
    $router->post('/reward', [AdController::class, 'reward'], [AuthMiddleware::class]);

    // Reklam durumu
    $router->get('/status', [AdController::class, 'status'], [AuthMiddleware::class]);

    // Kazanılan krediler
    $router->get('/earnings', [AdController::class, 'earnings'], [AuthMiddleware::class]);
});

// ==============================================
// STORY ROUTES (Customer Stories)
// ==============================================

$router->group('/stories', function (Router $router) {
    // Story yükle (admin onayına gider)
    $router->post('', [StoryController::class, 'store'], [AuthMiddleware::class]);

    // Aktif storiler
    $router->get('', [StoryController::class, 'index'], [AuthMiddleware::class]);

    // Kendi storilerim
    $router->get('/my', [StoryController::class, 'my'], [AuthMiddleware::class]);

    // Story görüntüle
    $router->post('/{id}/view', [StoryController::class, 'view'], [AuthMiddleware::class]);

    // Story sil
    $router->delete('/{id}', [StoryController::class, 'destroy'], [AuthMiddleware::class]);
});

// ==============================================
// SETTINGS ROUTES
// ==============================================

$router->group('/settings', function (Router $router) {
    // Public settings
    $router->get('/public', function ($request) {
        $db = \App\Core\Database::getInstance();
        $stmt = $db->query("SELECT setting_key, setting_value, setting_type FROM settings WHERE is_public = 1");

        $settings = [];
        while ($row = $stmt->fetch()) {
            $value = $row['setting_value'];
            switch ($row['setting_type']) {
                case 'integer':
                    $value = (int) $value;
                    break;
                case 'boolean':
                    $value = $value === 'true' || $value === '1';
                    break;
                case 'json':
                    $value = json_decode($value, true);
                    break;
            }
            $settings[$row['setting_key']] = $value;
        }

        return \App\Core\Response::success($settings);
    });

    // Dynamic credit costs (Flutter için)
    $router->get('/costs', [\App\Controllers\Api\V1\SettingsController::class, 'getCosts']);

    // Credit prices
    $router->get('/credit-prices', function ($request) {
        $db = \App\Core\Database::getInstance();
        $stmt = $db->query("SELECT action_key, credit_amount, description, description_en, is_per_minute FROM credit_prices WHERE is_active = 1");

        $prices = [];
        while ($row = $stmt->fetch()) {
            $prices[$row['action_key']] = [
                'amount' => (int) $row['credit_amount'],
                'description' => $row['description'],
                'description_en' => $row['description_en'],
                'is_per_minute' => (bool) $row['is_per_minute'],
            ];
        }

        return \App\Core\Response::success($prices);
    });

    // Credit packages
    $router->get('/credit-packages', function ($request) {
        $db = \App\Core\Database::getInstance();
        $stmt = $db->query(
            "SELECT id, name, name_en, credits, price, currency, is_popular, discount_percent 
             FROM credit_packages WHERE is_active = 1 ORDER BY sort_order ASC"
        );

        $packages = [];
        while ($row = $stmt->fetch()) {
            $packages[] = [
                'id' => (int) $row['id'],
                'name' => $row['name'],
                'name_en' => $row['name_en'],
                'credits' => (int) $row['credits'],
                'price' => (float) $row['price'],
                'currency' => $row['currency'],
                'is_popular' => (bool) $row['is_popular'],
                'discount_percent' => (int) $row['discount_percent'],
            ];
        }

        return \App\Core\Response::success($packages);
    });

    // Languages
    $router->get('/languages', function ($request) {
        $db = \App\Core\Database::getInstance();
        $stmt = $db->query(
            "SELECT code, name, native_name, direction, is_default 
             FROM languages WHERE is_active = 1 ORDER BY sort_order ASC"
        );

        $languages = [];
        while ($row = $stmt->fetch()) {
            $languages[] = [
                'code' => $row['code'],
                'name' => $row['name'],
                'native_name' => $row['native_name'],
                'direction' => $row['direction'],
                'is_default' => (bool) $row['is_default'],
            ];
        }

        return \App\Core\Response::success($languages);
    });

    // Translations for a language
    $router->get('/translations/{code}', function ($request) {
        $code = $request->getParam('code');

        $db = \App\Core\Database::getInstance();
        $stmt = $db->query(
            "SELECT translation_key, translation_value FROM translations WHERE language_code = ?",
            [$code]
        );

        $translations = [];
        while ($row = $stmt->fetch()) {
            $translations[$row['translation_key']] = $row['translation_value'];
        }

        return \App\Core\Response::success($translations);
    });
});

// ==============================================
// LOCATION ROUTES
// ==============================================

$router->group('/locations', function (Router $router) {
    // Countries
    $router->get('/countries', function ($request) {
        $db = \App\Core\Database::getInstance();
        $stmt = $db->query("SELECT id, name, name_en, code FROM countries WHERE is_active = 1 ORDER BY name ASC");

        $countries = [];
        while ($row = $stmt->fetch()) {
            $countries[] = [
                'id' => (int) $row['id'],
                'name' => $row['name'],
                'name_en' => $row['name_en'],
                'code' => $row['code'],
            ];
        }

        return \App\Core\Response::success($countries);
    });

    // Cities by country
    $router->get('/countries/{id}/cities', function ($request) {
        $countryId = (int) $request->getParam('id');

        $db = \App\Core\Database::getInstance();
        $stmt = $db->query(
            "SELECT id, name, name_en FROM cities WHERE country_id = ? AND is_active = 1 ORDER BY name ASC",
            [$countryId]
        );

        $cities = [];
        while ($row = $stmt->fetch()) {
            $cities[] = [
                'id' => (int) $row['id'],
                'name' => $row['name'],
                'name_en' => $row['name_en'],
            ];
        }

        return \App\Core\Response::success($cities);
    });

    // Districts by city
    $router->get('/cities/{id}/districts', function ($request) {
        $cityId = (int) $request->getParam('id');

        $db = \App\Core\Database::getInstance();
        $stmt = $db->query(
            "SELECT id, name, name_en FROM districts WHERE city_id = ? AND is_active = 1 ORDER BY name ASC",
            [$cityId]
        );

        $districts = [];
        while ($row = $stmt->fetch()) {
            $districts[] = [
                'id' => (int) $row['id'],
                'name' => $row['name'],
                'name_en' => $row['name_en'],
            ];
        }

        return \App\Core\Response::success($districts);
    });
});

// ==============================================
// ADMIN ROUTES (AdminMiddleware required)
// ==============================================

$router->group('/admin', function (Router $router) {
    // Dashboard istatistikleri
    $router->get('/stats', [AdminController::class, 'stats'], [AuthMiddleware::class, AdminMiddleware::class]);

    // Kullanıcı yönetimi
    $router->get('/users', [AdminController::class, 'users'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->get('/users/{id}', [AdminController::class, 'showUser'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->put('/users/{id}/status', [AdminController::class, 'updateUserStatus'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->post('/users/{id}/credits', [AdminController::class, 'addCredits'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->delete('/users/{id}', [AdminController::class, 'deleteUser'], [AuthMiddleware::class, AdminMiddleware::class]);

    // Push Notification yönetimi
    $router->post('/notifications/send', [AdminController::class, 'sendBroadcastNotification'], [AuthMiddleware::class, AdminMiddleware::class]);

    // Photo Approval
    $router->post('/photos/approve', [AdminController::class, 'approvePhoto'], [SuperadminMiddleware::class]);

    // Bot yönetimi
    $router->get('/bots', [BotController::class, 'index'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->post('/bots', [BotController::class, 'create'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->put('/bots/{id}', [BotController::class, 'update'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->post('/bots/{id}/photo', [BotController::class, 'uploadPhoto'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->post('/bots/{id}/media', [BotController::class, 'uploadMedia'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->delete('/bots/{id}', [BotController::class, 'delete'], [AuthMiddleware::class, AdminMiddleware::class]);

    // Mesaj kuyruğu yönetimi
    $router->get('/messages/queue', [MessageQueueController::class, 'index'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->post('/messages/send', [MessageQueueController::class, 'send'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->post('/messages/broadcast', [MessageQueueController::class, 'broadcast'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->delete('/messages/queue/{id}', [MessageQueueController::class, 'delete'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->post('/messages/process', [MessageQueueController::class, 'process'], [AuthMiddleware::class, AdminMiddleware::class]);

    // Dil yönetimi
    $router->get('/languages', [\App\Controllers\Api\V1\LanguageController::class, 'index'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->post('/languages', [\App\Controllers\Api\V1\LanguageController::class, 'store'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->put('/languages/{id}', [\App\Controllers\Api\V1\LanguageController::class, 'update'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->delete('/languages/{id}', [\App\Controllers\Api\V1\LanguageController::class, 'destroy'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->get('/languages/{id}/translations', [\App\Controllers\Api\V1\LanguageController::class, 'getTranslations'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->post('/languages/{id}/translations', [\App\Controllers\Api\V1\LanguageController::class, 'saveTranslation'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->post('/languages/{id}/import', [\App\Controllers\Api\V1\LanguageController::class, 'importTranslations'], [AuthMiddleware::class, AdminMiddleware::class]);
    $router->delete('/translations/{id}', [\App\Controllers\Api\V1\LanguageController::class, 'deleteTranslation'], [AuthMiddleware::class, AdminMiddleware::class]);

    // Sistem ayarları yönetimi (Superadmin)
    $router->get('/settings', [\App\Controllers\Api\V1\SettingsController::class, 'index'], [AuthMiddleware::class, SuperadminMiddleware::class]);
    $router->get('/settings/category/{category}', [\App\Controllers\Api\V1\SettingsController::class, 'getByCategory'], [AuthMiddleware::class, SuperadminMiddleware::class]);
    $router->put('/settings/{key}', [\App\Controllers\Api\V1\SettingsController::class, 'update'], [AuthMiddleware::class, SuperadminMiddleware::class]);
    $router->put('/settings', [\App\Controllers\Api\V1\SettingsController::class, 'updateMultiple'], [AuthMiddleware::class, SuperadminMiddleware::class]);
    $router->get('/settings/audit-log', [\App\Controllers\Api\V1\SettingsController::class, 'getAuditLog'], [AuthMiddleware::class, SuperadminMiddleware::class]);

    // Kredi paketleri yönetimi (Superadmin)
    $router->get('/credit-packages', [\App\Controllers\Api\V1\SettingsController::class, 'getCreditPackages'], [AuthMiddleware::class, SuperadminMiddleware::class]);
    $router->post('/credit-packages', [\App\Controllers\Api\V1\SettingsController::class, 'createCreditPackage'], [AuthMiddleware::class, SuperadminMiddleware::class]);
    $router->put('/credit-packages/{id}', [\App\Controllers\Api\V1\SettingsController::class, 'updateCreditPackage'], [AuthMiddleware::class, SuperadminMiddleware::class]);
    $router->delete('/credit-packages/{id}', [\App\Controllers\Api\V1\SettingsController::class, 'deleteCreditPackage'], [AuthMiddleware::class, SuperadminMiddleware::class]);
    $router->put('/credit-packages/reorder', [\App\Controllers\Api\V1\SettingsController::class, 'reorderPackages'], [AuthMiddleware::class, SuperadminMiddleware::class]);
});

// ==============================================
// HEALTH CHECK
// ==============================================

$router->get('/health', function ($request) {
    try {
        $db = \App\Core\Database::getInstance();
        $db->query("SELECT 1");
        $dbStatus = 'connected';
    } catch (\Exception $e) {
        $dbStatus = 'error: ' . $e->getMessage();
    }

    return \App\Core\Response::success([
        'status' => 'ok',
        'timestamp' => date('c'),
        'database' => $dbStatus,
        'php_version' => PHP_VERSION,
    ]);
});

return $router;
