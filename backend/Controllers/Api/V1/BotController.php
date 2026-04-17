<?php
/**
 * DatingTP - Bot Controller
 * Bot oluşturma, düzenleme ve medya yönetimi
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Core\Validator;
use App\Models\User;
use App\Services\MediaService;

class BotController
{
    /** @var MediaService */
    private $mediaService;

    public function __construct()
    {
        $this->mediaService = new MediaService();
    }

    /**
     * Bot listesi
     * GET /admin/bots
     */
    public function index(Request $request): Response
    {
        $db = Database::getInstance();

        $page = (int) $request->input('page', 1);
        $perPage = (int) $request->input('per_page', 20);
        $offset = ($page - 1) * $perPage;

        $gender = $request->input('gender');
        $isOnline = $request->input('is_online');

        $where = "WHERE u.type = 'bot' AND u.deleted_at IS NULL";
        $params = [];

        if ($gender && in_array($gender, ['male', 'female'])) {
            $where .= " AND u.gender = ?";
            $params[] = $gender;
        }

        if ($isOnline !== null && $isOnline !== '') {
            $where .= " AND u.is_online = ?";
            $params[] = (int) $isOnline;
        }

        $bots = $db->query("
            SELECT u.*, up.profile_photo, up.biography, up.video_call_file, up.audio_call_file,
                   (SELECT COUNT(*) FROM messages WHERE sender_id = u.id) as message_count,
                   (SELECT COUNT(*) FROM bot_call_history WHERE bot_id = u.id) as call_count
            FROM users u
            LEFT JOIN user_profiles up ON up.user_id = u.id
            $where
            ORDER BY u.created_at DESC
            LIMIT ? OFFSET ?
        ", array_merge($params, [$perPage, $offset]))->fetchAll();

        $total = $db->query(
            "SELECT COUNT(*) as count FROM users u $where",
            $params
        )->fetch()['count'];

        foreach ($bots as &$bot) {
            unset($bot['password']);
            unset($bot['remember_token']);
        }

        return Response::success([
            'bots' => $bots,
            'pagination' => [
                'current_page' => $page,
                'per_page' => $perPage,
                'total' => $total,
                'total_pages' => ceil($total / $perPage),
            ],
        ]);
    }

    /**
     * Bot oluştur
     * POST /admin/bots
     */
    public function create(Request $request): Response
    {
        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'nickname' => 'required|string|min:3|max:50',
            'gender' => 'required|in:male,female',
            'age' => 'required|integer|min:18|max:99',
            'biography' => 'string|max:500',
            'country_id' => 'integer',
            'city_id' => 'integer',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $db = Database::getInstance();

        // Benzersiz email oluştur
        $botEmail = 'bot_' . time() . '_' . rand(1000, 9999) . '@datingtp.bot';

        try {
            $db->beginTransaction();

            // Kullanıcı kaydı
            $db->query("
                INSERT INTO users (email, nickname, gender, age, type, status, is_online, created_at)
                VALUES (?, ?, ?, ?, 'bot', 1, 1, NOW())
            ", [
                $botEmail,
                $request->input('nickname'),
                $request->input('gender'),
                $request->input('age'),
            ]);

            $botId = $db->lastInsertId();

            // Profil kaydı
            $db->query("
                INSERT INTO user_profiles (user_id, biography, country_id, city_id, created_at)
                VALUES (?, ?, ?, ?, NOW())
            ", [
                $botId,
                $request->input('biography', ''),
                $request->input('country_id'),
                $request->input('city_id'),
            ]);

            $db->commit();

            $bot = $db->query("
                SELECT u.*, up.* FROM users u
                LEFT JOIN user_profiles up ON up.user_id = u.id
                WHERE u.id = ?
            ", [$botId])->fetch();

            unset($bot['password']);

            return Response::success(['bot' => $bot], 'Bot oluşturuldu', 201);

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('Bot oluşturulamadı: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Bot güncelle
     * PUT /admin/bots/{id}
     */
    public function update(Request $request, int $botId): Response
    {
        $db = Database::getInstance();

        $bot = $db->query(
            "SELECT * FROM users WHERE id = ? AND type = 'bot'",
            [$botId]
        )->fetch();

        if (!$bot) {
            return Response::notFound('Bot bulunamadı');
        }

        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'nickname' => 'string|min:3|max:50',
            'gender' => 'in:male,female',
            'age' => 'integer|min:18|max:99',
            'is_online' => 'boolean',
            'biography' => 'string|max:500',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        try {
            $db->beginTransaction();

            // Kullanıcı güncelle
            $userUpdates = [];
            $userParams = [];

            $nickname = $request->input('nickname');
            if ($nickname !== null) {
                $userUpdates[] = "nickname = ?";
                $userParams[] = $nickname;
            }
            $gender = $request->input('gender');
            if ($gender !== null) {
                $userUpdates[] = "gender = ?";
                $userParams[] = $gender;
            }
            $age = $request->input('age');
            if ($age !== null) {
                $userUpdates[] = "age = ?";
                $userParams[] = $age;
            }
            $isOnline = $request->input('is_online');
            if ($isOnline !== null) {
                $userUpdates[] = "is_online = ?";
                $userParams[] = $isOnline ? 1 : 0;
            }

            if (!empty($userUpdates)) {
                $userParams[] = $botId;
                $db->query(
                    "UPDATE users SET " . implode(', ', $userUpdates) . " WHERE id = ?",
                    $userParams
                );
            }

            // Profil güncelle
            $biography = $request->input('biography');
            if ($biography !== null) {
                $db->query(
                    "UPDATE user_profiles SET biography = ? WHERE user_id = ?",
                    [$biography, $botId]
                );
            }

            $db->commit();

            $updatedBot = $db->query("
                SELECT u.*, up.* FROM users u
                LEFT JOIN user_profiles up ON up.user_id = u.id
                WHERE u.id = ?
            ", [$botId])->fetch();

            unset($updatedBot['password']);

            return Response::success(['bot' => $updatedBot], 'Bot güncellendi');

        } catch (\Exception $e) {
            $db->rollback();
            return Response::error('Bot güncellenemedi: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Bot fotoğrafı yükle
     * POST /admin/bots/{id}/photo
     */
    public function uploadPhoto(Request $request, int $botId): Response
    {
        $db = Database::getInstance();

        $bot = $db->query(
            "SELECT * FROM users WHERE id = ? AND type = 'bot'",
            [$botId]
        )->fetch();

        if (!$bot) {
            return Response::notFound('Bot bulunamadı');
        }

        if (!isset($_FILES['photo'])) {
            return Response::error('Fotoğraf gerekli', 400);
        }

        $file = $_FILES['photo'];
        $isProfile = $request->input('is_profile', false);

        $result = $this->mediaService->uploadImage($file, 'bots/' . $botId, $botId);

        if (!$result['success']) {
            return Response::error($result['error'], 400);
        }

        // Profil fotoğrafı olarak ayarla
        if ($isProfile) {
            $db->query(
                "UPDATE user_profiles SET profile_photo = ? WHERE user_id = ?",
                [$result['path'], $botId]
            );
        }

        // Fotoğraf kaydı oluştur
        $db->query("
            INSERT INTO user_photos (user_id, photo_path, is_profile, is_public, created_at)
            VALUES (?, ?, ?, 1, NOW())
        ", [$botId, $result['path'], $isProfile ? 1 : 0]);

        return Response::success([
            'photo_path' => $result['path'],
            'is_profile' => $isProfile,
        ], 'Fotoğraf yüklendi');
    }

    /**
     * Bot video/audio dosyası yükle
     * POST /admin/bots/{id}/media
     */
    public function uploadMedia(Request $request, int $botId): Response
    {
        $db = Database::getInstance();

        $bot = $db->query(
            "SELECT * FROM users WHERE id = ? AND type = 'bot'",
            [$botId]
        )->fetch();

        if (!$bot) {
            return Response::notFound('Bot bulunamadı');
        }

        $mediaType = $request->input('type'); // video, audio

        if (!in_array($mediaType, ['video', 'audio'])) {
            return Response::error('Geçersiz medya tipi (video veya audio olmalı)', 400);
        }

        if (!isset($_FILES['media'])) {
            return Response::error('Medya dosyası gerekli', 400);
        }

        $file = $_FILES['media'];

        // Dosya uzantısı kontrolü
        $allowedVideo = ['mp4', 'webm', 'mov'];
        $allowedAudio = ['mp3', 'wav', 'ogg', 'm4a'];
        $extension = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));

        if ($mediaType === 'video' && !in_array($extension, $allowedVideo)) {
            return Response::error('Geçersiz video formatı. İzin verilen: ' . implode(', ', $allowedVideo), 400);
        }

        if ($mediaType === 'audio' && !in_array($extension, $allowedAudio)) {
            return Response::error('Geçersiz ses formatı. İzin verilen: ' . implode(', ', $allowedAudio), 400);
        }

        // Dosya boyutu kontrolü (50MB)
        if ($file['size'] > 50 * 1024 * 1024) {
            return Response::error('Dosya çok büyük. Maksimum: 50MB', 400);
        }

        // Dosyayı kaydet
        $uploadDir = dirname(__DIR__, 4) . '/public/uploads/bots/' . $botId;
        if (!is_dir($uploadDir)) {
            mkdir($uploadDir, 0755, true);
        }

        $filename = $mediaType . '_' . time() . '.' . $extension;
        $filePath = $uploadDir . '/' . $filename;

        if (!move_uploaded_file($file['tmp_name'], $filePath)) {
            return Response::error('Dosya yüklenemedi', 500);
        }

        $relativePath = 'bots/' . $botId . '/' . $filename;

        // Veritabanını güncelle
        $column = $mediaType === 'video' ? 'video_call_file' : 'audio_call_file';
        $db->query(
            "UPDATE user_profiles SET $column = ? WHERE user_id = ?",
            [$relativePath, $botId]
        );

        return Response::success([
            'media_type' => $mediaType,
            'file_path' => $relativePath,
        ], ucfirst($mediaType) . ' dosyası yüklendi');
    }

    /**
     * Bot sil
     * DELETE /admin/bots/{id}
     */
    public function delete(Request $request, int $botId): Response
    {
        $db = Database::getInstance();

        $bot = $db->query(
            "SELECT * FROM users WHERE id = ? AND type = 'bot'",
            [$botId]
        )->fetch();

        if (!$bot) {
            return Response::notFound('Bot bulunamadı');
        }

        $db->query("UPDATE users SET deleted_at = NOW() WHERE id = ?", [$botId]);

        return Response::success(null, 'Bot silindi');
    }
}
