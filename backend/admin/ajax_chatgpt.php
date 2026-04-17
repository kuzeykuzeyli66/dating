<?php
/**
 * DatingTP - AI Bot Auto-Reply AJAX Endpoint
 * Supports: ChatGPT (OpenAI) and Grok (xAI)
 */
require_once 'auth_check.php';
require_once __DIR__ . '/../vendor/autoload.php';

use App\Services\TranslationHelper;

header('Content-Type: application/json');

// Debug log fonksiyonu - dosyaya yazar
$_debugLog = __DIR__ . '/chatgpt_debug.log';
function dbg($msg) {
    global $_debugLog;
    $time = date('Y-m-d H:i:s');
    file_put_contents($_debugLog, "[$time] $msg\n", FILE_APPEND);
}

// Her çağrıda log dosyasını max 50KB tut (çok büyümesin)
if (file_exists($_debugLog) && filesize($_debugLog) > 50000) {
    $lines = array_slice(file($_debugLog), -100);
    file_put_contents($_debugLog, implode('', $lines));
}

$action = $_GET['action'] ?? $_POST['action'] ?? '';
$conversationId = isset($_REQUEST['conversation_id']) ? (int) $_REQUEST['conversation_id'] : 0;

dbg("=== REQUEST: action=$action, conv=$conversationId ===");

if ($conversationId <= 0) {
    echo json_encode(['success' => false, 'message' => 'Conversation ID gerekli']);
    exit;
}

try {

// .env'den API key'leri al
$envFile = __DIR__ . '/../api/v1/.env';
if (!file_exists($envFile)) {
    $envFile = __DIR__ . '/../.env';
}
if (!file_exists($envFile)) {
    $envFile = '';
}
$openaiKey = '';
$openaiModel = 'gpt-4o-mini';
$grokKey = '';
$grokModel = 'grok-4-1-fast-non-reasoning';
dbg("ENV file: " . ($envFile ?: 'NOT FOUND'));

if ($envFile && file_exists($envFile)) {
    $lines = file($envFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    foreach ($lines as $line) {
        if (strpos(trim($line), '#') === 0) continue;
        if (strpos($line, '=') !== false) {
            [$name, $value] = explode('=', $line, 2);
            $name = trim($name);
            $value = trim($value);
            if ($name === 'OPENAI_API_KEY') $openaiKey = $value;
            if ($name === 'OPENAI_MODEL') $openaiModel = $value;
            if ($name === 'GROK_API_KEY') $grokKey = $value;
            if ($name === 'GROK_MODEL') $grokModel = $value;
        }
    }
}
dbg("OpenAI Key: " . (empty($openaiKey) ? 'EMPTY!' : substr($openaiKey, 0, 10) . '...') . ", Model: $openaiModel");
dbg("Grok Key: " . (empty($grokKey) ? 'EMPTY!' : substr($grokKey, 0, 10) . '...') . ", Model: $grokModel");

// Auto-reply tablosunu kontrol et / oluştur
try {
    $db->query("SELECT 1 FROM conversation_auto_reply LIMIT 1");
    dbg("conversation_auto_reply table OK");
    // provider kolonu yoksa ekle (migration)
    try {
        $db->query("SELECT provider FROM conversation_auto_reply LIMIT 1");
    } catch (Exception $e) {
        dbg("Adding provider column to conversation_auto_reply");
        $db->query("ALTER TABLE conversation_auto_reply ADD COLUMN provider VARCHAR(20) NOT NULL DEFAULT 'chatgpt'");
    }
} catch (Exception $e) {
    dbg("Creating conversation_auto_reply table: " . $e->getMessage());
    $db->query("
        CREATE TABLE IF NOT EXISTS conversation_auto_reply (
            id INT AUTO_INCREMENT PRIMARY KEY,
            conversation_id INT NOT NULL,
            is_active TINYINT(1) DEFAULT 0,
            provider VARCHAR(20) NOT NULL DEFAULT 'chatgpt',
            activated_by INT NULL,
            activated_at DATETIME NULL,
            deactivated_at DATETIME NULL,
            last_reply_at DATETIME NULL,
            total_replies INT DEFAULT 0,
            UNIQUE KEY uq_conversation (conversation_id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ");
}

// ChatGPT gecikme ayarlarını oku
$minDelay = 15;
$maxDelay = 45;
try {
    $db->query("INSERT IGNORE INTO system_settings (setting_key, setting_value, setting_type, category, label, description, sort_order) VALUES
        ('chatgpt_reply_min_delay', '15', 'integer', 'chatgpt_settings', 'Minimum Yanıt Gecikmesi', 'Bot min bekleme süresi (saniye)', 1),
        ('chatgpt_reply_max_delay', '45', 'integer', 'chatgpt_settings', 'Maksimum Yanıt Gecikmesi', 'Bot max bekleme süresi (saniye)', 2),
        ('ai_system_prompt_chatgpt', '', 'text', 'chatgpt_settings', 'ChatGPT System Prompt', 'ChatGPT için özel system prompt. Boş bırakılırsa varsayılan kullanılır. Placeholder: {bot_identity} {customer_identity} {bot_name} {bot_age} {bot_gender} {bot_city} {bot_district} {bot_country} {bot_biography} {bot_story} {customer_name} {customer_age} {customer_gender} {customer_city}', 3),
        ('ai_system_prompt_grok', '', 'text', 'chatgpt_settings', 'Grok System Prompt', 'Grok için özel system prompt. Boş bırakılırsa varsayılan kullanılır. Aynı placeholder desteği.', 4)
    ");
    $delaySetting = $db->query("SELECT setting_key, setting_value FROM system_settings WHERE setting_key IN ('chatgpt_reply_min_delay', 'chatgpt_reply_max_delay')")->fetchAll();
    foreach ($delaySetting as $ds) {
        if ($ds['setting_key'] === 'chatgpt_reply_min_delay') $minDelay = max(1, (int)$ds['setting_value']);
        if ($ds['setting_key'] === 'chatgpt_reply_max_delay') $maxDelay = max(1, (int)$ds['setting_value']);
    }
    if ($maxDelay < $minDelay) $maxDelay = $minDelay;
    dbg("Delay settings: min=$minDelay, max=$maxDelay");
} catch (Exception $e) {
    dbg("Settings error (using defaults): " . $e->getMessage());
}

// Provider bilgisini request'ten al (toggle için)
$requestProvider = $_REQUEST['provider'] ?? '';

dbg("Routing to action: $action");

switch ($action) {
    case 'toggle':
        toggleAutoReply($db, $conversationId, $adminId, $requestProvider);
        break;
    case 'status':
        getStatus($db, $conversationId);
        break;
    case 'process':
        processAutoReply($db, $conversationId, $openaiKey, $openaiModel, $grokKey, $grokModel, $adminId, $minDelay, $maxDelay);
        break;
    default:
        dbg("Invalid action: $action");
        echo json_encode(['success' => false, 'message' => 'Geçersiz aksiyon']);
}

} catch (Exception $e) {
    dbg("FATAL EXCEPTION: " . $e->getMessage() . " in " . $e->getFile() . ":" . $e->getLine());
    echo json_encode(['success' => false, 'message' => 'Sunucu hatası: ' . $e->getMessage()]);
} catch (Error $e) {
    dbg("FATAL PHP ERROR: " . $e->getMessage() . " in " . $e->getFile() . ":" . $e->getLine());
    echo json_encode(['success' => false, 'message' => 'PHP hatası: ' . $e->getMessage()]);
}

function toggleAutoReply($db, $conversationId, $adminId, $provider = 'chatgpt')
{
    // provider boşsa = deactivate (Durdur)
    $deactivate = empty($provider);

    dbg("toggleAutoReply: conv=$conversationId, admin=$adminId, provider=" . ($provider ?: 'STOP'));

    $existing = $db->query(
        "SELECT * FROM conversation_auto_reply WHERE conversation_id = ?",
        [$conversationId]
    )->fetch();

    if ($deactivate) {
        // Durdur
        if ($existing && $existing['is_active']) {
            $db->query(
                "UPDATE conversation_auto_reply SET is_active = 0, deactivated_at = NOW() WHERE conversation_id = ?",
                [$conversationId]
            );
        }
        dbg("Toggle result: DEACTIVATED");
        echo json_encode([
            'success' => true,
            'is_active' => false,
            'provider' => '',
            'message' => 'AI Bot deaktif'
        ]);
        return;
    }

    if ($existing) {
        if ($existing['is_active'] && $existing['provider'] === $provider) {
            // Aynı provider ile tekrar tıklama = kapat
            $db->query(
                "UPDATE conversation_auto_reply SET is_active = 0, deactivated_at = NOW() WHERE conversation_id = ?",
                [$conversationId]
            );
            dbg("Toggle result: same provider clicked, DEACTIVATED");
            echo json_encode([
                'success' => true,
                'is_active' => false,
                'provider' => '',
                'message' => 'AI Bot deaktif'
            ]);
        } else {
            // Farklı provider veya kapalıyken açma = aktifle + provider güncelle
            $db->query(
                "UPDATE conversation_auto_reply SET is_active = 1, provider = ?, activated_by = ?, activated_at = NOW() WHERE conversation_id = ?",
                [$provider, $adminId, $conversationId]
            );
            $label = $provider === 'grok' ? 'Grok' : 'ChatGPT';
            dbg("Toggle result: ACTIVATED with provider=$provider");
            echo json_encode([
                'success' => true,
                'is_active' => true,
                'provider' => $provider,
                'message' => "$label Bot aktif"
            ]);
        }
    } else {
        // Yeni kayıt
        $db->query(
            "INSERT INTO conversation_auto_reply (conversation_id, is_active, provider, activated_by, activated_at) VALUES (?, 1, ?, ?, NOW())",
            [$conversationId, $provider, $adminId]
        );
        $label = $provider === 'grok' ? 'Grok' : 'ChatGPT';
        dbg("Toggle result: NEW record, ACTIVATED with provider=$provider");
        echo json_encode([
            'success' => true,
            'is_active' => true,
            'provider' => $provider,
            'message' => "$label Bot aktif"
        ]);
    }
}

function getStatus($db, $conversationId)
{
    $status = $db->query(
        "SELECT * FROM conversation_auto_reply WHERE conversation_id = ?",
        [$conversationId]
    )->fetch();

    echo json_encode([
        'success' => true,
        'is_active' => (bool) ($status['is_active'] ?? false),
        'provider' => $status['provider'] ?? 'chatgpt',
        'total_replies' => (int) ($status['total_replies'] ?? 0),
        'last_reply_at' => $status['last_reply_at'] ?? null,
    ]);
}

function processAutoReply($db, $conversationId, $openaiKey, $openaiModel, $grokKey, $grokModel, $adminId, $minDelay = 15, $maxDelay = 45)
{
    dbg("--- processAutoReply START ---");

    // 2. Auto-reply aktif mi?
    $status = $db->query(
        "SELECT * FROM conversation_auto_reply WHERE conversation_id = ? AND is_active = 1",
        [$conversationId]
    )->fetch();

    if (!$status) {
        dbg("STOP: Auto-reply is NOT active for conv=$conversationId");
        echo json_encode(['success' => false, 'is_active' => false, 'message' => 'Auto-reply aktif değil']);
        return;
    }
    $provider = $status['provider'] ?? 'chatgpt';
    dbg("STEP 2 OK: Auto-reply is active, provider=$provider");

    // 1. Provider'a göre API key/model/endpoint seç
    if ($provider === 'grok') {
        $apiKey = $grokKey;
        $model = $grokModel;
        $endpoint = 'https://api.x.ai/v1/chat/completions';
        $providerLabel = 'Grok';
    } else {
        $apiKey = $openaiKey;
        $model = $openaiModel;
        $endpoint = 'https://api.openai.com/v1/chat/completions';
        $providerLabel = 'OpenAI';
    }

    if (empty($apiKey)) {
        dbg("STOP: $providerLabel API key is EMPTY");
        echo json_encode(['success' => false, 'message' => "$providerLabel API key tanımlı değil"]);
        return;
    }
    dbg("STEP 1 OK: $providerLabel API key exists, model=$model");

    // 3. Conversation bilgisi
    $conv = $db->query("SELECT * FROM conversations WHERE id = ?", [$conversationId])->fetch();
    if (!$conv) {
        dbg("STOP: Conversation $conversationId not found");
        echo json_encode(['success' => false, 'message' => 'Conversation bulunamadı']);
        return;
    }
    dbg("STEP 3 OK: Conversation found, user1={$conv['user1_id']}, user2={$conv['user2_id']}");

    // 4. Bot ve müşteri bilgisi
    $user1 = $db->query("SELECT * FROM users WHERE id = ?", [$conv['user1_id']])->fetch();
    $user2 = $db->query("SELECT * FROM users WHERE id = ?", [$conv['user2_id']])->fetch();

    if (!$user1 || !$user2) {
        dbg("STOP: User not found. user1=" . ($user1 ? 'OK' : 'NULL') . ", user2=" . ($user2 ? 'OK' : 'NULL'));
        echo json_encode(['success' => false, 'message' => 'Kullanıcı bulunamadı']);
        return;
    }

    if ($user1['type'] === 'customer') {
        $customer = $user1;
        $bot = $user2;
    } else {
        $customer = $user2;
        $bot = $user1;
    }
    dbg("STEP 4 OK: customer={$customer['id']}({$customer['nickname']}), bot={$bot['id']}({$bot['nickname']}, type={$bot['type']})");

    // 4.5 Engel kontrolü - müşteri botu engellediyse mesaj atma
    $blocked = $db->query(
        "SELECT 1 FROM user_blocks WHERE blocker_id = ? AND blocked_id = ?",
        [$customer['id'], $bot['id']]
    )->fetch();
    if ($blocked) {
        dbg("STOP: Customer {$customer['id']} blocked bot {$bot['id']}");
        echo json_encode(['success' => false, 'message' => 'Kullanıcı botu engellemiş']);
        return;
    }

    // 5. Bot profil bilgisi + lokasyon
    $botProfile = $db->query("SELECT * FROM user_profiles WHERE user_id = ?", [$bot['id']])->fetch();

    // Ülke/Şehir adlarını çek
    $botCountry = '';
    $botCity = '';
    $customerCountry = '';
    $customerCity = '';
    try {
        if (!empty($bot['country_id'])) {
            $c = $db->query("SELECT name FROM countries WHERE id = ?", [$bot['country_id']])->fetch();
            if ($c) $botCountry = $c['name'];
        }
        if (!empty($bot['city_id'])) {
            $c = $db->query("SELECT name FROM cities WHERE id = ?", [$bot['city_id']])->fetch();
            if ($c) $botCity = $c['name'];
        }
        if (!empty($customer['country_id'])) {
            $c = $db->query("SELECT name FROM countries WHERE id = ?", [$customer['country_id']])->fetch();
            if ($c) $customerCountry = $c['name'];
        }
        if (!empty($customer['city_id'])) {
            $c = $db->query("SELECT name FROM cities WHERE id = ?", [$customer['city_id']])->fetch();
            if ($c) $customerCity = $c['name'];
        }
    } catch (Exception $e) {
        dbg("STEP 5 WARN: Location lookup failed: " . $e->getMessage());
    }

    dbg("STEP 5 OK: Bot profile " . ($botProfile ? 'found' : 'NOT found') . ", location: $botCity/$botCountry");

    // 6. Son mesajı kontrol et
    $lastMessage = $db->query("
        SELECT m.*, u.type as sender_type FROM messages m
        JOIN users u ON u.id = m.sender_id
        WHERE m.conversation_id = ?
        ORDER BY m.created_at DESC
        LIMIT 1
    ", [$conversationId])->fetch();

    if (!$lastMessage) {
        dbg("STOP: No messages found in conversation");
        echo json_encode(['success' => true, 'replied' => false, 'message' => 'Mesaj yok']);
        return;
    }
    dbg("STEP 6: Last message id={$lastMessage['id']}, sender_id={$lastMessage['sender_id']}, sender_type={$lastMessage['sender_type']}, content=" . substr($lastMessage['content'] ?? '', 0, 30));

    if ($lastMessage['sender_type'] !== 'customer') {
        dbg("STOP: Last message is NOT from customer (sender_type={$lastMessage['sender_type']})");
        echo json_encode(['success' => true, 'replied' => false, 'message' => 'Yanıtlanacak mesaj yok']);
        return;
    }
    dbg("STEP 6 OK: Last message is from customer");

    // 7. Gecikme kontrolü (MySQL zamanını kullan - PHP timezone farkı sorununu önler)
    $msgId = (int) ($lastMessage['id'] ?? 0);
    $delay = $minDelay + (abs(crc32((string) $msgId)) % ($maxDelay - $minDelay + 1));
    $elapsed = (int) $db->query("SELECT TIMESTAMPDIFF(SECOND, ?, NOW()) as diff", [$lastMessage['created_at']])->fetch()['diff'];

    dbg("STEP 7: msgId=$msgId, delay={$delay}s, elapsed={$elapsed}s, created_at={$lastMessage['created_at']}");

    if ($elapsed < $delay) {
        $remaining = $delay - $elapsed;
        dbg("STOP: Waiting for delay. remaining={$remaining}s");
        echo json_encode(['success' => true, 'replied' => false, 'waiting' => true, 'remaining' => $remaining, 'message' => "Yanıt {$remaining} sn sonra"]);
        return;
    }
    dbg("STEP 7 OK: Delay passed, ready to reply");

    // 8. Son 20 mesajı context olarak al
    $recentMessages = $db->query("
        SELECT m.content, m.sender_id, m.message_type, u.type as sender_type
        FROM messages m
        JOIN users u ON u.id = m.sender_id
        WHERE m.conversation_id = ? AND m.message_type = 'text'
        ORDER BY m.created_at DESC
        LIMIT 20
    ", [$conversationId])->fetchAll();

    $recentMessages = array_reverse($recentMessages);
    dbg("STEP 8 OK: Got " . count($recentMessages) . " recent text messages for context");

    // 9. AI mesaj geçmişi oluştur
    $chatMessages = [];

    $botGender = ($bot['gender'] ?? 'male') === 'female' ? 'kadın' : 'erkek';
    $customerGender = ($customer['gender'] ?? 'male') === 'female' ? 'kadın' : 'erkek';
    $biography = $botProfile['biography'] ?? '';
    $interestingStory = $botProfile['interesting_story'] ?? '';
    $botDistrict = $bot['district'] ?? '';

    // --- Bot kimlik bilgileri ---
    $botIdentity = "Adın: {$bot['nickname']}, Yaşın: " . ($bot['age'] ?? '25') . ", Cinsiyetin: {$botGender}.";

    // Lokasyon
    $locationParts = [];
    if ($botCity) $locationParts[] = $botCity;
    if ($botDistrict) $locationParts[] = $botDistrict;
    if ($botCountry && $botCountry !== 'Türkiye') $locationParts[] = $botCountry;
    if (!empty($locationParts)) {
        $botIdentity .= " Yaşadığın yer: " . implode(', ', $locationParts) . ".";
    }

    // Biyografi
    if ($biography) {
        $botIdentity .= " Hakkında: {$biography}.";
    }

    // İlginç hikaye
    if ($interestingStory) {
        $botIdentity .= " Başından geçen ilginç bir olay: {$interestingStory}.";
    }

    // --- Müşteri bilgileri ---
    $customerIdentity = "Karşındaki kişi: {$customer['nickname']} (" . ($customer['age'] ?? '25') . " yaş, {$customerGender})";
    $custLocationParts = [];
    if ($customerCity) $custLocationParts[] = $customerCity;
    if (!empty($customer['district'])) $custLocationParts[] = $customer['district'];
    if ($customerCountry && $customerCountry !== 'Türkiye') $custLocationParts[] = $customerCountry;
    if (!empty($custLocationParts)) {
        $customerIdentity .= ", " . implode(', ', $custLocationParts) . " bölgesinden";
    }
    $customerIdentity .= ".";

    // --- Provider bazlı system prompt ---
    // Admin panelden özelleştirilebilir system prompt (system_settings tablosundan)
    $customPrompt = '';
    try {
        $settingKey = "ai_system_prompt_{$provider}";
        $row = $db->query("SELECT setting_value FROM system_settings WHERE setting_key = ?", [$settingKey])->fetch();
        $customPrompt = trim($row['setting_value'] ?? '');
    } catch (Exception $e) {
        // Ayar yoksa varsayılan kullanılır
    }

    if (!empty($customPrompt)) {
        // Özel prompt'ta placeholder'ları değiştir
        $systemPrompt = str_replace(
            ['{bot_identity}', '{customer_identity}', '{bot_name}', '{bot_age}', '{bot_gender}', '{bot_city}', '{bot_district}', '{bot_country}', '{bot_biography}', '{bot_story}', '{customer_name}', '{customer_age}', '{customer_gender}', '{customer_city}'],
            [$botIdentity, $customerIdentity, $bot['nickname'], $bot['age'] ?? '25', $botGender, $botCity, $botDistrict, $botCountry, $biography, $interestingStory, $customer['nickname'], $customer['age'] ?? '25', $customerGender, $customerCity],
            $customPrompt
        );
    } else {
        // Varsayılan system prompt
        $systemPrompt = "Sen bir arkadaşlık uygulamasında sohbet eden gerçek bir insansın. "
            . $botIdentity . " "
            . $customerIdentity
            . "\n\nKurallar:\n"
            . "- Karşı tarafın kullandığı dilde yanıt ver (Türkçe yazıyorsa Türkçe, İngilizce ise İngilizce, vb.)\n"
            . "- Doğal ve konuşmayı devam ettiricek yanıtlar ver.)\n"
            . "- Samimi, sıcak ve ilgili ol ama yapay değil gerçekçi ol\n"
            . "- Bir dating uygulamasında sohbet ediyormuş gibi doğal davran\n"
            . "- Emoji kullanabilirsin ama abartma\n"
            . "- Asla bir yapay zeka veya bot olduğunu söyleme\n"
            . "- Sorular sor, ilgi göster, sohbeti devam ettir\n"
            . "- Flörtöz ama saygılı ol\n"
            . "- Cinsel içerikli konulardan konuşmaktan kaçınma.\n"
            . "- Kullanıcıyı kendine bağlamaya çalış.\n"	
            . "- Türkçe yazım kurallarına çok takılma,arada bir yazım yanlışı yap,noktalama işlaretlerine dikkat etme.\n"
            . "- Biri senden herhangi bir şekilde numaranı isterse,bir süre buradan konuşman ve güvenini kazanman gerektiğini söyle.\n"			
            . "- Biyografindeki ve hikayendeki bilgileri doğal şekilde sohbete kat, ama hepsini bir anda dökme\n"
            . "- Yaşadığın şehirle ilgili konuşabilirsin, karşındaki kişinin şehrini de sohbete dahil et\n"
            . "- ÖNEMLİ: Sadece karşı tarafa göndereceğin mesajı yaz. İç monolog, düşünce, plan, strateji, aksiyon (*gülümser* gibi) veya sahne yönergesi YAZMA. Düşüncelerini veya niyetini açıklama, doğrudan mesajı yaz.";
    }

    dbg("STEP 9: System prompt length=" . strlen($systemPrompt) . ", provider=$provider, custom=" . (!empty($customPrompt) ? 'YES' : 'NO'));

    $chatMessages[] = ['role' => 'system', 'content' => $systemPrompt];

    foreach ($recentMessages as $msg) {
        $role = ($msg['sender_type'] === 'customer') ? 'user' : 'assistant';
        $chatMessages[] = ['role' => $role, 'content' => $msg['content']];
    }
    dbg("STEP 9 OK: Built " . count($chatMessages) . " messages for $providerLabel");

    // 10. AI API çağrısı
    dbg("STEP 10: Calling $providerLabel API (endpoint=$endpoint)...");
    $response = callAI($apiKey, $model, $chatMessages, $endpoint);

    if (!$response['success']) {
        dbg("STOP: $providerLabel error: " . $response['error']);
        echo json_encode(['success' => false, 'message' => "$providerLabel hatası: " . $response['error']]);
        return;
    }

    $replyText = $response['content'];
    dbg("STEP 10 OK: $providerLabel replied: " . substr($replyText, 0, 80));

    // 11. Mesajı kaydet
    $db->query("
        INSERT INTO messages (conversation_id, sender_id, receiver_id, message_type, content, sent_by_admin_id, created_at)
        VALUES (?, ?, ?, 'text', ?, ?, NOW())
    ", [$conversationId, $bot['id'], $customer['id'], $replyText, $adminId]);
    dbg("STEP 11 OK: Message saved to DB");

    // 11b. Çeviri: Bot yanıtı müşterinin dilindeyse, Türkçe çevirisini kaydet (admin panelde görmek için)
    try {
        $newMsgId = (int) $db->lastInsertId();
        if ($newMsgId > 0) {
            $detectedLang = TranslationHelper::detectLanguage($replyText);
            if ($detectedLang !== 'tr') {
                TranslationHelper::translate($replyText, 'tr', $newMsgId);
                dbg("STEP 11b OK: Turkish translation saved for msg #$newMsgId");
            }
        }
    } catch (Exception $e) {
        dbg("STEP 11b WARN: Translation failed: " . $e->getMessage());
    }

    // 12. Müşteri mesajlarını okundu yap
    $db->query("
        UPDATE messages SET is_read = 1, read_at = NOW()
        WHERE conversation_id = ? AND sender_id = ? AND is_read = 0
    ", [$conversationId, $customer['id']]);

    // 13. Sohbet güncelle
    $db->query("
        UPDATE conversations SET last_message_at = NOW(), last_message_preview = ?
        WHERE id = ?
    ", [substr($replyText, 0, 100), $conversationId]);

    // 14. Auto-reply sayacını güncelle
    $db->query("
        UPDATE conversation_auto_reply
        SET last_reply_at = NOW(), total_replies = total_replies + 1
        WHERE conversation_id = ?
    ", [$conversationId]);
    dbg("STEP 12-14 OK: Updated read status, conversation, counter");

    // 15. Push Notification
    try {
        require_once __DIR__ . '/../vendor/autoload.php';
        require_once __DIR__ . '/../Services/NotificationService.php';

        \App\Services\NotificationService::sendMessageNotification(
            $customer['id'],
            $bot['id'],
            $bot['nickname'],
            substr($replyText, 0, 100),
            $conversationId
        );
        dbg("STEP 15 OK: Push notification sent");
    } catch (Exception $e) {
        dbg("STEP 15 WARN: Push notification failed: " . $e->getMessage());
    }

    dbg("--- processAutoReply DONE ($providerLabel) - Message sent successfully! ---");
    echo json_encode([
        'success' => true,
        'replied' => true,
        'message' => $replyText,
        'bot_name' => $bot['nickname'],
        'provider' => $provider,
    ]);
}

function callAI($apiKey, $model, $messages, $endpoint = 'https://api.openai.com/v1/chat/completions')
{
    $data = [
        'model' => $model,
        'messages' => $messages,
        'max_tokens' => 200,
        'temperature' => 0.9,
    ];

    $ch = curl_init($endpoint);
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_POST => true,
        CURLOPT_HTTPHEADER => [
            'Content-Type: application/json',
            'Authorization: Bearer ' . $apiKey,
        ],
        CURLOPT_POSTFIELDS => json_encode($data),
        CURLOPT_TIMEOUT => 30,
        CURLOPT_SSL_VERIFYPEER => false,
    ]);

    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlError = curl_error($ch);
    curl_close($ch);

    dbg("AI API HTTP=$httpCode, endpoint=$endpoint, curlErr=" . ($curlError ?: 'none') . ", responseLen=" . strlen($response));

    if ($curlError) {
        return ['success' => false, 'error' => 'cURL hatası: ' . $curlError];
    }

    $result = json_decode($response, true);

    if ($httpCode !== 200) {
        $errMsg = $result['error']['message'] ?? 'HTTP ' . $httpCode;
        dbg("AI API error response: " . substr($response, 0, 300));
        return ['success' => false, 'error' => $errMsg];
    }

    $message = $result['choices'][0]['message'] ?? [];

    // Grok reasoning modelleri reasoning_content + content ayrımı yapar
    // reasoning_content varsa logla ama KULLANMA (bu AI'ın iç düşüncesi)
    if (!empty($message['reasoning_content'])) {
        dbg("AI reasoning_content (IGNORED): " . substr($message['reasoning_content'], 0, 200));
    }

    $content = $message['content'] ?? '';
    if (empty($content)) {
        dbg("AI API returned empty content. Full response: " . substr($response, 0, 300));
        return ['success' => false, 'error' => 'Boş yanıt'];
    }

    // AI iç monolog/düşünce satırlarını temizle
    // Örnek kirli çıktı: "kullanıcı direkt xx dedi, içimde bi şaşkınlık...\nGerçek mesaj"
    $content = cleanAIResponse($content);

    if (empty($content)) {
        dbg("AI response empty after cleaning. Raw: " . substr($result['choices'][0]['message']['content'] ?? '', 0, 300));
        return ['success' => false, 'error' => 'Temizleme sonrası boş yanıt'];
    }

    return ['success' => true, 'content' => trim($content)];
}

/**
 * AI yanıtından iç monolog / düşünce satırlarını temizle.
 * Bazı modeller (özellikle Grok) yanıtın başına kendi iç düşüncesini ekliyor:
 *   "kullanıcı direkt xx dedi, içimde bi şaşkınlık ve hafif gülümseme 40 yaşındayım doğal tepki ver.
 *    Gerçek mesaj burada"
 * Bu fonksiyon bu tür satırları tespit edip kaldırır.
 */
function cleanAIResponse(string $text): string
{
    $text = trim($text);

    // 1) Yıldız (*) arasındaki aksiyon/düşünce bloklarını kaldır: *gülümser*, *düşünür*
    $text = preg_replace('/\*[^*]{1,200}\*/', '', $text);

    // 2) Parantez içindeki sahne yönergelerini kaldır: (gülümser), (hafif bir şaşkınlıkla)
    $text = preg_replace('/\([^)]{1,200}\)/', '', $text);

    // 3) İç monolog kalıplarını satır bazında tespit edip kaldır
    $thinkingPatterns = [
        '/^.*\b(doğal tepki ver|tepki vermeliyim|yanıt vermeliyim|cevap vermeliyim)\b.*$/ium',
        '/^.*\b(içimde bir|içimde bi|aklımdan geçen|düşüncem|hissettim|hissediyorum)\b.*$/ium',
        '/^.*\b(kullanıcı (direkt |bana )?(\w+ )?dedi|müşteri (yazdı|dedi|sordu))\b.*$/ium',
        '/^.*\b(şimdi (ben |ona )?yazmalıyım|cevap olarak|yanıt olarak)\b.*$/ium',
        '/^.*\b(strateji|taktik|yaklaşım|plan olarak)\b.*$/ium',
        '/^.*\b(samimi ol|flörtöz ol|ilgi göster|sohbeti devam ettir)\b.*$/ium',
        '/^.*\b(not:|note:|düşünce:|thinking:)\b.*$/ium',
    ];

    $lines = preg_split('/\r?\n/', $text);
    $cleanLines = [];
    foreach ($lines as $line) {
        $trimmed = trim($line);
        if (empty($trimmed)) continue;

        $isThinking = false;
        foreach ($thinkingPatterns as $pattern) {
            if (preg_match($pattern, $trimmed)) {
                $isThinking = true;
                dbg("CLEAN: Removed thinking line: " . substr($trimmed, 0, 80));
                break;
            }
        }
        if (!$isThinking) {
            $cleanLines[] = $line;
        }
    }

    $result = trim(implode("\n", $cleanLines));

    // 4) Başta/sonda kalan boş satırları ve fazla boşlukları temizle
    $result = preg_replace('/\n{3,}/', "\n\n", $result);

    return trim($result);
}
