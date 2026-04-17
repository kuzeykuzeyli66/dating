<?php
/**
 * DatingTP - Call Controller
 * Sesli/görüntülü arama geçmişi ve yönetimi
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Core\Validator;
use App\Models\User;

class CallController
{
    /**
     * Arama geçmişi
     * GET /calls/history
     */
    public function history(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $page = (int) $request->input('page', 1);
        $perPage = (int) $request->input('per_page', 20);
        $offset = ($page - 1) * $perPage;
        $callType = $request->input('type'); // video, audio veya null (hepsi)

        $whereClause = "WHERE customer_id = ?";
        $params = [$userId];

        if ($callType && in_array($callType, ['video', 'audio'])) {
            $whereClause .= " AND call_type = ?";
            $params[] = $callType;
        }

        // Arama geçmişi
        $calls = $db->query("
            SELECT 
                bch.*,
                u.nickname as bot_nickname,
                u.gender as bot_gender,
                up.profile_photo as bot_photo
            FROM bot_call_history bch
            LEFT JOIN users u ON u.id = bch.bot_id
            LEFT JOIN user_profiles up ON up.user_id = bch.bot_id
            $whereClause
            ORDER BY bch.created_at DESC
            LIMIT ? OFFSET ?
        ", array_merge($params, [$perPage, $offset]))->fetchAll();

        $total = $db->query(
            "SELECT COUNT(*) as count FROM bot_call_history $whereClause",
            $params
        )->fetch()['count'];

        // İstatistikler
        $stats = $db->query("
            SELECT 
                COUNT(*) as total_calls,
                SUM(CASE WHEN call_type = 'video' THEN 1 ELSE 0 END) as video_calls,
                SUM(CASE WHEN call_type = 'audio' THEN 1 ELSE 0 END) as audio_calls,
                SUM(duration_seconds) as total_duration,
                SUM(credits_spent) as total_credits
            FROM bot_call_history 
            WHERE customer_id = ?
        ", [$userId])->fetch();

        return Response::success([
            'calls' => $calls,
            'stats' => [
                'total_calls' => (int) ($stats['total_calls'] ?? 0),
                'video_calls' => (int) ($stats['video_calls'] ?? 0),
                'audio_calls' => (int) ($stats['audio_calls'] ?? 0),
                'total_duration_seconds' => (int) ($stats['total_duration'] ?? 0),
                'total_credits_spent' => (int) ($stats['total_credits'] ?? 0),
            ],
            'pagination' => [
                'current_page' => $page,
                'per_page' => $perPage,
                'total' => $total,
                'total_pages' => ceil($total / $perPage),
            ],
        ]);
    }

    /**
     * Arama başlat
     * POST /calls/initiate
     */
    public function initiate(Request $request): Response
    {
        try {
            $userId = $request->getUserId();
            $user = User::find($userId);
            $db = Database::getInstance();

            $validator = new Validator($request->all());
            $valid = $validator->validate([
                'bot_id' => 'required|integer',
                'call_type' => 'required|in:video,audio',
            ]);

            if (!$valid) {
                return Response::validationError($validator->getErrors());
            }

            $botId = (int) $request->input('bot_id');
            $callType = $request->input('call_type');

            // Bot kontrolü
            $bot = $db->query(
                "SELECT u.*, up.video_call_file, up.audio_call_file 
             FROM users u 
             LEFT JOIN user_profiles up ON up.user_id = u.id
             WHERE u.id = ? AND u.type = 'bot'",
                [$botId]
            )->fetch();

            if (!$bot) {
                return Response::notFound('Bot bulunamadı');
            }

            // ÖNEMLİ: Aynı müşteri aynı botu tekrar arayamaz (fake anlaşılmasın)
            $previousCall = $db->query(
                "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = ?",
                [$botId, $userId, $callType]
            )->fetch();

            if ($previousCall) {
                return Response::error("Bu kişiyi daha önce " . ($callType === 'video' ? 'görüntülü' : 'sesli') . " aradınız. Tekrar arayamazsınız.", 400);
            }

            // Çift arama engeli: Son 60 saniye içinde aynı bota arama varsa reddet
            $recentCall = $db->query(
                "SELECT id FROM bot_call_history WHERE bot_id = ? AND customer_id = ? AND call_type = ? AND created_at > DATE_SUB(NOW(), INTERVAL 60 SECOND)",
                [$botId, $userId, $callType]
            )->fetch();

            if ($recentCall) {
                return Response::error("Bu kişiyi zaten arıyorsunuz.", 400);
            }

            // Kredi kontrolü (başlatma maliyeti + dakika başı)
            $startCost = \App\Services\SettingsService::getCallStartCost($callType);
            $perMinuteCost = \App\Services\SettingsService::getCallPerMinuteCost($callType);

            if ($user->credits < $startCost) {
                return Response::error("Yetersiz kredi. {$callType} arama başlatmak için en az {$startCost} kredi gerekli.", 402);
            }

            // bot_media tablosundan kullanıcının görmediği bir medya seç
            $unseenMedia = $db->query("
            SELECT bm.* FROM bot_media bm
            WHERE bm.bot_id = ? AND bm.media_type = ?
            AND bm.id NOT IN (
                SELECT media_id FROM user_media_views 
                WHERE user_id = ? AND bot_id = ?
            )
            ORDER BY RAND()
            LIMIT 1
        ", [$botId, $callType, $userId, $botId])->fetch();

            // Eğer tüm medyalar izlendiyse, en az izleneni seç
            if (!$unseenMedia) {
                $unseenMedia = $db->query("
                SELECT bm.* FROM bot_media bm
                WHERE bm.bot_id = ? AND bm.media_type = ?
                ORDER BY bm.play_count ASC, RAND()
                LIMIT 1
            ", [$botId, $callType])->fetch();
            }

            // Fallback: eski yöntem (user_profiles)
            $mediaFile = $unseenMedia['file_path'] ?? ($callType === 'video' ? $bot['video_call_file'] : $bot['audio_call_file']);
            $mediaId = $unseenMedia['id'] ?? null;

            if (!$mediaFile) {
                return Response::error("Bu bot için $callType dosyası yüklenmemiş", 400);
            }

            try {
                $db->beginTransaction();

                // Sadece başlatma maliyetini şimdi al, dakika maliyeti endCall'da hesaplanacak
                $callCost = $startCost;

                // Başlatma maliyeti için kredi kontrolü
                if ($callCost > 0 && $user->credits < $callCost) {
                    $db->rollback();
                    return Response::error("Yetersiz kredi. Arama başlatmak için en az {$startCost} kredi gerekli.", 402);
                }

                // Kullanıcının dakika bazında ne kadar konuşabileceğini hesapla
                $remainingAfterStart = $user->credits - $startCost;
                $maxMinutes = $perMinuteCost > 0 ? (int) floor($remainingAfterStart / $perMinuteCost) : 999;
                $maxDurationSeconds = max(60, $maxMinutes * 60); // En az 1 dakika

                // Arama kaydı oluştur (süre ve toplam maliyet endCall'da güncellenecek)
                $db->query("
                INSERT INTO bot_call_history
                (customer_id, bot_id, call_type, duration_seconds, credits_spent, media_id, start_cost, per_minute_cost, created_at)
                VALUES (?, ?, ?, 0, ?, ?, ?, ?, NOW())
            ", [$userId, $botId, $callType, $callCost, $mediaId, $startCost, $perMinuteCost]);

                $callId = $db->lastInsertId();

                // Başlatma maliyetini düş
                if ($callCost > 0) {
                    try {
                        $result = $user->spendCredits($callCost, "{$callType}_call_start", $callId);
                        if (!$result) {
                            throw new \Exception("spendCredits returned false - kredi yetersiz");
                        }
                    } catch (\Exception $creditError) {
                        $db->rollback();
                        return Response::error('Kredi düşme hatası: ' . $creditError->getMessage(), 500);
                    }
                }

                // Medya görüntüleme kaydı (aynı medya tekrar gösterilmez)
                if ($mediaId) {
                    $db->query("
                    INSERT IGNORE INTO user_media_views (user_id, bot_id, media_id, view_type, created_at)
                    VALUES (?, ?, ?, ?, NOW())
                ", [$userId, $botId, $mediaId, $callType]);

                    // Play count arttır
                    $db->query("UPDATE bot_media SET play_count = play_count + 1 WHERE id = ?", [$mediaId]);
                }

                $db->commit();

                $updatedUser = User::find($userId);

                return Response::success([
                    'call_id' => $callId,
                    'call_type' => $callType,
                    'max_duration_seconds' => $maxDurationSeconds,
                    'media_file' => $mediaFile,
                    'start_cost' => $startCost,
                    'per_minute_cost' => $perMinuteCost,
                    'credits_spent' => $callCost,
                    'remaining_credits' => $updatedUser->credits,
                    'bot' => [
                        'id' => $bot['id'],
                        'nickname' => $bot['nickname'],
                        'gender' => $bot['gender'],
                    ],
                ], 'Arama başlatıldı');

            } catch (\Exception $e) {
                $db->rollback();
                return Response::error('Arama başlatılamadı: ' . $e->getMessage(), 500);
            }
        } catch (\Throwable $globalError) {
            return Response::error('GLOBAL HATA: ' . $globalError->getMessage() . ' - Line: ' . $globalError->getLine(), 500);
        }
    }

    /**
     * Arama sonlandır - gerçek süreye göre dakika maliyetini hesapla + bot_call_blocks kaydı oluştur
     * POST /calls/{id}/end
     */
    public function endCall(Request $request, int $callId): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);
        $db = Database::getInstance();

        // Arama kaydını kontrol et
        $call = $db->query(
            "SELECT * FROM bot_call_history WHERE id = ? AND customer_id = ?",
            [$callId, $userId]
        )->fetch();

        if (!$call) {
            return Response::notFound('Arama bulunamadı');
        }

        // Gerçek arama süresini Flutter'dan al (saniye)
        $actualDuration = max(0, (int) $request->input('duration_seconds', 0));

        // Süre gönderilmediyse created_at'tan hesapla
        if ($actualDuration <= 0) {
            $startTime = strtotime($call['created_at']);
            $actualDuration = max(0, time() - $startTime);
        }

        // Dakika bazlı maliyet hesapla
        $perMinuteCost = (int) ($call['per_minute_cost'] ?? 0);
        $durationMinutes = max(0, (int) ceil($actualDuration / 60));
        $minuteCost = $durationMinutes * $perMinuteCost;

        // Dakika maliyetini düş
        if ($minuteCost > 0 && $user) {
            // Kullanıcının yettiği kadar düş
            $actualMinuteCost = min($minuteCost, $user->credits);
            if ($actualMinuteCost > 0) {
                $user->spendCredits($actualMinuteCost, "{$call['call_type']}_call_minutes", $callId);
            }
            $minuteCost = $actualMinuteCost;
        }

        // Toplam maliyet = başlatma + dakika
        $totalCost = (int) ($call['start_cost'] ?? 0) + $minuteCost;

        // Arama kaydını güncelle
        $db->query("
            UPDATE bot_call_history
            SET duration_seconds = ?, credits_spent = ?
            WHERE id = ?
        ", [$actualDuration, $totalCost, $callId]);

        // Bu müşteri-bot-tip kombinasyonunu engelle (bir daha aramasın)
        $db->query("
            INSERT IGNORE INTO bot_call_blocks (bot_id, customer_id, call_type, first_call_at, is_blocked)
            VALUES (?, ?, ?, NOW(), 1)
        ", [$call['bot_id'], $userId, $call['call_type']]);

        $updatedUser = User::find($userId);

        return Response::success([
            'blocked' => true,
            'duration_seconds' => $actualDuration,
            'minutes_charged' => $durationMinutes,
            'minute_cost' => $minuteCost,
            'total_cost' => $totalCost,
            'remaining_credits' => $updatedUser ? $updatedUser->credits : 0,
            'message' => 'Arama sonlandırıldı',
        ]);
    }

    /**
     * Arama detayı
     * GET /calls/{id}
     */
    public function show(Request $request, int $callId): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $call = $db->query("
            SELECT 
                bch.*,
                u.nickname as bot_nickname,
                u.gender as bot_gender,
                up.profile_photo as bot_photo
            FROM bot_call_history bch
            LEFT JOIN users u ON u.id = bch.bot_id
            LEFT JOIN user_profiles up ON up.user_id = bch.bot_id
            WHERE bch.id = ? AND bch.customer_id = ?
        ", [$callId, $userId])->fetch();

        if (!$call) {
            return Response::notFound('Arama bulunamadı');
        }

        return Response::success($call);
    }
}
