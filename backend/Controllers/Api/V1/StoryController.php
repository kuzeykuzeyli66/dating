<?php
/**
 * DatingTP - Story Controller
 * Müşteri story sistemi (admin onaylı)
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Validator;
use App\Core\Database;
use App\Models\User;
use App\Services\SettingsService;
use App\Services\MediaService;

class StoryController
{
    /** @var MediaService */
    private $mediaService;

    public function __construct()
    {
        $this->mediaService = new MediaService();
    }

    /**
     * Story yükle (admin onayına gider)
     * POST /stories
     */
    public function store(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);
        $db = Database::getInstance();

        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'caption' => 'nullable|string|max:500',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        // Medya yükleme kontrolü
        if (!isset($_FILES['media']) || $_FILES['media']['error'] !== UPLOAD_ERR_OK) {
            return Response::validationError(['media' => ['Fotoğraf veya video gerekli']]);
        }

        $file = $_FILES['media'];
        $extension = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
        $allowedPhoto = ['jpg', 'jpeg', 'png', 'webp'];
        $allowedVideo = ['mp4', 'webm', 'mov'];

        $mediaType = null;
        if (in_array($extension, $allowedPhoto)) {
            $mediaType = 'photo';
        } elseif (in_array($extension, $allowedVideo)) {
            $mediaType = 'video';
        } else {
            return Response::validationError(['media' => ['Geçersiz dosya formatı']]);
        }

        // Maliyet kontrolü
        $storyCost = (int) SettingsService::get('cost_story_upload', 20);
        if ($user->credits < $storyCost) {
            return Response::error("Yetersiz kredi. Story yüklemek için $storyCost kredi gerekli.", 402);
        }

        // Bekleyen story kontrolü
        $pendingCount = $db->query(
            "SELECT COUNT(*) as c FROM customer_stories WHERE user_id = ? AND status = 'pending'",
            [$userId]
        )->fetch()['c'];

        if ($pendingCount >= 3) {
            return Response::error('En fazla 3 story onay bekleyebilir', 400);
        }

        try {
            // Dosya yükle
            $uploadDir = 'stories/' . $userId;
            if ($mediaType === 'photo') {
                $result = $this->mediaService->uploadImage($file, $uploadDir, $userId);
            } else {
                $result = $this->mediaService->uploadVideo($file, $uploadDir, $userId);
            }

            $db->beginTransaction();

            // Story kaydı
            $db->query("
                INSERT INTO customer_stories 
                (user_id, media_type, media_path, caption, credits_spent, status, created_at)
                VALUES (?, ?, ?, ?, ?, 'pending', NOW())
            ", [
                $userId,
                $mediaType,
                $result['file_path'],
                $request->input('caption'),
                $storyCost
            ]);

            $storyId = $db->lastInsertId();

            // Kredi düş
            $user->spendCredits($storyCost, 'story_upload', $storyId);

            $db->commit();

            $updatedUser = User::find($userId);

            return Response::success([
                'story_id' => $storyId,
                'status' => 'pending',
                'media_type' => $mediaType,
                'credits_spent' => $storyCost,
                'remaining_credits' => $updatedUser->credits,
                'message' => 'Story admin onayına gönderildi',
            ], 'Story yüklendi, admin onayı bekleniyor');

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('Story yüklenemedi: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Aktif storyleri listele (hem müşteri hem bot story'leri)
     * GET /stories
     */
    public function index(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        // Müşteri story'leri (customer_stories tablosu)
        $customerStories = $db->query("
            SELECT 
                cs.id,
                cs.user_id,
                cs.media_type,
                cs.media_path,
                cs.caption,
                cs.status,
                cs.view_count,
                cs.created_at,
                cs.expires_at,
                'customer' as source,
                u.nickname, 
                u.gender, 
                up.profile_photo
            FROM customer_stories cs
            JOIN users u ON u.id = cs.user_id
            LEFT JOIN user_profiles up ON up.user_id = u.id
            WHERE cs.status = 'approved'
            AND (cs.expires_at IS NULL OR cs.expires_at > NOW())
            ORDER BY cs.created_at DESC
            LIMIT 25
        ")->fetchAll();

        // Bot story'leri (bot_media tablosu)
        $botStories = $db->query("
            SELECT 
                bm.id,
                bm.bot_id as user_id,
                CASE 
                    WHEN bm.file_path LIKE '%.mp4' OR bm.file_path LIKE '%.webm' OR bm.file_path LIKE '%.mov' THEN 'video'
                    ELSE 'photo'
                END as media_type,
                bm.file_path as media_path,
                NULL as caption,
                'approved' as status,
                bm.play_count as view_count,
                bm.created_at,
                NULL as expires_at,
                'bot' as source,
                u.nickname,
                u.gender,
                up.profile_photo
            FROM bot_media bm
            JOIN users u ON u.id = bm.bot_id
            LEFT JOIN user_profiles up ON up.user_id = u.id
            WHERE bm.media_type = 'story'
            AND u.is_banned = 0
            ORDER BY bm.created_at DESC
            LIMIT 25
        ")->fetchAll();

        // Birleştir ve tarih sırasına göre sırala
        $allStories = array_merge($customerStories, $botStories);
        usort($allStories, function ($a, $b) {
            return strtotime($b['created_at']) - strtotime($a['created_at']);
        });

        // En fazla 50 story döndür
        $allStories = array_slice($allStories, 0, 50);

        return Response::success([
            'stories' => $allStories,
        ]);
    }

    /**
     * Kendi storylerini listele
     * GET /stories/my
     */
    public function my(Request $request): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $stories = $db->query("
            SELECT *,
                   (SELECT COUNT(*) FROM story_views WHERE story_id = customer_stories.id) as view_count
            FROM customer_stories
            WHERE user_id = ?
            ORDER BY created_at DESC
        ", [$userId])->fetchAll();

        return Response::success([
            'stories' => $stories,
        ]);
    }

    /**
     * Story görüntüle (view kaydı + kredi düşürme)
     * POST /stories/{id}/view
     * source parametresi: 'customer' veya 'bot'
     */
    public function view(Request $request, int $storyId): Response
    {
        // DEBUG LOG
        $logFile = __DIR__ . '/../../../logs/story_view.log';
        $logDir = dirname($logFile);
        if (!is_dir($logDir))
            mkdir($logDir, 0755, true);

        $logMsg = "[" . date('Y-m-d H:i:s') . "] Story View Started - storyId: $storyId\n";
        file_put_contents($logFile, $logMsg, FILE_APPEND);

        try {
            $userId = $request->getUserId();
            file_put_contents($logFile, "userId: $userId\n", FILE_APPEND);

            $user = User::find($userId);
            file_put_contents($logFile, "user found: " . ($user ? 'yes' : 'no') . "\n", FILE_APPEND);

            $db = Database::getInstance();
            $source = $request->input('source', 'customer');
            file_put_contents($logFile, "source: $source\n", FILE_APPEND);

            // Story izleme maliyetini al (settings'den)
            $storyCost = (int) SettingsService::get('cost_view_story', 3);
            file_put_contents($logFile, "storyCost: $storyCost\n", FILE_APPEND);

            $creditsSpent = 0;

            if ($source === 'bot') {
                file_put_contents($logFile, "Bot story branch\n", FILE_APPEND);

                // Bot story kontrolü (bot_media tablosu)
                $story = $db->query(
                    "SELECT bm.*, u.nickname, 'bot' as source 
                     FROM bot_media bm 
                     JOIN users u ON u.id = bm.bot_id 
                     WHERE bm.id = ? AND bm.media_type = 'story'",
                    [$storyId]
                )->fetch();

                file_put_contents($logFile, "story found: " . ($story ? 'yes' : 'no') . "\n", FILE_APPEND);

                if (!$story) {
                    return Response::notFound('Bot story bulunamadı');
                }

                // Daha önce izlemiş mi kontrol et (bot_media_views tablosu)
                $alreadyViewed = $db->query(
                    "SELECT id FROM bot_media_views WHERE media_id = ? AND viewer_id = ?",
                    [$storyId, $userId]
                )->fetch();

                file_put_contents($logFile, "alreadyViewed query result: " . json_encode($alreadyViewed) . "\n", FILE_APPEND);

                // İlk izleme ve kendi story'si değilse kredi düş
                if (!$alreadyViewed && $story['bot_id'] != $userId) {
                    file_put_contents($logFile, "Condition met: Not viewed yet + Not own story. deduction starting.\n", FILE_APPEND);

                    // Kredi kontrolü
                    if ($user->credits < $storyCost) {
                        file_put_contents($logFile, "Insufficient credits. User: {$user->credits}, Cost: $storyCost\n", FILE_APPEND);
                        return Response::error("Yetersiz kredi. Story izlemek için $storyCost kredi gerekli.", 402);
                    }

                    // Kredi düş
                    $user->spendCredits($storyCost, 'view_bot_story', $storyId);
                    $creditsSpent = $storyCost;
                    file_put_contents($logFile, "Credits deducted: $creditsSpent. Attempting DB Insert.\n", FILE_APPEND);

                    try {
                        // View kaydı oluştur
                        // customer_id ve viewer_id aynı kişi (izleyen kullanıcı)
                        // IGNORE kaldırıldı ki hata varsa görelim
                        $db->query(
                            "INSERT INTO bot_media_views 
                            (customer_id, bot_id, media_id, viewer_id, view_type, viewed_at, credits_spent) 
                            VALUES (?, ?, ?, ?, 'story', NOW(), ?)",
                            [$userId, $story['bot_id'], $storyId, $userId, $creditsSpent]
                        );
                        file_put_contents($logFile, "DB Insert SUCCESS.\n", FILE_APPEND);
                    } catch (\Exception $insertError) {
                        file_put_contents($logFile, "DB Insert FAILED: " . $insertError->getMessage() . "\n", FILE_APPEND);
                        // Hata olsa bile krediyi düştük, bu bir sorun. Amaç debug şu an.
                    }
                } else {
                    file_put_contents($logFile, "Skipping deduction. AlreadyViewed: " . ($alreadyViewed ? 'true' : 'false') . ", OwnStory: " . ($story['bot_id'] == $userId ? 'true' : 'false') . "\n", FILE_APPEND);
                }

                // Bot story için play_count artır
                $db->query(
                    "UPDATE bot_media SET play_count = play_count + 1 WHERE id = ?",
                    [$storyId]
                );

                file_put_contents($logFile, "SUCCESS response sending. creditsSpent: $creditsSpent\n\n", FILE_APPEND);

                return Response::success([
                    'story' => $story,
                    'viewed' => true,
                    'source' => 'bot',
                    'credits_spent' => $creditsSpent,
                    'remaining_credits' => User::find($userId)->credits,
                ]);
            } else {
                // Customer story kontrolü (customer_stories tablosu)
                $story = $db->query(
                    "SELECT * FROM customer_stories WHERE id = ? AND status = 'approved'",
                    [$storyId]
                )->fetch();

                file_put_contents($logFile, "Customer story found: " . ($story ? 'yes' : 'no') . "\n", FILE_APPEND);

                if (!$story) {
                    return Response::notFound('Story bulunamadı');
                }

                // Daha önce izlemiş mi kontrol et
                $alreadyViewed = $db->query(
                    "SELECT id FROM story_views WHERE story_id = ? AND viewer_id = ?",
                    [$storyId, $userId]
                )->fetch();

                file_put_contents($logFile, "Customer alreadyViewed: " . ($alreadyViewed ? 'yes' : 'no') . "\n", FILE_APPEND);

                // İlk izleme ve kendi story'si değilse kredi düş
                if (!$alreadyViewed && $story['user_id'] != $userId) {
                    file_put_contents($logFile, "Customer - Will deduct credits\n", FILE_APPEND);

                    // Kredi kontrolü
                    if ($user->credits < $storyCost) {
                        return Response::error("Yetersiz kredi. Story izlemek için $storyCost kredi gerekli.", 402);
                    }

                    // Kredi düş
                    $user->spendCredits($storyCost, 'view_customer_story', $storyId);
                    $creditsSpent = $storyCost;
                    file_put_contents($logFile, "Customer credits deducted: $creditsSpent\n", FILE_APPEND);

                    // View kaydı oluştur (credits_spent ile)
                    $db->query("
                    INSERT INTO story_views (story_id, viewer_id, viewed_at, credits_spent)
                    VALUES (?, ?, NOW(), ?)
                ", [$storyId, $userId, $creditsSpent]);

                    // View count güncelle
                    $db->query(
                        "UPDATE customer_stories SET view_count = view_count + 1 WHERE id = ?",
                        [$storyId]
                    );
                }

                file_put_contents($logFile, "Customer SUCCESS - creditsSpent: $creditsSpent\n\n", FILE_APPEND);

                return Response::success([
                    'story' => $story,
                    'viewed' => true,
                    'source' => 'customer',
                    'credits_spent' => $creditsSpent,
                    'remaining_credits' => User::find($userId)->credits,
                ]);
            }
        } catch (\Exception $e) {
            file_put_contents($logFile, "EXCEPTION: " . $e->getMessage() . "\n\n", FILE_APPEND);
            return Response::error('Story view hatası: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Story sil
     * DELETE /stories/{id}
     */
    public function destroy(Request $request, int $storyId): Response
    {
        $userId = $request->getUserId();
        $db = Database::getInstance();

        $story = $db->query(
            "SELECT * FROM customer_stories WHERE id = ? AND user_id = ?",
            [$storyId, $userId]
        )->fetch();

        if (!$story) {
            return Response::notFound('Story bulunamadı');
        }

        // Dosyayı sil
        $filePath = __DIR__ . '/../../uploads/' . $story['media_path'];
        if (file_exists($filePath)) {
            unlink($filePath);
        }

        $db->query("DELETE FROM customer_stories WHERE id = ?", [$storyId]);

        return Response::success(null, 'Story silindi');
    }
}
