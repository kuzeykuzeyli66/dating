<?php
/**
 * DatingTP - Authentication Controller
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Validator;
use App\Core\Database;
use App\Models\User;
use App\Services\JWTService;
use App\Services\EmailService;

class AuthController
{
    /** @var JWTService */
    private $jwtService;
    /** @var EmailService */
    private $emailService;

    public function __construct()
    {
        $this->jwtService = new JWTService();
        $this->emailService = new EmailService();
    }

    /**
     * Register new customer
     * POST /auth/register
     */
    public function register(Request $request): Response
    {
        $validator = new Validator($request->all());

        $valid = $validator->validate([
            'email' => 'required|email|max:255',
            'password' => 'required|min:6|max:100',
            'password_confirmation' => 'required',
            'nickname' => 'required|nickname|min:3|max:50',
            'gender' => 'required|in:male,female',
            'country_id' => 'required|integer',
            'city_id' => 'required|integer',
            'district_id' => 'nullable|integer',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        // Check password confirmation
        if ($request->input('password') !== $request->input('password_confirmation')) {
            return Response::validationError(['password' => ['Password confirmation does not match']]);
        }

        // Check if email exists
        if (User::exists('email', $request->input('email'))) {
            return Response::validationError(['email' => ['Email address is already registered']]);
        }

        // Check if nickname exists
        if (User::exists('nickname', $request->input('nickname'))) {
            return Response::validationError(['nickname' => ['Nickname is already taken']]);
        }

        // Validate country, city, district exist
        $db = Database::getInstance();

        $countryExists = $db->query("SELECT 1 FROM countries WHERE id = ? AND is_active = 1", [$request->input('country_id')])->fetch();
        if (!$countryExists) {
            return Response::validationError(['country_id' => ['Invalid country']]);
        }

        $cityExists = $db->query(
            "SELECT 1 FROM cities WHERE id = ? AND country_id = ? AND is_active = 1",
            [$request->input('city_id'), $request->input('country_id')]
        )->fetch();
        if (!$cityExists) {
            return Response::validationError(['city_id' => ['Invalid city']]);
        }

        if ($request->input('district_id')) {
            $districtExists = $db->query(
                "SELECT 1 FROM districts WHERE id = ? AND city_id = ? AND is_active = 1",
                [$request->input('district_id'), $request->input('city_id')]
            )->fetch();
            if (!$districtExists) {
                return Response::validationError(['district_id' => ['Invalid district']]);
            }
        }

        // Get welcome credits from settings
        $welcomeCredits = $this->getSetting('welcome_credits', 10);

        try {
            // Create user
            $user = User::createCustomer([
                'email' => strtolower(trim($request->input('email'))),
                'password_hash' => password_hash($request->input('password'), PASSWORD_BCRYPT, ['cost' => 12]),
                'nickname' => $request->input('nickname'),
                'gender' => $request->input('gender'),
                'country_id' => $request->input('country_id'),
                'city_id' => $request->input('city_id'),
                'district_id' => $request->input('district_id'),
                'credits' => $welcomeCredits,
            ]);

            // Add welcome credits transaction
            if ($welcomeCredits > 0) {
                $user->addCredits($welcomeCredits, 'welcome_bonus', 'bonus');
            }

            // Generate tokens
            $accessToken = $this->jwtService->generateAccessToken($user->toArray());
            $refreshToken = $this->jwtService->generateRefreshToken(
                $user->toArray(),
                $request->getUserAgent(),
                $request->getClientIp()
            );

            // Generate email verification token and send email
            $verificationToken = $user->generateEmailVerificationToken();
            $this->emailService->sendVerificationEmail(
                $user->email,
                $verificationToken,
                $user->nickname
            );

            // Log activity
            $this->logActivity($user->id, 'register', 'User registered via email');

            return Response::success([
                'user' => $user->toArrayWithProfile(),
                'access_token' => $accessToken,
                'refresh_token' => $refreshToken,
                'token_type' => 'Bearer',
            ], 'Registration successful', 201);

        } catch (\Exception $e) {
            return Response::error('Registration failed: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Login
     * POST /auth/login
     */
    public function login(Request $request): Response
    {
        $validator = new Validator($request->all());

        $valid = $validator->validate([
            'email' => 'required|email',
            'password' => 'required',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $email = strtolower(trim($request->input('email')));
        $user = User::findByEmail($email);

        if (!$user || !$user->verifyPassword($request->input('password'))) {
            return Response::error('Invalid email or password', 401);
        }

        if ($user->deleted_at) {
            return Response::error('Account has been deleted', 401);
        }

        if ($user->is_banned) {
            return Response::error('Your account has been banned. Reason: ' . ($user->ban_reason ?: 'Not specified'), 403);
        }

        // Generate tokens
        $accessToken = $this->jwtService->generateAccessToken($user->toArray());
        $refreshToken = $this->jwtService->generateRefreshToken(
            $user->toArray(),
            $request->getUserAgent(),
            $request->getClientIp()
        );

        // Update online status
        Database::getInstance()->query(
            "UPDATE users SET is_online = 1, last_online_at = NOW() WHERE id = ?",
            [$user->id]
        );

        // Log activity
        $this->logActivity($user->id, 'login', 'User logged in');

        return Response::success([
            'user' => $user->toArrayWithProfile(),
            'access_token' => $accessToken,
            'refresh_token' => $refreshToken,
            'token_type' => 'Bearer',
        ], 'Login successful');
    }

    /**
     * Refresh token
     * POST /auth/refresh
     */
    public function refresh(Request $request): Response
    {
        $refreshToken = $request->input('refresh_token');

        if (!$refreshToken) {
            return Response::error('Refresh token is required', 400);
        }

        $user = $this->jwtService->validateRefreshToken($refreshToken);

        if (!$user) {
            return Response::error('Invalid or expired refresh token', 401);
        }

        // Revoke old refresh token
        $this->jwtService->revokeRefreshToken($refreshToken);

        // Get full user data
        $fullUser = User::find($user['id']);

        if (!$fullUser || $fullUser->is_banned || $fullUser->deleted_at) {
            return Response::error('User account is not available', 401);
        }

        // Generate new tokens
        $accessToken = $this->jwtService->generateAccessToken($fullUser->toArray());
        $newRefreshToken = $this->jwtService->generateRefreshToken(
            $fullUser->toArray(),
            $request->getUserAgent(),
            $request->getClientIp()
        );

        return Response::success([
            'access_token' => $accessToken,
            'refresh_token' => $newRefreshToken,
            'token_type' => 'Bearer',
        ], 'Token refreshed');
    }

    /**
     * Logout
     * POST /auth/logout (Authenticated)
     */
    public function logout(Request $request): Response
    {
        $user = $request->getUser();

        // Revoke all user tokens
        $this->jwtService->revokeAllUserTokens($user['id']);

        // Update online status
        Database::getInstance()->query(
            "UPDATE users SET is_online = 0 WHERE id = ?",
            [$user['id']]
        );

        // Log activity
        $this->logActivity($user['id'], 'logout', 'User logged out');

        return Response::success(null, 'Logged out successfully');
    }

    /**
     * Forgot password - Request reset
     * POST /auth/forgot-password
     */
    public function forgotPassword(Request $request): Response
    {
        try {
            $validator = new Validator($request->all());

            $valid = $validator->validate([
                'email' => 'required|email',
            ]);

            if (!$valid) {
                return Response::validationError($validator->getErrors());
            }

            $email = strtolower(trim($request->input('email')));
            $user = User::findByEmail($email);

            // Always return success to prevent email enumeration
            if (!$user || $user->deleted_at) {
                return Response::success(null, 'If the email exists, a password reset link has been sent');
            }

            // Generate reset token and send email
            $token = $user->generatePasswordResetToken();
            $this->emailService->sendPasswordResetEmail(
                $user->email,
                $token,
                $user->nickname
            );

            return Response::success(null, 'If the email exists, a password reset link has been sent');
        } catch (\Exception $e) {
            // DEBUG: Gerçek hatayı göster
            return Response::error('Internal Error: ' . $e->getMessage() . ' Trace: ' . $e->getTraceAsString(), 500);
        }
    }

    /**
     * Reset password
     * POST /auth/reset-password
     */
    public function resetPassword(Request $request): Response
    {
        $validator = new Validator($request->all());

        $valid = $validator->validate([
            'token' => 'required|string',
            'password' => 'required|min:6|max:100',
            'password_confirmation' => 'required',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        if ($request->input('password') !== $request->input('password_confirmation')) {
            return Response::validationError(['password' => ['Password confirmation does not match']]);
        }

        $user = User::findByPasswordResetToken($request->input('token'));

        if (!$user) {
            return Response::error('Invalid or expired reset token', 400);
        }

        $user->updatePassword($request->input('password'));

        // Revoke all existing tokens
        $this->jwtService->revokeAllUserTokens($user->id);

        // Log activity
        $this->logActivity($user->id, 'password_reset', 'User reset password');

        return Response::success(null, 'Password has been reset successfully. Please login with your new password.');
    }

    /**
     * Verify email
     * POST /auth/verify-email
     */
    public function verifyEmail(Request $request): Response
    {
        $token = $request->input('token');

        if (!$token) {
            return Response::error('Verification token is required', 400);
        }

        $user = User::verifyEmail($token);

        if (!$user) {
            return Response::error('Invalid or expired verification token', 400);
        }

        // Log activity
        $this->logActivity($user->id, 'email_verified', 'User verified email');

        return Response::success(null, 'Email verified successfully');
    }

    /**
     * Resend verification email
     * POST /auth/resend-verification (Authenticated)
     */
    public function resendVerification(Request $request): Response
    {
        $user = User::find($request->getUserId());

        if ($user->is_verified) {
            return Response::error('Email is already verified', 400);
        }

        $token = $user->generateEmailVerificationToken();
        $this->emailService->sendVerificationEmail(
            $user->email,
            $token,
            $user->nickname
        );

        return Response::success(null, 'Verification email has been sent');
    }

    /**
     * Get current user
     * GET /auth/me (Authenticated)
     */
    public function me(Request $request): Response
    {
        $user = User::find($request->getUserId());

        if (!$user) {
            return Response::notFound('User not found');
        }

        return Response::success($user->toArrayWithProfile());
    }

    /**
     * Get setting value
     */
    private function getSetting(string $key, $default = null)
    {
        $stmt = Database::getInstance()->query(
            "SELECT setting_value, setting_type FROM settings WHERE setting_key = ?",
            [$key]
        );

        $row = $stmt->fetch();

        if (!$row) {
            return $default;
        }

        $value = $row['setting_value'];

        switch ($row['setting_type']) {
            case 'integer':
                return (int) $value;
            case 'boolean':
                return $value === 'true' || $value === '1';
            case 'json':
                return json_decode($value, true);
            default:
                return $value;
        }
    }

    /**
     * Log user activity
     */
    private function logActivity(int $userId, string $action, string $description = ''): void
    {
        try {
            Database::getInstance()->query(
                "INSERT INTO activity_logs (user_id, action, description, ip_address, user_agent) VALUES (?, ?, ?, ?, ?)",
                [
                    $userId,
                    $action,
                    $description,
                    $_SERVER['REMOTE_ADDR'] ?? '',
                    $_SERVER['HTTP_USER_AGENT'] ?? '',
                ]
            );
        } catch (\Exception $e) {
            // Silently fail - logging shouldn't break the main flow
        }
    }
}
