<?php
/**
 * DatingTP - Social Authentication Controller
 * Google ve Apple ile giriş/kayıt
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Validator;
use App\Core\Database;
use App\Models\User;
use App\Services\JWTService;

class SocialAuthController
{
    /** @var JWTService */
    private $jwtService;

    public function __construct()
    {
        $this->jwtService = new JWTService();
    }

    /**
     * Google ile giriş/kayıt
     * POST /auth/google
     */
    public function google(Request $request): Response
    {
        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'id_token' => 'required|string',
            'google_id' => 'required|string',
            'email' => 'required|email',
            'name' => 'nullable|string',
            'photo_url' => 'nullable|string',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $db = Database::getInstance();
        $googleId = $request->input('google_id');
        $email = strtolower(trim($request->input('email')));
        $name = $request->input('name', 'User');

        // Mevcut kullanıcı kontrolü (google_id veya email ile)
        $existingUser = $db->query(
            "SELECT * FROM users WHERE google_id = ? OR email = ?",
            [$googleId, $email]
        )->fetch();

        if ($existingUser) {
            // Varolan kullanıcı - google_id'yi güncelle ve giriş yap
            if (!$existingUser['google_id']) {
                $db->query(
                    "UPDATE users SET google_id = ?, auth_provider = 'google' WHERE id = ?",
                    [$googleId, $existingUser['id']]
                );
            }

            return $this->generateAuthResponse(User::find($existingUser['id']), 'Giriş başarılı');
        }

        // Yeni kullanıcı - kayıt gerekli (ek bilgi isteyebiliriz)
        // Basit kayıt: nickname ve gender Flutter'dan alınmalı
        if (!$request->input('nickname') || !$request->input('gender')) {
            return Response::error('Kayıt için nickname ve gender gerekli', 400, [
                'requires_profile' => true,
                'google_id' => $googleId,
                'email' => $email,
                'suggested_nickname' => $this->generateNickname($name),
            ]);
        }

        // Tam kayıt
        return $this->registerSocialUser($request, 'google', $googleId);
    }

    /**
     * Apple ile giriş/kayıt
     * POST /auth/apple
     */
    public function apple(Request $request): Response
    {
        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'id_token' => 'required|string',
            'apple_id' => 'required|string',
            'email' => 'nullable|email', // Apple bazen email vermez
            'name' => 'nullable|string',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $db = Database::getInstance();
        $appleId = $request->input('apple_id');
        $email = $request->input('email') ? strtolower(trim($request->input('email'))) : null;

        // Mevcut kullanıcı kontrolü
        $query = "SELECT * FROM users WHERE apple_id = ?";
        $params = [$appleId];

        if ($email) {
            $query .= " OR email = ?";
            $params[] = $email;
        }

        $existingUser = $db->query($query, $params)->fetch();

        if ($existingUser) {
            // Varolan kullanıcı
            if (!$existingUser['apple_id']) {
                $db->query(
                    "UPDATE users SET apple_id = ?, auth_provider = 'apple' WHERE id = ?",
                    [$appleId, $existingUser['id']]
                );
            }

            return $this->generateAuthResponse(User::find($existingUser['id']), 'Giriş başarılı');
        }

        // Yeni kullanıcı
        if (!$request->input('nickname') || !$request->input('gender')) {
            return Response::error('Kayıt için nickname ve gender gerekli', 400, [
                'requires_profile' => true,
                'apple_id' => $appleId,
                'email' => $email,
                'suggested_nickname' => $this->generateNickname($request->input('name', 'User')),
            ]);
        }

        return $this->registerSocialUser($request, 'apple', $appleId);
    }

    /**
     * Sosyal kayıt tamamlama
     * POST /auth/social/complete
     */
    public function completeRegistration(Request $request): Response
    {
        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'provider' => 'required|in:google,apple',
            'provider_id' => 'required|string',
            'email' => 'nullable|email',
            'nickname' => 'required|nickname|min:3|max:50',
            'gender' => 'required|in:male,female',
            'country_id' => 'required|integer',
            'city_id' => 'required|integer',
            'district_id' => 'nullable|integer',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        return $this->registerSocialUser($request, $request->input('provider'), $request->input('provider_id'));
    }

    /**
     * Sosyal kullanıcı kaydet
     */
    private function registerSocialUser(Request $request, string $provider, string $providerId): Response
    {
        $db = Database::getInstance();

        $nickname = $request->input('nickname');
        $email = $request->input('email');

        // Nickname kontrolü
        if (User::exists('nickname', $nickname)) {
            return Response::validationError(['nickname' => ['Bu rumuz kullanılıyor']]);
        }

        // Email kontrolü (varsa)
        if ($email && User::exists('email', $email)) {
            return Response::validationError(['email' => ['Bu email kayıtlı']]);
        }

        // Hoşgeldin kredisi
        $welcomeCredits = $db->query(
            "SELECT setting_value FROM system_settings WHERE setting_key = 'welcome_credits'"
        )->fetch()['setting_value'] ?? 50;

        try {
            $userData = [
                'email' => $email ?? "{$provider}_{$providerId}@social.datingtp.com",
                'password_hash' => password_hash(bin2hex(random_bytes(16)), PASSWORD_BCRYPT),
                'nickname' => $nickname,
                'gender' => $request->input('gender'),
                'country_id' => $request->input('country_id'),
                'city_id' => $request->input('city_id'),
                'district_id' => $request->input('district_id'),
                'credits' => (int) $welcomeCredits,
                'auth_provider' => $provider,
            ];

            if ($provider === 'google') {
                $userData['google_id'] = $providerId;
            } else {
                $userData['apple_id'] = $providerId;
            }

            $user = User::createCustomer($userData);

            // user_profiles oluştur
            $db->query(
                "INSERT INTO user_profiles (user_id, created_at) VALUES (?, NOW())",
                [$user->id]
            );

            return $this->generateAuthResponse($user, 'Kayıt başarılı', true);

        } catch (\Exception $e) {
            return Response::error('Kayıt başarısız: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Auth response oluştur
     */
    private function generateAuthResponse(User $user, string $message, bool $isNewUser = false): Response
    {
        $db = Database::getInstance();

        // Refresh token oluştur
        $refreshToken = bin2hex(random_bytes(32));
        $refreshExpires = date('Y-m-d H:i:s', strtotime('+30 days'));

        $db->query(
            "INSERT INTO refresh_tokens (user_id, token, expires_at) VALUES (?, ?, ?)",
            [$user->id, hash('sha256', $refreshToken), $refreshExpires]
        );

        // Son giriş güncelle
        $db->query(
            "UPDATE users SET last_login_at = NOW(), is_online = 1 WHERE id = ?",
            [$user->id]
        );

        return Response::success([
            'user' => $user->toArrayWithProfile(),
            'access_token' => $this->jwtService->generateToken($user->id),
            'refresh_token' => $refreshToken,
            'token_type' => 'Bearer',
            'expires_in' => 3600,
            'is_new_user' => $isNewUser,
        ], $message);
    }

    /**
     * İsimden nickname öner
     */
    private function generateNickname(string $name): string
    {
        $base = preg_replace('/[^a-zA-Z0-9]/', '', $name);
        $base = strtolower(substr($base, 0, 10));
        return $base . rand(100, 999);
    }
}
