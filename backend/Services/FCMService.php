<?php
/**
 * DatingTP - Firebase Cloud Messaging Service
 * HTTP v1 API Implementation
 */

namespace App\Services;

// Composer autoload (Google API Client için)
if (file_exists(__DIR__ . '/../vendor/autoload.php')) {
    require_once __DIR__ . '/../vendor/autoload.php';
}

class FCMService
{
    /** @var string */
    private $projectId;
    /** @var string */
    private $serviceAccountPath;
    /** @var string|null */
    private $cachedAccessToken = null;
    /** @var int|null */
    private $tokenExpiryTime = null;

    public function __construct()
    {
        $appConfig = require __DIR__ . '/../config/app.php';
        $this->projectId = $appConfig['firebase']['project_id'] ?? 'datingtp-firebase';
        $this->serviceAccountPath = __DIR__ . '/../config/firebase-service-account.json';
    }

    /**
     * OAuth2 Access Token al (cache ile)
     */
    private function getAccessToken(): string
    {
        // Token cache'de var mı ve geçerli mi?
        if ($this->cachedAccessToken && $this->tokenExpiryTime && time() < $this->tokenExpiryTime) {
            return $this->cachedAccessToken;
        }

        // Service account dosyası var mı kontrol et
        if (!file_exists($this->serviceAccountPath)) {
            throw new \Exception("Firebase service account file not found: {$this->serviceAccountPath}");
        }

        try {
            $client = new \Google\Client();
            $client->setAuthConfig($this->serviceAccountPath);
            $client->addScope('https://www.googleapis.com/auth/firebase.messaging');

            $token = $client->fetchAccessTokenWithAssertion();

            if (isset($token['error'])) {
                throw new \Exception("Failed to get access token: " . $token['error']);
            }

            $this->cachedAccessToken = $token['access_token'];
            // Token 1 saat geçerli, 5 dakika erken yenile
            $this->tokenExpiryTime = time() + 3300;

            return $this->cachedAccessToken;

        } catch (\Exception $e) {
            $this->logError("Access token error: " . $e->getMessage());
            throw $e;
        }
    }

    /**
     * Tek kullanıcıya bildirim gönder (tüm cihazlarına)
     */
    public function sendToUser(int $userId, string $title, string $body, array $data = [], string $priority = 'high'): bool
    {
        $db = \App\Core\Database::getInstance();

        // Kullanıcının aktif cihazlarını al
        $devices = $db->query(
            "SELECT fcm_token, device_type FROM user_devices WHERE user_id = ? AND is_active = 1",
            [$userId]
        )->fetchAll();

        if (empty($devices)) {
            $this->logError("No active devices found for user: {$userId}");
            return false;
        }

        $successCount = 0;
        foreach ($devices as $device) {
            $sent = $this->sendToToken($device['fcm_token'], $title, $body, $data, $priority);
            if ($sent) {
                $successCount++;
            }
        }

        return $successCount > 0;
    }

    /**
     * FCM Token'a bildirim gönder
     */
    public function sendToToken(string $token, string $title, string $body, array $data = [], string $priority = 'high'): bool
    {
        $url = "https://fcm.googleapis.com/v1/projects/{$this->projectId}/messages:send";

        // Payload oluştur
        $message = [
            'message' => [
                'token' => $token,
                'notification' => [
                    'title' => $title,
                    'body' => $body,
                ],
                'data' => $this->prepareDataPayload($data),
                'android' => $this->getAndroidConfig($priority),
                'apns' => $this->getApnsConfig($title, $body, $priority),
            ],
        ];

        try {
            $accessToken = $this->getAccessToken();

            $headers = [
                'Authorization: Bearer ' . $accessToken,
                'Content-Type: application/json',
            ];

            $ch = curl_init($url);
            curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
            curl_setopt($ch, CURLOPT_POST, true);
            curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($message));
            curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);

            $response = curl_exec($ch);
            $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
            curl_close($ch);

            if ($httpCode !== 200) {
                $this->logError("FCM API error (HTTP {$httpCode}): {$response}");

                // Token geçersizse cihazı deaktif et
                if ($httpCode === 404 || ($httpCode === 400 && strpos($response, 'invalid-argument') !== false)) {
                    $this->deactivateToken($token);
                }

                return false;
            }

            return true;

        } catch (\Exception $e) {
            $this->logError("FCM send error: " . $e->getMessage());
            return false;
        }
    }

    /**
     * Toplu bildirim gönder (batch)
     */
    public function sendBatch(array $tokens, string $title, string $body, array $data = []): array
    {
        $results = [
            'success' => 0,
            'failed' => 0,
            'errors' => [],
        ];

        foreach ($tokens as $token) {
            $sent = $this->sendToToken($token, $title, $body, $data);
            if ($sent) {
                $results['success']++;
            } else {
                $results['failed']++;
                $results['errors'][] = $token;
            }
        }

        return $results;
    }

    /**
     * Data payload hazırla (FCM data sadece string kabul eder)
     */
    private function prepareDataPayload(array $data): array
    {
        $prepared = [];
        foreach ($data as $key => $value) {
            $prepared[$key] = is_array($value) ? json_encode($value) : (string) $value;
        }
        return $prepared;
    }

    /**
     * Android konfigürasyonu
     */
    private function getAndroidConfig(string $priority): array
    {
        return [
            'priority' => $priority === 'high' ? 'HIGH' : 'NORMAL', // V1 API requires uppercase
            'notification' => [
                'sound' => 'default',
                'channel_id' => 'high_importance_channel',
                'notification_priority' => $priority === 'high' ? 'PRIORITY_HIGH' : 'PRIORITY_DEFAULT',
                'default_vibrate_timings' => true,
            ],
        ];
    }

    /**
     * iOS (APNS) konfigürasyonu
     */
    private function getApnsConfig(string $title, string $body, string $priority): array
    {
        return [
            'headers' => [
                'apns-priority' => $priority === 'high' ? '10' : '5',
            ],
            'payload' => [
                'aps' => [
                    'alert' => [
                        'title' => $title,
                        'body' => $body,
                    ],
                    'sound' => 'default',
                    'badge' => 1,
                    'mutable-content' => 1, // Notification service extension için
                ],
            ],
        ];
    }

    /**
     * Geçersiz token'ı deaktif et
     */
    private function deactivateToken(string $token): void
    {
        $db = \App\Core\Database::getInstance();
        $db->query(
            "UPDATE user_devices SET is_active = 0, updated_at = NOW() WHERE fcm_token = ?",
            [$token]
        );
    }

    /**
     * Hata logla
     */
    private function logError(string $message): void
    {
        $logFile = __DIR__ . '/../logs/fcm_errors.log';
        $logDir = dirname($logFile);

        if (!is_dir($logDir)) {
            mkdir($logDir, 0755, true);
        }

        $logMessage = '[' . date('Y-m-d H:i:s') . '] ' . $message . PHP_EOL;
        file_put_contents($logFile, $logMessage, FILE_APPEND);
    }
}
