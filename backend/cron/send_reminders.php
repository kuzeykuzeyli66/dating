<?php
/**
 * DatingTP - Hatırlatma Botu Cron Job
 * 
 * İnaktif kullanıcılara otomatik mesaj gönderir
 * 
 * Cron: Her 15 dakikada bir çalıştır
 * 0,15,30,45 * * * * php /path/to/cron/send_reminders.php
 */

error_reporting(E_ALL);
ini_set('display_errors', 0);
ini_set('log_errors', 1);

chdir(dirname(__DIR__));

require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../Core/Database.php';
require_once __DIR__ . '/../Services/FCMService.php';
require_once __DIR__ . '/../Services/NotificationService.php';
require_once __DIR__ . '/../Services/TranslationHelper.php';

use App\Core\Database;
use App\Services\TranslationHelper;

class ReminderBot
{
    private $db;
    private $logPrefix;
    private $testMode = false;

    public function __construct()
    {
        $this->db = Database::getInstance();
        $this->logPrefix = date('Y-m-d H:i:s') . ' [ReminderBot]';

        // Test modu kontrolü
        if (defined('REMINDER_BOT_TEST_MODE') && REMINDER_BOT_TEST_MODE === true) {
            $this->testMode = true;
            $this->log("⚠️ TEST MODU AKTİF");
        }
    }

    public function run(): void
    {
        $this->log("=== HATIRLATMA BOTU BAŞLADI ===");
        $this->log("Test modu: " . ($this->testMode ? "EVET" : "HAYIR"));

        $settings = $this->getActiveSettings();

        if (empty($settings)) {
            $this->log("Aktif ayar yok.");
            return;
        }

        $this->log("Aktif ayar: " . count($settings));

        foreach ($settings as $setting) {
            $this->processSetting($setting);
        }

        $this->log("=== HATIRLATMA BOTU BİTTİ ===");
    }

    private function getActiveSettings(): array
    {
        return $this->db->query("SELECT * FROM reminder_settings WHERE is_active = 1 ORDER BY priority ASC")->fetchAll();
    }

    private function processSetting(array $setting): void
    {
        $hours = $setting['hours_inactive'];
        $this->log("--- $hours saat ---");

        try {
            $users = $this->findUsers($hours);

            if (empty($users)) {
                $this->log("  Kullanıcı yok");
                return;
            }

            $this->log("  " . count($users) . " kullanıcı bulundu");

            foreach ($users as $user) {
                $this->processUser($user, $setting);
            }
        } catch (Exception $e) {
            $this->log("  ❌ HATA: " . $e->getMessage());
        }
    }

    private function findUsers(int $hours): array
    {
        // TEST MODU: HİÇBİR ŞART YOK
        if ($this->testMode) {
            $this->log("  [TEST] Kullanıcı aranıyor...");

            $sql = "SELECT id, nickname, gender, email, last_online_at, city_id, 0 as hours_inactive FROM users WHERE type = 'customer' ORDER BY RAND() LIMIT 3";
            $users = $this->db->query($sql)->fetchAll();

            $this->log("  [TEST] Customer: " . count($users));

            if (empty($users)) {
                $sql = "SELECT id, nickname, gender, email, last_online_at, city_id, 0 as hours_inactive FROM users ORDER BY RAND() LIMIT 3";
                $users = $this->db->query($sql)->fetchAll();
                $this->log("  [TEST] Herhangi user: " . count($users));
            }

            return $users;
        }

        // NORMAL MOD
        return $this->db->query("
            SELECT u.id, u.nickname, u.gender, u.email, u.last_online_at, u.city_id, u.language_code,
                   TIMESTAMPDIFF(HOUR, u.last_online_at, NOW()) as hours_inactive
            FROM users u
            WHERE u.type = 'customer'
            AND u.deleted_at IS NULL
            AND u.is_banned = 0
            AND u.last_online_at IS NOT NULL
            AND u.last_online_at <= DATE_SUB(NOW(), INTERVAL ? HOUR)
            AND u.last_online_at > DATE_SUB(NOW(), INTERVAL ? HOUR)
            LIMIT 50
        ", [$hours, $hours + 3])->fetchAll();
    }

    private function processUser(array $user, array $setting): void
    {
        $this->log("  → {$user['nickname']} (ID:{$user['id']})");

        try {
            // Aktif arama kontrolü - kullanıcı şu an aramadaysa mesaj gönderme
            if ($this->hasActiveCall($user['id'])) {
                $this->log("    📞 Aktif araması var, atlanıyor");
                return;
            }

            // Bot seç
            $bot = $this->selectBot($user);
            if (!$bot) {
                $this->log("    Bot yok!");
                return;
            }
            $this->log("    Bot: {$bot['nickname']}");

            // Engel kontrolü - kullanıcı bu botu engellediyse atla
            $blocked = $this->db->query(
                "SELECT 1 FROM user_blocks WHERE blocker_id = ? AND blocked_id = ?",
                [$user['id'], $bot['id']]
            )->fetch();
            if ($blocked) {
                $this->log("    ⛔ Kullanıcı botu engellemiş, atlanıyor");
                return;
            }

            // Conversation bul/oluştur
            $convId = $this->findOrCreateConversation($bot['id'], $user['id']);

            // Mesaj seç
            $languageCode = $user['language_code'] ?? 'tr';
            $message = $this->selectMessage($setting['id'], $user['gender'] ?? 'male', $languageCode);
            if (!$message) {
                $this->log("    Mesaj şablonu yok!");
                return;
            }

            // Mesaj gönder
            $this->sendMessage($convId, $bot['id'], $user['id'], $message);
            $this->log("    ✅ Mesaj gönderildi: " . substr($message['message_text'], 0, 30) . "...");

            // Log kaydet
            $this->createLog($user['id'], $bot['id'], $setting['id'], $message['id'], $convId, 1, $user['hours_inactive'] ?? 0, 'success', null);

        } catch (Exception $e) {
            $this->log("    ❌ " . $e->getMessage());
        }
    }

    private function hasActiveCall(int $userId): bool
    {
        $activeCall = $this->db->query("
            SELECT 1 FROM bot_call_history
            WHERE user_id = ?
            AND duration_seconds = 0
            AND created_at >= DATE_SUB(NOW(), INTERVAL 15 MINUTE)
            LIMIT 1
        ", [$userId])->fetch();

        return !empty($activeCall);
    }

    private function selectBot(array $user): ?array
    {
        $onlineCondition = $this->testMode ? '' : 'AND u.is_online = 1';

        return $this->db->query("
            SELECT u.id, u.nickname FROM users u
            WHERE u.type = 'bot' AND u.deleted_at IS NULL $onlineCondition
            ORDER BY RAND() LIMIT 1
        ")->fetch() ?: null;
    }

    private function selectMessage(int $settingId, string $gender, string $languageCode): ?array
    {
        // Dile göre mesaj ara
        $msg = $this->db->query("
            SELECT * FROM reminder_messages
            WHERE is_active = 1
            AND (setting_id = ? OR setting_id IS NULL)
            AND (gender_target = 'all' OR gender_target = ?)
            AND language_code = ?
            ORDER BY RAND() LIMIT 1
        ", [$settingId, $gender, $languageCode])->fetch();

        if ($msg)
            return $msg;

        // Fallback: TR
        return $this->db->query("
            SELECT * FROM reminder_messages
            WHERE is_active = 1
            AND (setting_id = ? OR setting_id IS NULL)
            AND (gender_target = 'all' OR gender_target = ?)
            AND language_code = 'tr'
            ORDER BY RAND() LIMIT 1
        ", [$settingId, $gender])->fetch() ?: null;
    }

    private function findOrCreateConversation(int $botId, int $userId): int
    {
        $conv = $this->db->query("
            SELECT id FROM conversations
            WHERE (user1_id = ? AND user2_id = ?) OR (user1_id = ? AND user2_id = ?)
        ", [$botId, $userId, $userId, $botId])->fetch();

        if ($conv)
            return (int) $conv['id'];

        $this->db->query("INSERT INTO conversations (user1_id, user2_id, created_at) VALUES (?, ?, NOW())", [$botId, $userId]);
        return (int) $this->db->lastInsertId();
    }

    private function sendMessage(int $convId, int $botId, int $userId, array $message): void
    {
        $content = $message['message_type'] === 'text' ? $message['message_text'] : $message['media_path'];

        $this->db->query("
            INSERT INTO messages (conversation_id, sender_id, receiver_id, message_type, content, is_from_reminder_bot, created_at)
            VALUES (?, ?, ?, ?, ?, 1, NOW())
        ", [$convId, $botId, $userId, $message['message_type'], $content]);

        // Mesaj text ise müşterinin diline çevir
        if ($message['message_type'] === 'text') {
            try {
                $newMsgId = (int) $this->db->lastInsertId();
                $custLang = $this->db->query("SELECT language_code FROM users WHERE id = ?", [$userId])->fetch();
                $langCode = $custLang['language_code'] ?? 'tr';
                if ($langCode !== 'tr' && $newMsgId > 0) {
                    TranslationHelper::translate($content, $langCode, $newMsgId);
                }
            } catch (\Exception $e) {
                $this->log("    ⚠️ Çeviri hatası: " . $e->getMessage());
            }
        }

        $preview = substr($message['message_text'], 0, 100);
        $this->db->query("UPDATE conversations SET last_message_at = NOW(), last_message_preview = ? WHERE id = ?", [$preview, $convId]);

        $this->db->query("UPDATE reminder_messages SET usage_count = usage_count + 1 WHERE id = ?", [$message['id']]);

        // Push notification gönder
        try {
            $bot = $this->db->query("SELECT nickname FROM users WHERE id = ?", [$botId])->fetch();
            \App\Services\NotificationService::sendMessageNotification(
                $userId,
                $botId,
                $bot['nickname'] ?? 'Bir kullanıcı',
                substr($message['message_text'], 0, 50),
                $convId
            );
        } catch (Exception $e) {
            $this->log("    ⚠️ Notification hatası: " . $e->getMessage());
        }
    }

    private function createLog(int $customerId, int $botId, int $settingId, ?int $messageId, ?int $conversationId, int $messagesSent, int $hoursInactive, string $status, ?string $error): void
    {
        try {
            $this->db->query("
                INSERT INTO reminder_logs (customer_id, bot_id, setting_id, message_id, conversation_id, messages_sent, hours_inactive, status, error_message)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            ", [$customerId, $botId, $settingId, $messageId, $conversationId, $messagesSent, $hoursInactive, $status, $error]);
        } catch (Exception $e) {
            // Skip
        }
    }

    private function log(string $message): void
    {
        echo $this->logPrefix . " " . $message . "\n";

        $logFile = dirname(__DIR__) . '/logs/reminder_bot.log';
        $logDir = dirname($logFile);
        if (!is_dir($logDir))
            @mkdir($logDir, 0755, true);
        @file_put_contents($logFile, $this->logPrefix . " " . $message . "\n", FILE_APPEND);
    }
}

// ÇALIŞTIR
if (php_sapi_name() !== 'cli')
    echo "<pre>";

$bot = new ReminderBot();
$bot->run();

if (php_sapi_name() !== 'cli')
    echo "</pre>";
