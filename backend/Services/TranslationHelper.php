<?php
/**
 * DatingTP - Mesaj Çeviri Servisi
 * OpenAI kullanarak mesaj çevirisi yapar ve cache'ler.
 */

namespace App\Services;

use App\Core\Database;

class TranslationHelper
{
    private static ?string $apiKey = null;

    /**
     * OpenAI API key'i .env'den oku
     */
    private static function getApiKey(): ?string
    {
        if (self::$apiKey !== null) return self::$apiKey;

        $envPaths = [
            __DIR__ . '/../api/v1/.env',
            __DIR__ . '/../.env',
        ];

        foreach ($envPaths as $path) {
            if (file_exists($path)) {
                $lines = file($path, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
                foreach ($lines as $line) {
                    if (strpos($line, '#') === 0) continue;
                    if (strpos($line, 'OPENAI_API_KEY') !== false) {
                        $parts = explode('=', $line, 2);
                        self::$apiKey = trim($parts[1] ?? '');
                        return self::$apiKey;
                    }
                }
            }
        }

        return null;
    }

    /**
     * Metni hedef dile çevir
     * Sonucu messages.translated_content'e cache'ler
     */
    public static function translate(string $text, string $targetLang = 'tr', ?int $messageId = null): ?string
    {
        if (empty(trim($text)) || mb_strlen($text) < 2) return null;

        // Zaten cache'te varsa DB'den al
        if ($messageId) {
            $db = Database::getInstance();
            $cached = $db->query(
                "SELECT translated_content FROM messages WHERE id = ? AND translated_content IS NOT NULL",
                [$messageId]
            )->fetch();
            if ($cached && !empty($cached['translated_content'])) {
                return $cached['translated_content'];
            }
        }

        $apiKey = self::getApiKey();
        if (empty($apiKey)) return null;

        $langNames = [
            'tr' => 'Turkish',
            'en' => 'English',
            'de' => 'German',
            'fr' => 'French',
            'es' => 'Spanish',
            'ar' => 'Arabic',
            'ru' => 'Russian',
            'pt' => 'Portuguese',
            'it' => 'Italian',
            'ja' => 'Japanese',
            'ko' => 'Korean',
            'zh' => 'Chinese',
            'nl' => 'Dutch',
            'pl' => 'Polish',
            'sv' => 'Swedish',
        ];

        $targetName = $langNames[$targetLang] ?? 'Turkish';

        $prompt = "Translate the following message to $targetName. Return ONLY the translated text, nothing else. If the text is already in $targetName, return it as-is.\n\nMessage: $text";

        $data = [
            'model' => 'gpt-4o-mini',
            'messages' => [
                ['role' => 'system', 'content' => "You are a translator. Only output the translated text. No explanations."],
                ['role' => 'user', 'content' => $prompt],
            ],
            'max_tokens' => 300,
            'temperature' => 0.1,
        ];

        $ch = curl_init('https://api.openai.com/v1/chat/completions');
        curl_setopt_array($ch, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_POST => true,
            CURLOPT_HTTPHEADER => [
                'Content-Type: application/json',
                'Authorization: Bearer ' . $apiKey,
            ],
            CURLOPT_POSTFIELDS => json_encode($data),
            CURLOPT_TIMEOUT => 10,
            CURLOPT_SSL_VERIFYPEER => false,
        ]);

        $response = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);

        if ($httpCode !== 200 || !$response) return null;

        $json = json_decode($response, true);
        $translated = $json['choices'][0]['message']['content'] ?? null;

        if (empty($translated)) return null;

        $translated = trim($translated);

        // DB'ye cache'le
        if ($messageId) {
            try {
                $db = Database::getInstance();
                $db->query(
                    "UPDATE messages SET translated_content = ? WHERE id = ?",
                    [$translated, $messageId]
                );
            } catch (\Exception $e) {
                // Cache hatası kritik değil
            }
        }

        return $translated;
    }

    /**
     * Metnin dilini tespit et (basit heuristic)
     */
    public static function detectLanguage(string $text): string
    {
        // Türkçe karakterler
        if (preg_match('/[çğıöşüÇĞİÖŞÜ]/u', $text)) {
            return 'tr';
        }
        // Arapça
        if (preg_match('/[\x{0600}-\x{06FF}]/u', $text)) {
            return 'ar';
        }
        // Rusça
        if (preg_match('/[\x{0400}-\x{04FF}]/u', $text)) {
            return 'ru';
        }
        // Çince
        if (preg_match('/[\x{4E00}-\x{9FFF}]/u', $text)) {
            return 'zh';
        }
        // Japonca
        if (preg_match('/[\x{3040}-\x{309F}\x{30A0}-\x{30FF}]/u', $text)) {
            return 'ja';
        }
        // Korece
        if (preg_match('/[\x{AC00}-\x{D7AF}]/u', $text)) {
            return 'ko';
        }
        // Varsayılan: Bilinmeyen (muhtemelen İngilizce veya Avrupa dili)
        return 'other';
    }
}
