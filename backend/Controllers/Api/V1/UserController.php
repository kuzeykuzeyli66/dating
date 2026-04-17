<?php
/**
 * DatingTP - User Controller
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Validator;
use App\Core\Database;
use App\Models\User;
use App\Services\MediaService;

class UserController
{
    /**
     * Get user profile
     * GET /users/{id}
     */
    public function show(Request $request): Response
    {
        $userId = (int) $request->getParam('id');
        $currentUser = $request->getUser();

        $user = User::find($userId);

        if (!$user || $user->deleted_at) {
            return Response::notFound('User not found');
        }

        // Get profile with extended data
        $userData = $user->toArrayWithProfile();

        // Add media (photos)
        $photos = $this->getUserPhotos($userId, $currentUser ? $currentUser['id'] : null);
        $userData['photos'] = $photos;

        // Calculate distance if current user has location
        if ($currentUser && $currentUser['city_id']) {
            $userData['distance'] = $this->calculateDistance(
                $currentUser['city_id'],
                $currentUser['district_id'] ?? null,
                $user->city_id,
                $user->district_id
            );
        }

        // Check if bot has call files (show icons)
        if ($user->type === 'bot') {
            $db = Database::getInstance();
            $profile = $user->getProfile();

            // Görüntülü/Sesli arama dosyası var mı? (bot_media tablosundan)
            $videoCount = $db->query("SELECT COUNT(*) as c FROM bot_media WHERE bot_id = ? AND media_type = 'video'", [$userId])->fetch()['c'];
            $audioCount = $db->query("SELECT COUNT(*) as c FROM bot_media WHERE bot_id = ? AND media_type = 'audio'", [$userId])->fetch()['c'];

            $userData['has_video_call'] = $videoCount > 0;
            $userData['has_audio_call'] = $audioCount > 0;

            // Müşteri bu botu daha önce aramış mı?
            if ($currentUser) {
                $videoBlock = $db->query("SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'video'", [$userId, $currentUser['id']])->fetch();
                $audioBlock = $db->query("SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'audio'", [$userId, $currentUser['id']])->fetch();
                $userData['has_video_called'] = $videoBlock !== false;
                $userData['has_audio_called'] = $audioBlock !== false;
            }

            // İlginç hikaye preview (ücretsiz kısım)
            if (!empty($profile['interesting_story'])) {
                $story = $profile['interesting_story'];
                $previewLength = (int) ($profile['story_preview_length'] ?? 350);
                $totalLength = mb_strlen($story);
                $hasMore = $totalLength > $previewLength;

                $userData['interesting_story_preview'] = mb_substr($story, 0, $previewLength);
                $userData['has_more_story'] = $hasMore;
                $userData['story_remaining_chars'] = $hasMore ? $totalLength - $previewLength : 0;
            }
        }

        // Check if current user has favorited this profile
        if ($currentUser) {
            $db = Database::getInstance();
            $isFavorite = $db->query(
                "SELECT 1 FROM favorites WHERE user_id = ? AND favorite_user_id = ?",
                [$currentUser['id'], $userId]
            )->fetch();
            $userData['is_favorite'] = $isFavorite !== false;
        } else {
            $userData['is_favorite'] = false;
        }

        return Response::success($userData);
    }

    /**
     * Get nearby bots based on user location
     * GET /users/nearby-bots
     */
    public function nearbyBots(Request $request): Response
    {
        $currentUser = $request->getUser();
        $db = Database::getInstance();

        if (!$currentUser || !$currentUser['city_id']) {
            return Response::error('Location not set', 400);
        }

        // Get user city coordinates
        $userCity = $db->query("SELECT latitude, longitude FROM cities WHERE id = ?", [$currentUser['city_id']])->fetch();

        if (!$userCity || !$userCity['latitude']) {
            return Response::error('City coordinates not available', 400);
        }

        $limit = min((int) ($request->getParam('limit') ?? 50), 100);
        $maxDistance = (float) ($request->getParam('max_distance') ?? 500); // km

        // Get nearby bots with distance
        $bots = $db->query("
            SELECT 
                u.id, u.nickname, u.is_online,
                up.profile_photo, up.age, up.bio, up.gender,
                c.name as city_name, c.latitude as bot_lat, c.longitude as bot_lng,
                d.name as district_name,
                ROUND(
                    haversine_distance(?, ?, c.latitude, c.longitude), 
                    1
                ) as distance_km,
                (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'video') as has_video_call,
                (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'audio') as has_audio_call
            FROM users u
            LEFT JOIN user_profiles up ON up.user_id = u.id
            LEFT JOIN cities c ON c.id = u.city_id
            LEFT JOIN districts d ON d.id = u.district_id
            WHERE u.type = 'bot' 
            AND u.deleted_at IS NULL 
            AND u.is_online = 1
            AND c.latitude IS NOT NULL
            HAVING distance_km <= ?
            ORDER BY distance_km ASC
            LIMIT ?
        ", [$userCity['latitude'], $userCity['longitude'], $maxDistance, $limit])->fetchAll();

        // Format distance for display
        $result = [];
        foreach ($bots as $bot) {
            $distanceKm = (float) $bot['distance_km'];

            if ($distanceKm < 1) {
                $distanceText = round($distanceKm * 1000) . ' m';
                $distanceUnit = 'm';
                $distanceValue = round($distanceKm * 1000);
            } else {
                $distanceText = $distanceKm . ' km';
                $distanceUnit = 'km';
                $distanceValue = $distanceKm;
            }

            // Müşteri bu botu daha önce aramış mı?
            $videoBlock = $db->query(
                "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'video'",
                [$bot['id'], $currentUser['id']]
            )->fetch();
            $audioBlock = $db->query(
                "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'audio'",
                [$bot['id'], $currentUser['id']]
            )->fetch();

            $result[] = [
                'id' => (int) $bot['id'],
                'nickname' => $bot['nickname'],
                'is_online' => (bool) $bot['is_online'],
                'profile_photo' => $bot['profile_photo'],
                'age' => (int) $bot['age'],
                'bio' => $bot['bio'],
                'gender' => $bot['gender'],
                'city' => $bot['city_name'],
                'district' => $bot['district_name'],
                'has_video_call' => $bot['has_video_call'] > 0,
                'has_audio_call' => $bot['has_audio_call'] > 0,
                'already_called_video' => $videoBlock !== false,
                'already_called_audio' => $audioBlock !== false,
                'distance' => [
                    'value' => $distanceValue,
                    'unit' => $distanceUnit,
                    'text' => $distanceText,
                    'km' => $distanceKm,
                ],
            ];
        }

        return Response::success([
            'bots' => $result,
            'total' => count($result),
            'user_city' => $userCity,
        ]);
    }

    /**
     * Update current user profile
     * PUT /users/profile
     */
    public function update(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);

        if (!$user) {
            return Response::notFound('User not found');
        }

        $validator = new Validator($request->all());

        $valid = $validator->validate([
            'nickname' => 'nullable|nickname|min:3|max:50',
            'country_id' => 'nullable|integer',
            'city_id' => 'nullable|integer',
            'district_id' => 'nullable|integer',
            'language_code' => 'nullable|string|max:5',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $db = Database::getInstance();

        // Check nickname uniqueness
        if ($request->input('nickname') && $request->input('nickname') !== $user->nickname) {
            if (User::exists('nickname', $request->input('nickname'))) {
                return Response::validationError(['nickname' => ['Nickname is already taken']]);
            }
        }

        // Validate locations if provided
        if ($request->input('country_id')) {
            $exists = $db->query(
                "SELECT 1 FROM countries WHERE id = ? AND is_active = 1",
                [$request->input('country_id')]
            )->fetch();
            if (!$exists) {
                return Response::validationError(['country_id' => ['Invalid country']]);
            }
        }

        if ($request->input('city_id')) {
            $countryId = $request->input('country_id') ?: $user->country_id;
            $exists = $db->query(
                "SELECT 1 FROM cities WHERE id = ? AND country_id = ? AND is_active = 1",
                [$request->input('city_id'), $countryId]
            )->fetch();
            if (!$exists) {
                return Response::validationError(['city_id' => ['Invalid city']]);
            }
        }

        // Update user
        $updateData = [];
        $fields = ['nickname', 'country_id', 'city_id', 'district_id', 'language_code'];

        foreach ($fields as $field) {
            if ($request->input($field) !== null) {
                $updateData[$field] = $request->input($field);
            }
        }

        if (!empty($updateData)) {
            $user->update($updateData);
        }

        return Response::success($user->toArrayWithProfile(), 'Profile updated successfully');
    }

    /**
     * Update biography (Paid action)
     * PUT /users/biography
     */
    public function updateBiography(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);

        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'biography' => 'nullable|string|max:500',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        // Check and spend credits
        $creditCost = $this->getCreditPrice('add_biography');

        if ($user->credits < $creditCost) {
            return Response::error('Insufficient credits. Required: ' . $creditCost, 402);
        }

        $db = Database::getInstance();

        // Update biography
        $db->query(
            "UPDATE user_profiles SET biography = ?, updated_at = NOW() WHERE user_id = ?",
            [$request->input('biography'), $userId]
        );

        // Spend credits
        $user->spendCredits($creditCost, 'add_biography');

        return Response::success([
            'biography' => $request->input('biography'),
            'credits_spent' => $creditCost,
            'remaining_credits' => $user->credits,
        ], 'Biography updated');
    }

    /**
     * Update interesting story (Ücretsiz - kredi gerekmez)
     * PUT /users/story
     */
    public function updateInterestingStory(Request $request): Response
    {
        $userId = $request->getUserId();
        $user = User::find($userId);

        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'interesting_story' => 'nullable|string|max:2000',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $db = Database::getInstance();

        // Calculate cost
        $cost = $this->getCreditPrice('update_story');
        if ($cost <= 0) {
            $cost = 5; // Fallback default cost if setting is missing
        }

        // Check credits
        if ($user->credits < $cost) {
            return Response::error('Yetersiz kredi', 402);
        }

        // Update profile
        $db->query(
            "UPDATE user_profiles SET interesting_story = ?, updated_at = NOW() WHERE user_id = ?",
            [$request->input('interesting_story'), $userId]
        );

        // Spend credits
        $user->spendCredits($cost, 'update_story');

        return Response::success([
            'interesting_story' => $request->input('interesting_story'),
            'credits_spent' => $cost,
            'remaining_credits' => $user->credits,
        ], 'Story updated');
    }

    /**
     * List users with filters
     * GET /users
     */
    public function index(Request $request): Response
    {
        $currentUser = $request->getUser();

        // DEBUG: currentUser kontrolü
        error_log("DEBUG INDEX: currentUser = " . json_encode($currentUser ? ['id' => $currentUser['id'], 'nickname' => $currentUser['nickname']] : null));

        $page = max(1, (int) $request->getQuery('page', 1));
        $perPage = min(50, max(1, (int) $request->getQuery('per_page', 20)));
        $offset = ($page - 1) * $perPage;

        $filter = $request->getQuery('filter', 'all'); // all, new, online, nearby
        $gender = $request->getQuery('gender'); // male, female
        $search = $request->getQuery('search');

        $db = Database::getInstance();

        // Build query
        $where = ["u.type IN ('customer', 'bot')", "u.deleted_at IS NULL", "u.is_banned = 0"];
        $params = [];

        // Filter by gender (opposite gender by default for dating)
        if ($gender) {
            $where[] = "u.gender = ?";
            $params[] = $gender;
        } elseif ($currentUser) {
            // Show opposite gender (erkekler kadınları, kadınlar erkekleri görsün)
            $oppositeGender = $currentUser['gender'] === 'male' ? 'female' : 'male';
            $where[] = "u.gender = ?";
            $params[] = $oppositeGender;
        }

        // Exclude current user
        if ($currentUser) {
            $where[] = "u.id != ?";
            $params[] = $currentUser['id'];
        }

        // Search by nickname
        if ($search) {
            $where[] = "u.nickname LIKE ?";
            $params[] = '%' . $search . '%';
        }

        // Filter: online
        if ($filter === 'online') {
            $where[] = "u.is_online = 1";
        }

        // Filter: new (last 7 days)
        if ($filter === 'new') {
            $where[] = "u.created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)";
        }

        $whereClause = implode(' AND ', $where);

        // Order by
        $orderBy = "u.created_at DESC";
        if ($filter === 'online') {
            $orderBy = "u.last_online_at DESC";
        }

        // Get total count
        $countSql = "SELECT COUNT(*) as count FROM users u WHERE {$whereClause}";
        $total = (int) $db->query($countSql, $params)->fetch()['count'];

        // Get users - COALESCE for profile_photo: first try user_profiles, then user_media
        $sql = "SELECT u.*, 
                COALESCE(up.profile_photo, (SELECT file_path FROM user_media WHERE user_id = u.id AND is_profile_photo = 1 LIMIT 1)) as profile_photo, 
                up.biography,
                c.code as country_code,
                (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'video') as video_count,
                (SELECT COUNT(*) FROM bot_media WHERE bot_id = u.id AND media_type = 'audio') as audio_count
                FROM users u 
                LEFT JOIN user_profiles up ON u.id = up.user_id 
                LEFT JOIN countries c ON u.country_id = c.id
                WHERE {$whereClause} 
                ORDER BY {$orderBy}
                LIMIT {$perPage} OFFSET {$offset}";

        $stmt = $db->query($sql, $params);
        $users = [];

        while ($row = $stmt->fetch()) {
            $userData = [
                'id' => (int) $row['id'],
                'type' => $row['type'],
                'nickname' => $row['nickname'],
                'gender' => $row['gender'],
                'age' => isset($row['age']) ? (int) $row['age'] : null,
                'country_code' => $row['country_code'] ?? null,
                'is_online' => (bool) $row['is_online'],
                'profile_photo' => $row['profile_photo'],
                'has_video_call' => ((int) $row['video_count']) > 0,
                'has_audio_call' => ((int) $row['audio_count']) > 0,
            ];

            // Müşteri bu botu daha önce aramış mı? (bot_call_blocks tablosundan)
            if ($currentUser && $row['type'] === 'bot') {
                $videoBlock = $db->query(
                    "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'video'",
                    [$row['id'], $currentUser['id']]
                )->fetch();
                $audioBlock = $db->query(
                    "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'audio'",
                    [$row['id'], $currentUser['id']]
                )->fetch();
                $userData['already_called_video'] = $videoBlock !== false;
                $userData['already_called_audio'] = $audioBlock !== false;
            } else {
                $userData['already_called_video'] = false;
                $userData['already_called_audio'] = false;
            }

            // Calculate distance
            if ($currentUser && $currentUser['city_id'] && $row['city_id']) {
                $userData['distance'] = $this->calculateDistance(
                    $currentUser['city_id'],
                    $currentUser['district_id'] ?? null,
                    $row['city_id'],
                    $row['district_id']
                );
            }

            $users[] = $userData;
        }

        return Response::paginated($users, $total, $page, $perPage);
    }

    /**
     * Get favorites
     * GET /users/favorites
     */
    public function favorites(Request $request): Response
    {
        $userId = $request->getUserId();

        $page = max(1, (int) $request->getQuery('page', 1));
        $perPage = min(50, max(1, (int) $request->getQuery('per_page', 20)));
        $offset = ($page - 1) * $perPage;

        $db = Database::getInstance();

        $total = (int) $db->query(
            "SELECT COUNT(*) as count FROM favorites WHERE user_id = ?",
            [$userId]
        )->fetch()['count'];

        $stmt = $db->query(
            "SELECT u.*, 
             COALESCE(up.profile_photo, (SELECT file_path FROM user_media WHERE user_id = u.id AND is_profile_photo = 1 LIMIT 1)) as profile_photo
             FROM favorites f
             JOIN users u ON f.favorite_user_id = u.id
             LEFT JOIN user_profiles up ON u.id = up.user_id
             WHERE f.user_id = ? AND u.deleted_at IS NULL
             ORDER BY f.created_at DESC
             LIMIT {$perPage} OFFSET {$offset}",
            [$userId]
        );

        $favorites = [];
        while ($row = $stmt->fetch()) {
            $favorites[] = [
                'id' => $row['id'],
                'nickname' => $row['nickname'],
                'gender' => $row['gender'],
                'is_online' => (bool) $row['is_online'],
                'profile_photo' => $row['profile_photo'],
            ];
        }

        return Response::paginated($favorites, $total, $page, $perPage);
    }

    /**
     * Add to favorites
     * POST /users/{id}/favorite
     */
    public function addFavorite(Request $request): Response
    {
        $userId = $request->getUserId();
        $favoriteId = (int) $request->getParam('id');

        if ($userId === $favoriteId) {
            return Response::error('Cannot add yourself to favorites', 400);
        }

        $favorite = User::find($favoriteId);
        if (!$favorite || $favorite->deleted_at) {
            return Response::notFound('User not found');
        }

        $db = Database::getInstance();

        // Check if already favorited
        $exists = $db->query(
            "SELECT 1 FROM favorites WHERE user_id = ? AND favorite_user_id = ?",
            [$userId, $favoriteId]
        )->fetch();

        if ($exists) {
            return Response::error('Already in favorites', 400);
        }

        $db->query(
            "INSERT INTO favorites (user_id, favorite_user_id) VALUES (?, ?)",
            [$userId, $favoriteId]
        );

        return Response::success(null, 'Added to favorites');
    }

    /**
     * Remove from favorites
     * DELETE /users/{id}/favorite
     */
    public function removeFavorite(Request $request): Response
    {
        $userId = $request->getUserId();
        $favoriteId = (int) $request->getParam('id');

        $db = Database::getInstance();

        $db->query(
            "DELETE FROM favorites WHERE user_id = ? AND favorite_user_id = ?",
            [$userId, $favoriteId]
        );

        return Response::success(null, 'Removed from favorites');
    }

    /**
     * Get user photos
     */
    private function getUserPhotos(int $userId, ?int $viewerId = null): array
    {
        $db = Database::getInstance();

        $stmt = $db->query(
            "SELECT * FROM user_media 
             WHERE user_id = ? AND type = 'photo' AND is_active = 1 AND is_approved = 1
             ORDER BY is_profile_photo DESC, sort_order ASC",
            [$userId]
        );

        $photos = [];
        $index = 0;

        while ($row = $stmt->fetch()) {
            $photo = [
                'id' => $row['id'],
                'is_profile_photo' => (bool) $row['is_profile_photo'],
                'sort_order' => $row['sort_order'],
            ];

            // First photo (profile) is always visible
            // Others require credit to view (unless viewer has already viewed them)
            if ($index === 0 || $row['is_profile_photo']) {
                $photo['file_path'] = $row['file_path'];
                $photo['is_locked'] = false;
            } else {
                // Check if already viewed (bot_media_views veya unlocked_content)
                if ($viewerId) {
                    $viewed = $db->query(
                        "SELECT 1 FROM bot_media_views WHERE customer_id = ? AND media_id = ?",
                        [$viewerId, $row['id']]
                    )->fetch();

                    if (!$viewed) {
                        // unlocked_content tablosunu da kontrol et
                        try {
                            $viewed = $db->query(
                                "SELECT 1 FROM unlocked_content WHERE user_id = ? AND content_type = 'photo' AND content_id = ?",
                                [$viewerId, $row['id']]
                            )->fetch();
                        } catch (\Exception $e) {
                            // Tablo yoksa sorun değil
                        }
                    }

                    if ($viewed) {
                        $photo['file_path'] = $row['file_path'];
                        $photo['is_locked'] = false;
                    } else {
                        $photo['is_locked'] = true;
                        $photo['unlock_cost'] = $this->getCreditPrice('view_extra_photos');
                    }
                } else {
                    $photo['is_locked'] = true;
                }
            }

            $photos[] = $photo;
            $index++;
        }

        return $photos;
    }

    /**
     * Calculate distance between two locations
     */
    private function calculateDistance(?int $city1Id, ?int $district1Id, ?int $city2Id, ?int $district2Id): ?array
    {
        if (!$city1Id || !$city2Id) {
            return null;
        }

        $db = Database::getInstance();

        // Get coordinates
        $loc1 = null;
        $loc2 = null;

        if ($district1Id) {
            $loc1 = $db->query("SELECT latitude, longitude FROM districts WHERE id = ?", [$district1Id])->fetch();
        }
        if (!$loc1) {
            $loc1 = $db->query("SELECT latitude, longitude FROM cities WHERE id = ?", [$city1Id])->fetch();
        }

        if ($district2Id) {
            $loc2 = $db->query("SELECT latitude, longitude FROM districts WHERE id = ?", [$district2Id])->fetch();
        }
        if (!$loc2) {
            $loc2 = $db->query("SELECT latitude, longitude FROM cities WHERE id = ?", [$city2Id])->fetch();
        }

        if (!$loc1 || !$loc2) {
            return null;
        }

        // Haversine formula
        $lat1 = deg2rad($loc1['latitude']);
        $lat2 = deg2rad($loc2['latitude']);
        $lon1 = deg2rad($loc1['longitude']);
        $lon2 = deg2rad($loc2['longitude']);

        $dlat = $lat2 - $lat1;
        $dlon = $lon2 - $lon1;

        $a = sin($dlat / 2) ** 2 + cos($lat1) * cos($lat2) * sin($dlon / 2) ** 2;
        $c = 2 * asin(sqrt($a));

        $earthRadius = 6371; // km
        $distanceKm = $earthRadius * $c;

        if ($distanceKm < 1) {
            return [
                'value' => round($distanceKm * 1000),
                'unit' => 'm',
                'text' => round($distanceKm * 1000) . ' m',
            ];
        }

        return [
            'value' => round($distanceKm, 1),
            'unit' => 'km',
            'text' => round($distanceKm, 1) . ' km',
        ];
    }

    /**
     * Get credit price for action (dinamik maliyet)
     */
    private function getCreditPrice(string $action): int
    {
        // Action mapping to settings keys
        $actionMap = [
            'add_biography' => 'update_biography',
            'add_story_text' => 'update_story',
            'view_extra_photos' => 'view_photo',
            'read_story' => 'read_story',
        ];

        $settingsKey = $actionMap[$action] ?? $action;
        return \App\Services\SettingsService::getCost($settingsKey);
    }

    /**
     * Report a user
     * POST /users/{id}/report
     */
    public function report(Request $request): Response
    {
        $targetId = (int) $request->getParam('id');
        $currentUser = $request->getUser();

        if (!$currentUser) {
            return Response::unauthorized();
        }

        // Kendini raporlayamaz
        if ($currentUser['id'] === $targetId) {
            return Response::error('Kendinizi raporlayamazsınız', 400);
        }

        $data = $request->getBody();
        $reason = $data['reason'] ?? null;

        if (empty($reason)) {
            return Response::error('Rapor nedeni gereklidir', 400);
        }

        // Hedef kullanıcı var mı?
        $targetUser = User::find($targetId);
        if (!$targetUser) {
            return Response::notFound('Kullanıcı bulunamadı');
        }

        $db = Database::getInstance();

        // Daha önce raporlamış mı kontrol et
        $existingReport = $db->query(
            "SELECT id FROM user_reports WHERE reporter_id = ? AND reported_id = ?",
            [$currentUser['id'], $targetId]
        )->fetch();

        if ($existingReport) {
            return Response::error('Bu kullanıcıyı zaten raporladınız', 400);
        }

        // Raporu kaydet
        $db->query(
            "INSERT INTO user_reports (reporter_id, reported_id, reason, created_at) VALUES (?, ?, ?, NOW())",
            [$currentUser['id'], $targetId, $reason]
        );

        return Response::success([
            'message' => 'Raporunuz alındı, teşekkür ederiz'
        ]);
    }

    /**
     * Block a user
     * POST /users/{id}/block
     */
    public function block(Request $request): Response
    {
        $targetId = (int) $request->getParam('id');
        $currentUser = $request->getUser();

        if (!$currentUser) {
            return Response::unauthorized();
        }

        // Kendini engelleyemez
        if ($currentUser['id'] === $targetId) {
            return Response::error('Kendinizi engelleyemezsiniz', 400);
        }

        // Hedef kullanıcı var mı?
        $targetUser = User::find($targetId);
        if (!$targetUser) {
            return Response::notFound('Kullanıcı bulunamadı');
        }

        $db = Database::getInstance();

        // Daha önce engellemiş mi kontrol et
        $existingBlock = $db->query(
            "SELECT id FROM user_blocks WHERE blocker_id = ? AND blocked_id = ?",
            [$currentUser['id'], $targetId]
        )->fetch();

        if ($existingBlock) {
            return Response::error('Bu kullanıcı zaten engellenmiş', 400);
        }

        // Engeli kaydet
        $db->query(
            "INSERT INTO user_blocks (blocker_id, blocked_id, created_at) VALUES (?, ?, NOW())",
            [$currentUser['id'], $targetId]
        );

        // Eğer eşleşme varsa kaldır (opsiyonel)
        $db->query(
            "DELETE FROM user_swipes WHERE (user_id = ? AND target_id = ?) OR (user_id = ? AND target_id = ?)",
            [$currentUser['id'], $targetId, $targetId, $currentUser['id']]
        );

        return Response::success([
            'message' => "{$targetUser->nickname} engellendi"
        ]);
    }

    /**
     * Unblock a user
     * DELETE /users/{id}/block
     */
    public function unblock(Request $request): Response
    {
        $targetId = (int) $request->getParam('id');
        $currentUser = $request->getUser();

        if (!$currentUser) {
            return Response::unauthorized();
        }

        $db = Database::getInstance();

        $db->query(
            "DELETE FROM user_blocks WHERE blocker_id = ? AND blocked_id = ?",
            [$currentUser['id'], $targetId]
        );

        return Response::success([
            'message' => 'Engel kaldırıldı'
        ]);
    }

    /**
     * Highlight user profile
     * POST /users/highlight
     */
    public function highlight(Request $request): Response
    {
        $currentUser = $request->getUser();

        if (!$currentUser) {
            return Response::unauthorized();
        }

        $db = Database::getInstance();

        try {
            // Get highlight cost from settings (use SettingsService)
            $highlightCost = \App\Services\SettingsService::getCost('highlight_profile');
            if ($highlightCost <= 0) {
                $highlightCost = 50; // Varsayılan maliyet
            }
            $highlightDuration = 5; // 5 dakika

            // Check user credits
            if ($currentUser['credits'] < $highlightCost) {
                return Response::error('Yetersiz kredi. Öne çıkarma için ' . $highlightCost . ' kredi gerekiyor.', 400);
            }

            // Check if user_highlights table exists, if not create it
            $db->query("
                CREATE TABLE IF NOT EXISTS user_highlights (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    user_id INT NOT NULL,
                    credits_spent INT DEFAULT 0,
                    expires_at DATETIME NOT NULL,
                    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                    INDEX idx_user_expires (user_id, expires_at)
                )
            ");

            // Check if already highlighted
            $existing = $db->query(
                "SELECT * FROM user_highlights WHERE user_id = ? AND expires_at > NOW()",
                [$currentUser['id']]
            )->fetch();

            if ($existing) {
                return Response::error('Profiliniz zaten öne çıkarılmış durumda.', 400);
            }

            // Deduct credits
            $db->query(
                "UPDATE users SET credits = credits - ? WHERE id = ?",
                [$highlightCost, $currentUser['id']]
            );

            // Get new balance for transaction record
            $newBalance = $db->query(
                "SELECT credits FROM users WHERE id = ?",
                [$currentUser['id']]
            )->fetch()['credits'];

            // Add highlight record
            $expiresAt = date('Y-m-d H:i:s', strtotime("+{$highlightDuration} minutes"));
            $db->query(
                "INSERT INTO user_highlights (user_id, credits_spent, expires_at, created_at) VALUES (?, ?, ?, NOW())",
                [$currentUser['id'], $highlightCost, $expiresAt]
            );

            // Log credit transaction (with all required columns)
            $db->query(
                "INSERT INTO credit_transactions (user_id, amount, balance_after, type, action, created_at) VALUES (?, ?, ?, 'spend', 'highlight_profile', NOW())",
                [$currentUser['id'], -$highlightCost, $newBalance]
            );

            return Response::success([
                'message' => 'Profiliniz 5 dakika boyunca öne çıkarıldı!',
                'expires_at' => $expiresAt,
                'new_credits' => $newBalance
            ]);
        } catch (\Exception $e) {
            \error_log("UserController::highlight error: " . $e->getMessage());
            return Response::error('Öne çıkarma işlemi başarısız: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Get highlighted users (for home screen)
     * GET /users/highlighted
     */
    public function getHighlighted(Request $request): Response
    {
        $db = Database::getInstance();

        $highlightedUsers = $db->query("
            SELECT u.id, u.nickname, u.gender, up.profile_photo, uh.expires_at
            FROM user_highlights uh
            JOIN users u ON u.id = uh.user_id
            LEFT JOIN user_profiles up ON up.user_id = u.id
            WHERE uh.expires_at > NOW()
            AND u.deleted_at IS NULL
            AND u.is_banned = 0
            ORDER BY uh.created_at DESC
            LIMIT 10
        ")->fetchAll();

        return Response::success($highlightedUsers);
    }

    /**
     * Save device FCM token for push notifications
     * POST /users/device-token
     */
    public function saveDeviceToken(Request $request): Response
    {
        $userId = $request->getUserId();

        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'fcm_token' => 'required|string|max:255',
            'device_type' => 'required|in:android,ios',
            'device_model' => 'nullable|string|max:100',
            'app_version' => 'nullable|string|max:20',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $fcmToken = $request->input('fcm_token');
        $deviceType = $request->input('device_type');
        $deviceModel = $request->input('device_model');
        $appVersion = $request->input('app_version');

        $db = Database::getInstance();

        // Check if token already exists
        $existing = $db->query(
            "SELECT id, user_id FROM user_devices WHERE fcm_token = ?",
            [$fcmToken]
        )->fetch();

        if ($existing) {
            // Token başka bir kullanıcıya aitse güncelle
            if ($existing['user_id'] != $userId) {
                $db->query(
                    "UPDATE user_devices SET user_id = ?, device_type = ?, device_model = ?, app_version = ?, is_active = 1, updated_at = NOW() WHERE fcm_token = ?",
                    [$userId, $deviceType, $deviceModel, $appVersion, $fcmToken]
                );
            } else {
                // Aynı kullanıcı, sadece bilgileri güncelle
                $db->query(
                    "UPDATE user_devices SET device_type = ?, device_model = ?, app_version = ?, is_active = 1, updated_at = NOW() WHERE fcm_token = ?",
                    [$deviceType, $deviceModel, $appVersion, $fcmToken]
                );
            }
        } else {
            // Yeni token ekle
            $db->query(
                "INSERT INTO user_devices (user_id, fcm_token, device_type, device_model, app_version, created_at) VALUES (?, ?, ?, ?, ?, NOW())",
                [$userId, $fcmToken, $deviceType, $deviceModel, $appVersion]
            );
        }

        return Response::success([
            'token_saved' => true,
            'device_type' => $deviceType,
        ], 'Device token saved successfully');
    }
}

